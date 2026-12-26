import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/lease_models.dart';

class CloudHealth {
  final bool ok;
  final DateTime serverTimeUtc;
  final bool blobStorageConnected;
  final bool geminiEnabled;

  const CloudHealth({
    required this.ok,
    required this.serverTimeUtc,
    required this.blobStorageConnected,
    required this.geminiEnabled,
  });
}

class LeaseSealApiService {
  static const String baseUrl = String.fromEnvironment(
    'LEASESEAL_API_URL',
    defaultValue: 'https://leaseseal-jono22.vercel.app',
  );

  final http.Client _client;
  String? _authToken;

  LeaseSealApiService({http.Client? client}) : _client = client ?? http.Client();

  String? get authToken => _authToken;
  void setAuthToken(String? token) => _authToken = token;

  Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        'X-Client-Platform': 'flutter-leaseseal',
        if (_authToken != null && _authToken!.isNotEmpty)
          'Authorization': 'Bearer $_authToken',
      };

  Future<CloudHealth> checkHealth() async {
    final resp = await _client
        .get(Uri.parse('$baseUrl/api/health'), headers: _headers())
        .timeout(const Duration(seconds: 10));
    if (resp.statusCode != 200) {
      throw Exception('API health returned ${resp.statusCode}');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    return CloudHealth(
      ok: data['ok'] == true,
      serverTimeUtc:
          DateTime.tryParse(data['serverTimeUtc'] as String? ?? '') ?? DateTime.now().toUtc(),
      blobStorageConnected: data['blobStorageConnected'] == true,
      geminiEnabled: data['geminiEnabled'] == true,
    );
  }

  Future<({String token, UserProfile user})> continueAsGuest({String? name}) async {
    final resp = await _client
        .post(
          Uri.parse('$baseUrl/api/auth/guest'),
          headers: _headers(),
          body: jsonEncode({'name': name ?? 'Tenant Inspector'}),
        )
        .timeout(const Duration(seconds: 12));
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode != 200) {
      throw Exception(data['error'] ?? 'Could not initialize cloud vault');
    }
    final token = data['token'] as String;
    _authToken = token;
    return (
      token: token,
      user: UserProfile.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<({String token, UserProfile user})> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final resp = await _client
        .post(
          Uri.parse('$baseUrl/api/auth/register'),
          headers: _headers(),
          body: jsonEncode({'email': email, 'password': password, 'name': name}),
        )
        .timeout(const Duration(seconds: 12));
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode != 200) {
      throw Exception(data['error'] ?? 'Registration failed');
    }
    final token = data['token'] as String;
    _authToken = token;
    return (
      token: token,
      user: UserProfile.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<({String token, UserProfile user})> login({
    required String email,
    required String password,
  }) async {
    final resp = await _client
        .post(
          Uri.parse('$baseUrl/api/auth/login'),
          headers: _headers(),
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(const Duration(seconds: 12));
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode != 200) {
      throw Exception(data['error'] ?? 'Invalid credentials');
    }
    final token = data['token'] as String;
    _authToken = token;
    return (
      token: token,
      user: UserProfile.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<DateTime?> pushVault(List<LeaseProperty> properties) async {
    if (_authToken == null) return null;
    final payload = {
      'vault': {
        'properties': properties.map((p) => p.toJson(includeBase64: false)).toList(),
      }
    };
    final resp = await _client
        .put(
          Uri.parse('$baseUrl/api/vault'),
          headers: _headers(),
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 15));
    if (resp.statusCode != 200) return null;
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    return DateTime.tryParse(data['syncedAtUtc'] as String? ?? '');
  }

  Future<List<LeaseProperty>?> pullVault() async {
    if (_authToken == null) return null;
    final resp = await _client
        .get(Uri.parse('$baseUrl/api/vault'), headers: _headers())
        .timeout(const Duration(seconds: 15));
    if (resp.statusCode != 200) return null;
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final vault = data['vault'];
    if (vault is Map<String, dynamic> && vault['properties'] is List) {
      return (vault['properties'] as List<dynamic>)
          .map((e) => LeaseProperty.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return null;
  }

  Future<({String url, String sha256})?> uploadPhoto({
    required String imageBase64,
    String mimeType = 'image/jpeg',
  }) async {
    if (_authToken == null) return null;
    final resp = await _client
        .post(
          Uri.parse('$baseUrl/api/photos'),
          headers: _headers(),
          body: jsonEncode({'imageBase64': imageBase64, 'mimeType': mimeType}),
        )
        .timeout(const Duration(seconds: 20));
    if (resp.statusCode != 200) return null;
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    return (
      url: data['url'] as String,
      sha256: data['sha256'] as String,
    );
  }

  Future<SealedCertificateRecord> sealInspection({
    required LeaseProperty property,
    required InspectionPhase phase,
    required String inspectorName,
  }) async {
    final items = property.rooms.expand((room) {
      return room.items.map((item) => {
            'room': room.name,
            'item': item.name,
            'condition': (phase == InspectionPhase.moveOut
                    ? (item.moveOutRating ?? item.moveInRating)
                    : item.moveInRating)
                .apiValue,
            'notes': phase == InspectionPhase.moveOut
                ? (item.moveOutNotes.isNotEmpty ? item.moveOutNotes : item.moveInNotes)
                : item.moveInNotes,
            'photoSha256': phase == InspectionPhase.moveOut
                ? (item.moveOutPhotoSha256 ?? item.moveInPhotoSha256)
                : item.moveInPhotoSha256,
            'capturedAtUtc': item.capturedAtUtc.toUtc().toIso8601String(),
          });
    }).toList();

    final resp = await _client
        .post(
          Uri.parse('$baseUrl/api/seal'),
          headers: _headers(),
          body: jsonEncode({
            'propertyAddress': property.address,
            'unitLabel': property.unitLabel,
            'phase': phase.apiValue,
            'jurisdictionCode': property.jurisdictionCode,
            'depositAmount': property.depositAmount,
            'inspectorName': inspectorName,
            'inspectorRole': property.role,
            'roomCount': property.rooms.length,
            'items': items,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode != 200 || data['certificate'] == null) {
      throw Exception(data['error'] ?? 'Seal request failed');
    }
    return SealedCertificateRecord.fromJson({
      ...(data['certificate'] as Map<String, dynamic>),
      'isServerVerified': true,
    });
  }

  Future<AiConditionAnalysis> analyzeCondition({
    required String roomName,
    required String itemName,
    required String userNotes,
    required InspectionPhase phase,
    required String jurisdictionCode,
    String? imageBase64,
  }) async {
    final resp = await _client
        .post(
          Uri.parse('$baseUrl/api/analyze-condition'),
          headers: _headers(),
          body: jsonEncode({
            'roomName': roomName,
            'itemName': itemName,
            'userNotes': userNotes,
            'phase': phase.apiValue,
            'jurisdictionCode': jurisdictionCode,
            if (imageBase64 != null) 'imageBase64': imageBase64,
          }),
        )
        .timeout(const Duration(seconds: 25));
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode != 200 || data['analysis'] == null) {
      throw Exception(data['error'] ?? 'Condition analysis failed');
    }
    return AiConditionAnalysis.fromJson(data['analysis'] as Map<String, dynamic>);
  }

  Future<GeneratedLetter> generateLetter({
    required LeaseProperty property,
    required String letterType,
    double? claimedDeduction,
  }) async {
    final disputed = property.rooms
        .expand((r) => r.items
            .where((i) =>
                i.moveInRating == ConditionRating.damaged ||
                i.moveInRating == ConditionRating.fair ||
                (i.claimedDeduction ?? 0) > 0 ||
                i.hasDiscrepancy)
            .map((i) => {
                  'room': r.name,
                  'item': i.name,
                  'moveInStatus': i.moveInRating.label,
                  'moveOutStatus': (i.moveOutRating ?? i.moveInRating).label,
                  'notes': i.moveOutNotes.isNotEmpty
                      ? '${i.moveInNotes} | Exit: ${i.moveOutNotes}'
                      : i.moveInNotes,
                  if (i.claimedDeduction != null) 'estimatedCost': i.claimedDeduction,
                }))
        .toList();

    final latestSeal = property.latestCertificate;
    final resp = await _client
        .post(
          Uri.parse('$baseUrl/api/generate-letter'),
          headers: _headers(),
          body: jsonEncode({
            'letterType': letterType,
            'jurisdictionCode': property.jurisdictionCode,
            'propertyAddress': property.address,
            'tenantName': property.tenantName,
            'landlordName': property.landlordOrAgentName,
            'depositAmount': property.depositAmount,
            'claimedDeduction': claimedDeduction ??
                disputed.fold<double>(
                    0, (sum, e) => sum + ((e['estimatedCost'] as num?)?.toDouble() ?? 0)),
            'leaseStartDate': property.leaseStartDate.toIso8601String().substring(0, 10),
            'leaseEndDate': property.leaseEndDate.toIso8601String().substring(0, 10),
            'sealId': latestSeal?.sealId,
            'manifestHash': latestSeal?.manifestHash,
            'verifyUrl': latestSeal?.verifyUrl,
            'disputedItems': disputed,
          }),
        )
        .timeout(const Duration(seconds: 25));

    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode != 200 || data['letter'] == null) {
      throw Exception(data['error'] ?? 'Letter generation failed');
    }
    return GeneratedLetter.fromJson(data['letter'] as Map<String, dynamic>);
  }
}
