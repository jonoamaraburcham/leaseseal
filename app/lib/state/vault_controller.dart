import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/lease_models.dart';
import '../services/api_service.dart';
import '../services/billing_service.dart';

enum SyncStatus { synced, syncing, offline }

class VaultController extends ChangeNotifier {
  static const String _prefVaultKey = 'leaseseal_vault_properties_v1';
  static const String _prefTokenKey = 'leaseseal_auth_token_v1';
  static const String _prefUserKey = 'leaseseal_user_profile_v1';
  static const String _prefOnboardedKey = 'leaseseal_onboarded_v1';

  final LeaseSealApiService api;
  final BillingService billing;

  List<LeaseProperty> _properties = [];
  int _activePropertyIndex = 0;
  InspectionPhase _activePhase = InspectionPhase.moveIn;
  UserProfile? _user;
  bool _hasCompletedOnboarding = false;
  SyncStatus _syncStatus = SyncStatus.offline;
  DateTime? _lastSyncedUtc;
  CloudHealth? _cloudHealth;
  bool _isLoading = true;
  String? _statusMessage;

  VaultController({
    required this.api,
    required this.billing,
  });

  List<LeaseProperty> get properties => _properties;
  LeaseProperty? get activeProperty =>
      _properties.isEmpty ? null : _properties[_activePropertyIndex.clamp(0, _properties.length - 1)];
  int get activePropertyIndex => _activePropertyIndex;
  InspectionPhase get activePhase => _activePhase;
  UserProfile? get user => _user;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  SyncStatus get syncStatus => _syncStatus;
  DateTime? get lastSyncedUtc => _lastSyncedUtc;
  CloudHealth? get cloudHealth => _cloudHealth;
  bool get isLoading => _isLoading;
  String? get statusMessage => _statusMessage;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    await billing.initialize();

    final prefs = await SharedPreferences.getInstance();
    _hasCompletedOnboarding = prefs.getBool(_prefOnboardedKey) ?? false;

    final savedToken = prefs.getString(_prefTokenKey);
    final savedUserJson = prefs.getString(_prefUserKey);
    if (savedToken != null && savedToken.isNotEmpty) {
      api.setAuthToken(savedToken);
    }
    if (savedUserJson != null) {
      try {
        _user = UserProfile.fromJson(jsonDecode(savedUserJson) as Map<String, dynamic>);
      } catch (_) {}
    }

    final savedVault = prefs.getString(_prefVaultKey);
    if (savedVault != null) {
      try {
        final decoded = jsonDecode(savedVault) as List<dynamic>;
        _properties = decoded
            .map((e) => LeaseProperty.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    if (_properties.isEmpty) {
      _properties = [buildDemoSampleProperty()];
      await _persistLocal();
    }

    _isLoading = false;
    notifyListeners();

    // Non-blocking background cloud connectivity check + guest token bootstrap
    _bootstrapCloud();
  }

  Future<void> _bootstrapCloud() async {
    try {
      _cloudHealth = await api.checkHealth();
      if (api.authToken == null) {
        final guest = await api.continueAsGuest(name: _user?.name ?? 'Alex Mercer');
        await _saveSession(guest.token, guest.user);
      }
      _syncStatus = SyncStatus.synced;
      _lastSyncedUtc = DateTime.now().toUtc();
      notifyListeners();
    } catch (_) {
      _syncStatus = SyncStatus.offline;
      notifyListeners();
    }
  }

  Future<void> completeOnboarding({String? name, String? role, String? jurisdictionCode}) async {
    final prefs = await SharedPreferences.getInstance();
    _hasCompletedOnboarding = true;
    await prefs.setBool(_prefOnboardedKey, true);

    if (_properties.isNotEmpty && (name != null || role != null || jurisdictionCode != null)) {
      final first = _properties[0];
      _properties[0] = first.copyWith(
        tenantName: (name != null && name.trim().isNotEmpty) ? name.trim() : first.tenantName,
        role: role ?? first.role,
        jurisdictionCode: jurisdictionCode ?? first.jurisdictionCode,
      );
      await _persistLocal();
    }
    notifyListeners();
    await syncNow();
  }

  Future<void> signInWithEmail(String email, String password) async {
    final result = await api.login(email: email, password: password);
    await _saveSession(result.token, result.user);
    final remoteProps = await api.pullVault();
    if (remoteProps != null && remoteProps.isNotEmpty) {
      _properties = remoteProps;
      _activePropertyIndex = 0;
      await _persistLocal();
    } else {
      await syncNow();
    }
    _syncStatus = SyncStatus.synced;
    notifyListeners();
  }

  Future<void> registerWithEmail(String name, String email, String password) async {
    final result = await api.register(email: email, password: password, name: name);
    await _saveSession(result.token, result.user);
    await syncNow();
    notifyListeners();
  }

  Future<void> _saveSession(String token, UserProfile profile) async {
    _user = profile;
    api.setAuthToken(token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefTokenKey, token);
    await prefs.setString(_prefUserKey, jsonEncode(profile.toJson()));
  }

  void setActivePhase(InspectionPhase phase) {
    _activePhase = phase;
    notifyListeners();
  }

  void selectProperty(int index) {
    if (index >= 0 && index < _properties.length) {
      _activePropertyIndex = index;
      notifyListeners();
    }
  }

  Future<bool> addProperty({
    required String address,
    required String unitLabel,
    required String role,
    required String jurisdictionCode,
    required double depositAmount,
    required DateTime leaseStart,
    required DateTime leaseEnd,
    required String landlordName,
    required String tenantName,
  }) async {
    if (!billing.isPro && _properties.length >= BillingService.freePropertyLimit) {
      return false;
    }

    final created = LeaseProperty(
      id: 'prop_${DateTime.now().millisecondsSinceEpoch}',
      address: address.trim(),
      unitLabel: unitLabel.trim(),
      role: role,
      jurisdictionCode: jurisdictionCode,
      depositAmount: depositAmount,
      leaseStartDate: leaseStart,
      leaseEndDate: leaseEnd,
      landlordOrAgentName: landlordName.trim(),
      tenantName: tenantName.trim(),
      rooms: buildStandardRoomTemplate(),
    );

    _properties = [created, ..._properties];
    _activePropertyIndex = 0;
    await _persistLocal();
    notifyListeners();
    syncNow();
    return true;
  }

  Future<void> addRoomToActiveProperty(String roomName, String iconKey) async {
    final prop = activeProperty;
    if (prop == null) return;
    final now = DateTime.now().toUtc();
    final newRoom = InspectionRoom(
      id: 'room_${DateTime.now().millisecondsSinceEpoch}',
      name: roomName.trim(),
      iconKey: iconKey,
      items: [
        EvidenceItem(
          id: 'it_${DateTime.now().millisecondsSinceEpoch}_1',
          name: 'Walls, Ceiling & Trim',
          moveInRating: ConditionRating.good,
          capturedAtUtc: now,
        ),
        EvidenceItem(
          id: 'it_${DateTime.now().millisecondsSinceEpoch}_2',
          name: 'Flooring & Fixtures',
          moveInRating: ConditionRating.good,
          capturedAtUtc: now,
        ),
      ],
    );
    _updateActiveProperty(prop.copyWith(rooms: [...prop.rooms, newRoom]));
  }

  Future<void> addItemToRoom(String roomId, String itemName) async {
    final prop = activeProperty;
    if (prop == null) return;
    final updatedRooms = prop.rooms.map((r) {
      if (r.id != roomId) return r;
      return r.copyWith(items: [
        ...r.items,
        EvidenceItem(
          id: 'it_${DateTime.now().millisecondsSinceEpoch}',
          name: itemName.trim(),
          moveInRating: ConditionRating.good,
          capturedAtUtc: DateTime.now().toUtc(),
        ),
      ]);
    }).toList();
    _updateActiveProperty(prop.copyWith(rooms: updatedRooms));
  }

  Future<void> updateEvidenceItem({
    required String roomId,
    required EvidenceItem updatedItem,
  }) async {
    final prop = activeProperty;
    if (prop == null) return;
    final updatedRooms = prop.rooms.map((room) {
      if (room.id != roomId) return room;
      return room.copyWith(
        items: room.items.map((i) => i.id == updatedItem.id ? updatedItem : i).toList(),
      );
    }).toList();
    _updateActiveProperty(prop.copyWith(rooms: updatedRooms));
  }

  Future<EvidenceItem> attachPhotoBytes({
    required String roomId,
    required EvidenceItem item,
    required Uint8List bytes,
    required InspectionPhase phase,
  }) async {
    final hash = sha256.convert(bytes).toString();
    final b64 = base64Encode(bytes);
    String? remoteUrl;

    try {
      final uploaded = await api.uploadPhoto(imageBase64: b64);
      if (uploaded != null) {
        remoteUrl = uploaded.url;
      }
    } catch (_) {
      // Offline-first: local base64 + SHA-256 still preserved
    }

    final next = phase == InspectionPhase.moveOut
        ? item.copyWith(
            moveOutPhotoBase64: b64,
            moveOutPhotoUrl: remoteUrl,
            moveOutPhotoSha256: hash,
            moveOutCapturedAtUtc: DateTime.now().toUtc(),
          )
        : item.copyWith(
            moveInPhotoBase64: b64,
            moveInPhotoUrl: remoteUrl,
            moveInPhotoSha256: hash,
            capturedAtUtc: DateTime.now().toUtc(),
          );

    await updateEvidenceItem(roomId: roomId, updatedItem: next);
    return next;
  }

  Future<AiConditionAnalysis> runAiConditionAnalysis({
    required String roomId,
    required String roomName,
    required EvidenceItem item,
  }) async {
    final prop = activeProperty!;
    final notes = _activePhase == InspectionPhase.moveOut ? item.moveOutNotes : item.moveInNotes;
    final photo = _activePhase == InspectionPhase.moveOut
        ? item.moveOutPhotoBase64
        : item.moveInPhotoBase64;

    final analysis = await api.analyzeCondition(
      roomName: roomName,
      itemName: item.name,
      userNotes: notes,
      phase: _activePhase,
      jurisdictionCode: prop.jurisdictionCode,
      imageBase64: photo,
    );

    await billing.recordAiScan();

    final updated = _activePhase == InspectionPhase.moveOut
        ? item.copyWith(
            moveOutRating: analysis.conditionRating,
            moveOutNotes: item.moveOutNotes.isEmpty ? analysis.tribunalCaption : item.moveOutNotes,
            aiAnalysis: analysis,
          )
        : item.copyWith(
            moveInRating: analysis.conditionRating,
            moveInNotes: item.moveInNotes.isEmpty ? analysis.tribunalCaption : item.moveInNotes,
            aiAnalysis: analysis,
          );

    await updateEvidenceItem(roomId: roomId, updatedItem: updated);
    return analysis;
  }

  Future<SealedCertificateRecord> sealActiveProperty() async {
    final prop = activeProperty;
    if (prop == null) throw Exception('No active property');

    try {
      final cert = await api.sealInspection(
        property: prop,
        phase: _activePhase,
        inspectorName: _user?.name ?? prop.tenantName,
      );
      _updateActiveProperty(
        prop.copyWith(certificates: [cert, ...prop.certificates]),
      );
      return cert;
    } catch (_) {
      // Offline fallback seal with client SHA-256
      final now = DateTime.now().toUtc();
      final localHash = prop.computeLocalManifestHash();
      final localCert = SealedCertificateRecord(
        sealId: 'LS-LOCAL-${localHash.substring(0, 8).toUpperCase()}',
        sealedAtUtc: now,
        manifestHash: localHash,
        serverSignature: 'PENDING_CLOUD_SYNC',
        verifyUrl: LeaseSealApiService.baseUrl,
        phase: _activePhase,
        itemCount: prop.totalItems,
        photoCount: prop.photoCount,
        isServerVerified: false,
      );
      _updateActiveProperty(
        prop.copyWith(certificates: [localCert, ...prop.certificates]),
      );
      return localCert;
    }
  }

  Future<GeneratedLetter> generateDisputeLetter({
    required String letterType,
    double? claimedDeduction,
  }) async {
    final prop = activeProperty;
    if (prop == null) throw Exception('No active property');
    return api.generateLetter(
      property: prop,
      letterType: letterType,
      claimedDeduction: claimedDeduction,
    );
  }

  Future<void> syncNow() async {
    if (api.authToken == null) {
      try {
        final guest = await api.continueAsGuest(name: _user?.name);
        await _saveSession(guest.token, guest.user);
      } catch (_) {
        _syncStatus = SyncStatus.offline;
        notifyListeners();
        return;
      }
    }

    _syncStatus = SyncStatus.syncing;
    notifyListeners();
    try {
      final synced = await api.pushVault(_properties);
      if (synced != null) {
        _lastSyncedUtc = synced;
        _syncStatus = SyncStatus.synced;
      } else {
        _syncStatus = SyncStatus.offline;
      }
    } catch (_) {
      _syncStatus = SyncStatus.offline;
    }
    notifyListeners();
  }

  void _updateActiveProperty(LeaseProperty updated) {
    final copy = [..._properties];
    copy[_activePropertyIndex] = updated;
    _properties = copy;
    _persistLocal();
    notifyListeners();
    syncNow();
  }

  Future<void> _persistLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_properties.map((p) => p.toJson()).toList());
    await prefs.setString(_prefVaultKey, encoded);
  }
}
