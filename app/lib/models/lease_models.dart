import 'dart:convert';
import 'package:crypto/crypto.dart';

enum InspectionPhase {
  moveIn('move_in', 'Move-In Entry'),
  moveOut('move_out', 'Move-Out Exit'),
  turnover('turnover', 'STR Turnover');

  final String apiValue;
  final String label;
  const InspectionPhase(this.apiValue, this.label);

  static InspectionPhase fromApi(String? value) {
    return InspectionPhase.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => InspectionPhase.moveIn,
    );
  }
}

enum ConditionRating {
  excellent('excellent', 'Clean / Pass'),
  good('good', 'Good'),
  fair('fair', 'Minor Wear'),
  damaged('damaged', 'Defect / Damage');

  final String apiValue;
  final String label;
  const ConditionRating(this.apiValue, this.label);

  static ConditionRating fromApi(String? value) {
    return ConditionRating.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => ConditionRating.good,
    );
  }
}

class AiConditionAnalysis {
  final String engine;
  final ConditionRating conditionRating;
  final String wearVsDamage;
  final String severity;
  final String tribunalCaption;
  final String fairWearGuidance;
  final String recommendedAction;
  final String estimatedCostRange;
  final List<String> detectedTags;

  const AiConditionAnalysis({
    required this.engine,
    required this.conditionRating,
    required this.wearVsDamage,
    required this.severity,
    required this.tribunalCaption,
    required this.fairWearGuidance,
    required this.recommendedAction,
    required this.estimatedCostRange,
    required this.detectedTags,
  });

  factory AiConditionAnalysis.fromJson(Map<String, dynamic> json) {
    return AiConditionAnalysis(
      engine: json['engine'] as String? ?? 'leaseseal-rules-v1',
      conditionRating: ConditionRating.fromApi(json['conditionRating'] as String?),
      wearVsDamage: json['wearVsDamage'] as String? ?? 'pre_existing_defect',
      severity: json['severity'] as String? ?? 'low',
      tribunalCaption: json['tribunalCaption'] as String? ?? '',
      fairWearGuidance: json['fairWearGuidance'] as String? ?? '',
      recommendedAction: json['recommendedAction'] as String? ?? '',
      estimatedCostRange: json['estimatedCostRange'] as String? ?? r'$0',
      detectedTags: (json['detectedTags'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'engine': engine,
        'conditionRating': conditionRating.apiValue,
        'wearVsDamage': wearVsDamage,
        'severity': severity,
        'tribunalCaption': tribunalCaption,
        'fairWearGuidance': fairWearGuidance,
        'recommendedAction': recommendedAction,
        'estimatedCostRange': estimatedCostRange,
        'detectedTags': detectedTags,
      };
}

class EvidenceItem {
  final String id;
  final String name;
  final ConditionRating moveInRating;
  final ConditionRating? moveOutRating;
  final String moveInNotes;
  final String moveOutNotes;
  final String? moveInPhotoBase64;
  final String? moveInPhotoUrl;
  final String? moveInPhotoSha256;
  final String? moveOutPhotoBase64;
  final String? moveOutPhotoUrl;
  final String? moveOutPhotoSha256;
  final DateTime capturedAtUtc;
  final DateTime? moveOutCapturedAtUtc;
  final double? claimedDeduction;
  final AiConditionAnalysis? aiAnalysis;

  const EvidenceItem({
    required this.id,
    required this.name,
    required this.moveInRating,
    this.moveOutRating,
    this.moveInNotes = '',
    this.moveOutNotes = '',
    this.moveInPhotoBase64,
    this.moveInPhotoUrl,
    this.moveInPhotoSha256,
    this.moveOutPhotoBase64,
    this.moveOutPhotoUrl,
    this.moveOutPhotoSha256,
    required this.capturedAtUtc,
    this.moveOutCapturedAtUtc,
    this.claimedDeduction,
    this.aiAnalysis,
  });

  bool get hasMoveInPhoto =>
      (moveInPhotoBase64 != null && moveInPhotoBase64!.isNotEmpty) ||
      (moveInPhotoUrl != null && moveInPhotoUrl!.isNotEmpty) ||
      (moveInPhotoSha256 != null && moveInPhotoSha256!.isNotEmpty);

  bool get hasMoveOutPhoto =>
      (moveOutPhotoBase64 != null && moveOutPhotoBase64!.isNotEmpty) ||
      (moveOutPhotoUrl != null && moveOutPhotoUrl!.isNotEmpty) ||
      (moveOutPhotoSha256 != null && moveOutPhotoSha256!.isNotEmpty);

  bool get hasDiscrepancy {
    if (moveOutRating == null) return false;
    return moveOutRating!.index > moveInRating.index;
  }

  EvidenceItem copyWith({
    String? name,
    ConditionRating? moveInRating,
    ConditionRating? moveOutRating,
    String? moveInNotes,
    String? moveOutNotes,
    String? moveInPhotoBase64,
    String? moveInPhotoUrl,
    String? moveInPhotoSha256,
    String? moveOutPhotoBase64,
    String? moveOutPhotoUrl,
    String? moveOutPhotoSha256,
    DateTime? capturedAtUtc,
    DateTime? moveOutCapturedAtUtc,
    double? claimedDeduction,
    AiConditionAnalysis? aiAnalysis,
  }) {
    return EvidenceItem(
      id: id,
      name: name ?? this.name,
      moveInRating: moveInRating ?? this.moveInRating,
      moveOutRating: moveOutRating ?? this.moveOutRating,
      moveInNotes: moveInNotes ?? this.moveInNotes,
      moveOutNotes: moveOutNotes ?? this.moveOutNotes,
      moveInPhotoBase64: moveInPhotoBase64 ?? this.moveInPhotoBase64,
      moveInPhotoUrl: moveInPhotoUrl ?? this.moveInPhotoUrl,
      moveInPhotoSha256: moveInPhotoSha256 ?? this.moveInPhotoSha256,
      moveOutPhotoBase64: moveOutPhotoBase64 ?? this.moveOutPhotoBase64,
      moveOutPhotoUrl: moveOutPhotoUrl ?? this.moveOutPhotoUrl,
      moveOutPhotoSha256: moveOutPhotoSha256 ?? this.moveOutPhotoSha256,
      capturedAtUtc: capturedAtUtc ?? this.capturedAtUtc,
      moveOutCapturedAtUtc: moveOutCapturedAtUtc ?? this.moveOutCapturedAtUtc,
      claimedDeduction: claimedDeduction ?? this.claimedDeduction,
      aiAnalysis: aiAnalysis ?? this.aiAnalysis,
    );
  }

  Map<String, dynamic> toJson({bool includeBase64 = true}) => {
        'id': id,
        'name': name,
        'moveInRating': moveInRating.apiValue,
        'moveOutRating': moveOutRating?.apiValue,
        'moveInNotes': moveInNotes,
        'moveOutNotes': moveOutNotes,
        if (includeBase64) 'moveInPhotoBase64': moveInPhotoBase64,
        'moveInPhotoUrl': moveInPhotoUrl,
        'moveInPhotoSha256': moveInPhotoSha256,
        if (includeBase64) 'moveOutPhotoBase64': moveOutPhotoBase64,
        'moveOutPhotoUrl': moveOutPhotoUrl,
        'moveOutPhotoSha256': moveOutPhotoSha256,
        'capturedAtUtc': capturedAtUtc.toUtc().toIso8601String(),
        'moveOutCapturedAtUtc': moveOutCapturedAtUtc?.toUtc().toIso8601String(),
        'claimedDeduction': claimedDeduction,
        'aiAnalysis': aiAnalysis?.toJson(),
      };

  factory EvidenceItem.fromJson(Map<String, dynamic> json) {
    return EvidenceItem(
      id: json['id'] as String? ?? 'item_${DateTime.now().millisecondsSinceEpoch}',
      name: json['name'] as String? ?? 'Surface',
      moveInRating: ConditionRating.fromApi(json['moveInRating'] as String?),
      moveOutRating: json['moveOutRating'] != null
          ? ConditionRating.fromApi(json['moveOutRating'] as String?)
          : null,
      moveInNotes: json['moveInNotes'] as String? ?? '',
      moveOutNotes: json['moveOutNotes'] as String? ?? '',
      moveInPhotoBase64: json['moveInPhotoBase64'] as String?,
      moveInPhotoUrl: json['moveInPhotoUrl'] as String?,
      moveInPhotoSha256: json['moveInPhotoSha256'] as String?,
      moveOutPhotoBase64: json['moveOutPhotoBase64'] as String?,
      moveOutPhotoUrl: json['moveOutPhotoUrl'] as String?,
      moveOutPhotoSha256: json['moveOutPhotoSha256'] as String?,
      capturedAtUtc: DateTime.tryParse(json['capturedAtUtc'] as String? ?? '') ??
          DateTime.now().toUtc(),
      moveOutCapturedAtUtc: json['moveOutCapturedAtUtc'] != null
          ? DateTime.tryParse(json['moveOutCapturedAtUtc'] as String)
          : null,
      claimedDeduction: (json['claimedDeduction'] as num?)?.toDouble(),
      aiAnalysis: json['aiAnalysis'] is Map<String, dynamic>
          ? AiConditionAnalysis.fromJson(json['aiAnalysis'] as Map<String, dynamic>)
          : null,
    );
  }
}

class InspectionRoom {
  final String id;
  final String name;
  final String iconKey;
  final List<EvidenceItem> items;

  const InspectionRoom({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.items,
  });

  int get documentedCount =>
      items.where((i) => i.moveInNotes.isNotEmpty || i.hasMoveInPhoto).length;

  int get defectCount => items
      .where((i) =>
          i.moveInRating == ConditionRating.damaged ||
          i.moveInRating == ConditionRating.fair ||
          i.moveOutRating == ConditionRating.damaged)
      .length;

  double get completionRatio =>
      items.isEmpty ? 0 : (documentedCount / items.length).clamp(0.0, 1.0);

  InspectionRoom copyWith({
    String? name,
    String? iconKey,
    List<EvidenceItem>? items,
  }) {
    return InspectionRoom(
      id: id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toJson({bool includeBase64 = true}) => {
        'id': id,
        'name': name,
        'iconKey': iconKey,
        'items': items.map((e) => e.toJson(includeBase64: includeBase64)).toList(),
      };

  factory InspectionRoom.fromJson(Map<String, dynamic> json) {
    return InspectionRoom(
      id: json['id'] as String? ?? 'room_${DateTime.now().millisecondsSinceEpoch}',
      name: json['name'] as String? ?? 'Room',
      iconKey: json['iconKey'] as String? ?? 'home',
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => EvidenceItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class SealedCertificateRecord {
  final String sealId;
  final DateTime sealedAtUtc;
  final String manifestHash;
  final String serverSignature;
  final String verifyUrl;
  final InspectionPhase phase;
  final int itemCount;
  final int photoCount;
  final bool isServerVerified;

  const SealedCertificateRecord({
    required this.sealId,
    required this.sealedAtUtc,
    required this.manifestHash,
    required this.serverSignature,
    required this.verifyUrl,
    required this.phase,
    required this.itemCount,
    required this.photoCount,
    required this.isServerVerified,
  });

  Map<String, dynamic> toJson() => {
        'sealId': sealId,
        'sealedAtUtc': sealedAtUtc.toUtc().toIso8601String(),
        'manifestHash': manifestHash,
        'serverSignature': serverSignature,
        'verifyUrl': verifyUrl,
        'phase': phase.apiValue,
        'itemCount': itemCount,
        'photoCount': photoCount,
        'isServerVerified': isServerVerified,
      };

  factory SealedCertificateRecord.fromJson(Map<String, dynamic> json) {
    return SealedCertificateRecord(
      sealId: json['sealId'] as String? ?? 'LS-LOCAL',
      sealedAtUtc:
          DateTime.tryParse(json['sealedAtUtc'] as String? ?? '') ?? DateTime.now().toUtc(),
      manifestHash: json['manifestHash'] as String? ?? '',
      serverSignature: json['serverSignature'] as String? ?? '',
      verifyUrl: json['verifyUrl'] as String? ?? '',
      phase: InspectionPhase.fromApi(json['phase'] as String?),
      itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
      photoCount: (json['photoCount'] as num?)?.toInt() ?? 0,
      isServerVerified: json['isServerVerified'] as bool? ?? true,
    );
  }
}

class LeaseProperty {
  final String id;
  final String address;
  final String unitLabel;
  final String role; // 'tenant', 'landlord', 'host'
  final String jurisdictionCode;
  final double depositAmount;
  final DateTime leaseStartDate;
  final DateTime leaseEndDate;
  final String landlordOrAgentName;
  final String tenantName;
  final List<InspectionRoom> rooms;
  final List<SealedCertificateRecord> certificates;

  const LeaseProperty({
    required this.id,
    required this.address,
    this.unitLabel = '',
    this.role = 'tenant',
    required this.jurisdictionCode,
    required this.depositAmount,
    required this.leaseStartDate,
    required this.leaseEndDate,
    required this.landlordOrAgentName,
    required this.tenantName,
    required this.rooms,
    this.certificates = const [],
  });

  int get totalItems => rooms.fold(0, (s, r) => s + r.items.length);

  int get documentedItems => rooms.fold(0, (s, r) => s + r.documentedCount);

  int get photoCount => rooms.fold(
      0,
      (s, r) =>
          s + r.items.where((i) => i.hasMoveInPhoto || i.hasMoveOutPhoto).length);

  int get totalDefects => rooms.fold(0, (s, r) => s + r.defectCount);

  int get protectionScore {
    if (totalItems == 0) return 0;
    final coverage = (documentedItems / totalItems).clamp(0.0, 1.0) * 55;
    final photos = (photoCount / (totalItems * 0.6).clamp(1, 999)).clamp(0.0, 1.0) * 25;
    final sealBonus = certificates.isNotEmpty ? 20.0 : 0.0;
    return (coverage + photos + sealBonus).round().clamp(0, 100);
  }

  SealedCertificateRecord? get latestCertificate =>
      certificates.isEmpty ? null : certificates.first;

  String computeLocalManifestHash() {
    final digestInput = jsonEncode({
      'id': id,
      'address': address,
      'jurisdictionCode': jurisdictionCode,
      'depositAmount': depositAmount,
      'items': rooms
          .expand((r) => r.items.map((i) => {
                'room': r.name,
                'name': i.name,
                'in': i.moveInRating.apiValue,
                'out': i.moveOutRating?.apiValue,
                'inNotes': i.moveInNotes,
                'outNotes': i.moveOutNotes,
                'inSha': i.moveInPhotoSha256,
                'outSha': i.moveOutPhotoSha256,
              }))
          .toList(),
    });
    return sha256.convert(utf8.encode(digestInput)).toString();
  }

  LeaseProperty copyWith({
    String? address,
    String? unitLabel,
    String? role,
    String? jurisdictionCode,
    double? depositAmount,
    DateTime? leaseStartDate,
    DateTime? leaseEndDate,
    String? landlordOrAgentName,
    String? tenantName,
    List<InspectionRoom>? rooms,
    List<SealedCertificateRecord>? certificates,
  }) {
    return LeaseProperty(
      id: id,
      address: address ?? this.address,
      unitLabel: unitLabel ?? this.unitLabel,
      role: role ?? this.role,
      jurisdictionCode: jurisdictionCode ?? this.jurisdictionCode,
      depositAmount: depositAmount ?? this.depositAmount,
      leaseStartDate: leaseStartDate ?? this.leaseStartDate,
      leaseEndDate: leaseEndDate ?? this.leaseEndDate,
      landlordOrAgentName: landlordOrAgentName ?? this.landlordOrAgentName,
      tenantName: tenantName ?? this.tenantName,
      rooms: rooms ?? this.rooms,
      certificates: certificates ?? this.certificates,
    );
  }

  Map<String, dynamic> toJson({bool includeBase64 = true}) => {
        'id': id,
        'address': address,
        'unitLabel': unitLabel,
        'role': role,
        'jurisdictionCode': jurisdictionCode,
        'depositAmount': depositAmount,
        'leaseStartDate': leaseStartDate.toIso8601String(),
        'leaseEndDate': leaseEndDate.toIso8601String(),
        'landlordOrAgentName': landlordOrAgentName,
        'tenantName': tenantName,
        'rooms': rooms.map((e) => e.toJson(includeBase64: includeBase64)).toList(),
        'certificates': certificates.map((e) => e.toJson()).toList(),
      };

  factory LeaseProperty.fromJson(Map<String, dynamic> json) {
    return LeaseProperty(
      id: json['id'] as String? ?? 'prop_${DateTime.now().millisecondsSinceEpoch}',
      address: json['address'] as String? ?? 'Rental Property',
      unitLabel: json['unitLabel'] as String? ?? '',
      role: json['role'] as String? ?? 'tenant',
      jurisdictionCode: json['jurisdictionCode'] as String? ?? 'AU-NSW',
      depositAmount: (json['depositAmount'] as num?)?.toDouble() ?? 2400,
      leaseStartDate:
          DateTime.tryParse(json['leaseStartDate'] as String? ?? '') ?? DateTime.now(),
      leaseEndDate: DateTime.tryParse(json['leaseEndDate'] as String? ?? '') ??
          DateTime.now().add(const Duration(days: 365)),
      landlordOrAgentName: json['landlordOrAgentName'] as String? ?? 'Property Manager',
      tenantName: json['tenantName'] as String? ?? 'Tenant',
      rooms: (json['rooms'] as List<dynamic>? ?? [])
          .map((e) => InspectionRoom.fromJson(e as Map<String, dynamic>))
          .toList(),
      certificates: (json['certificates'] as List<dynamic>? ?? [])
          .map((e) => SealedCertificateRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class GeneratedLetter {
  final String engine;
  final String subject;
  final String body;
  final String statuteCitation;
  final String deadlineSummary;

  const GeneratedLetter({
    required this.engine,
    required this.subject,
    required this.body,
    required this.statuteCitation,
    required this.deadlineSummary,
  });

  factory GeneratedLetter.fromJson(Map<String, dynamic> json) {
    return GeneratedLetter(
      engine: json['engine'] as String? ?? 'leaseseal-rules-v1',
      subject: json['subject'] as String? ?? '',
      body: json['body'] as String? ?? '',
      statuteCitation: json['statuteCitation'] as String? ?? '',
      deadlineSummary: json['deadlineSummary'] as String? ?? '',
    );
  }
}

class UserProfile {
  final String uid;
  final String email;
  final String name;
  final bool isGuest;

  const UserProfile({
    required this.uid,
    required this.email,
    required this.name,
    required this.isGuest,
  });

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'email': email,
        'name': name,
        'isGuest': isGuest,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      uid: json['uid'] as String? ?? 'local',
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? 'Inspector',
      isGuest: json['isGuest'] as bool? ?? true,
    );
  }
}

List<InspectionRoom> buildStandardRoomTemplate() {
  final now = DateTime.now().toUtc();
  return [
    InspectionRoom(
      id: 'room_kitchen',
      name: 'Kitchen',
      iconKey: 'kitchen',
      items: [
        EvidenceItem(id: 'k1', name: 'Benchtops & Splashback', moveInRating: ConditionRating.good, capturedAtUtc: now),
        EvidenceItem(id: 'k2', name: 'Oven, Cooktop & Rangehood', moveInRating: ConditionRating.good, capturedAtUtc: now),
        EvidenceItem(id: 'k3', name: 'Sink, Tapware & Under-Sink Seal', moveInRating: ConditionRating.good, capturedAtUtc: now),
        EvidenceItem(id: 'k4', name: 'Cabinets, Hinges & Flooring', moveInRating: ConditionRating.good, capturedAtUtc: now),
      ],
    ),
    InspectionRoom(
      id: 'room_living',
      name: 'Living Room',
      iconKey: 'living',
      items: [
        EvidenceItem(id: 'l1', name: 'Walls, Skirting & Paint', moveInRating: ConditionRating.good, capturedAtUtc: now),
        EvidenceItem(id: 'l2', name: 'Flooring / Carpet Condition', moveInRating: ConditionRating.good, capturedAtUtc: now),
        EvidenceItem(id: 'l3', name: 'Windows, Blinds & Flyscreens', moveInRating: ConditionRating.good, capturedAtUtc: now),
      ],
    ),
    InspectionRoom(
      id: 'room_bath',
      name: 'Bathroom',
      iconKey: 'bath',
      items: [
        EvidenceItem(id: 'b1', name: 'Shower Screen, Grout & Silicone', moveInRating: ConditionRating.good, capturedAtUtc: now),
        EvidenceItem(id: 'b2', name: 'Vanity, Mirror & Exhaust Fan', moveInRating: ConditionRating.good, capturedAtUtc: now),
        EvidenceItem(id: 'b3', name: 'Toilet & Floor Tiles', moveInRating: ConditionRating.good, capturedAtUtc: now),
      ],
    ),
    InspectionRoom(
      id: 'room_bedroom',
      name: 'Primary Bedroom',
      iconKey: 'bed',
      items: [
        EvidenceItem(id: 'bd1', name: 'Walls & Picture Hooks', moveInRating: ConditionRating.good, capturedAtUtc: now),
        EvidenceItem(id: 'bd2', name: 'Carpet & Wardrobe Tracks', moveInRating: ConditionRating.good, capturedAtUtc: now),
      ],
    ),
    InspectionRoom(
      id: 'room_keys',
      name: 'Keys, Meters & Entry',
      iconKey: 'key',
      items: [
        EvidenceItem(id: 'ky1', name: 'Keys, Fobs & Garage Remotes', moveInRating: ConditionRating.excellent, capturedAtUtc: now),
        EvidenceItem(id: 'ky2', name: 'Electricity / Gas / Water Meters', moveInRating: ConditionRating.excellent, capturedAtUtc: now),
      ],
    ),
  ];
}

LeaseProperty buildDemoSampleProperty() {
  final start = DateTime.now().subtract(const Duration(days: 340));
  final end = DateTime.now().add(const Duration(days: 25));
  final moveInUtc = start.toUtc();
  final moveOutUtc = DateTime.now().toUtc();

  return LeaseProperty(
    id: 'prop_demo_surry_hills',
    address: '148 Crown Street, Surry Hills',
    unitLabel: 'Apt 4B · 2 Bed',
    role: 'tenant',
    jurisdictionCode: 'AU-NSW',
    depositAmount: 3400,
    leaseStartDate: start,
    leaseEndDate: end,
    landlordOrAgentName: 'Harbourview Property Management',
    tenantName: 'Alex Mercer',
    rooms: [
      InspectionRoom(
        id: 'demo_kitchen',
        name: 'Kitchen',
        iconKey: 'kitchen',
        items: [
          EvidenceItem(
            id: 'dk1',
            name: 'Stone Benchtop & Edge',
            moveInRating: ConditionRating.fair,
            moveOutRating: ConditionRating.fair,
            moveInNotes: 'Pre-existing 3cm hairline scratch left of stainless sink; documented on handover day.',
            moveOutNotes: 'Unchanged from move-in baseline; surface clean and sealed.',
            moveInPhotoSha256: 'a94a8fe5ccb19ba61c4c0873d391e987982fbbd3012f7e49',
            moveOutPhotoSha256: 'c4ca4238a0b923820dcc509a6f75849b90ab312f98ab210c',
            capturedAtUtc: moveInUtc,
            moveOutCapturedAtUtc: moveOutUtc,
            claimedDeduction: 450,
          ),
          EvidenceItem(
            id: 'dk2',
            name: 'Oven Interior & Cooktop',
            moveInRating: ConditionRating.good,
            moveOutRating: ConditionRating.excellent,
            moveInNotes: 'Light carbon marks on bottom oven rack; all 4 induction zones tested working.',
            moveOutNotes: 'Professionally degreased prior to handover; glass spotless.',
            moveInPhotoSha256: '9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822c',
            moveOutPhotoSha256: '7d793037a0760186574b0282f2f435e789ab2310f4c55601',
            capturedAtUtc: moveInUtc,
            moveOutCapturedAtUtc: moveOutUtc,
          ),
          EvidenceItem(
            id: 'dk3',
            name: 'Under-Sink Plumbing & Cabinet',
            moveInRating: ConditionRating.damaged,
            moveOutRating: ConditionRating.damaged,
            moveInNotes: 'Pre-existing water swelling along rear baseboard under trap; reported to agent at entry.',
            moveOutNotes: 'Identical pre-existing swelling; dry at exit inspection.',
            moveInPhotoSha256: '2c26b46b68ffc68ff99b453c1d30413413422d706483bfa0',
            capturedAtUtc: moveInUtc,
            claimedDeduction: 320,
          ),
        ],
      ),
      InspectionRoom(
        id: 'demo_living',
        name: 'Living Room',
        iconKey: 'living',
        items: [
          EvidenceItem(
            id: 'dl1',
            name: 'North Wall & Skirting Boards',
            moveInRating: ConditionRating.fair,
            moveOutRating: ConditionRating.fair,
            moveInNotes: 'Two faint furniture scuffs near balcony door and 3 patched picture hooks.',
            moveOutNotes: 'Minor ordinary living wear consistent with 12-month tenancy.',
            moveInPhotoSha256: '4e07408562bedb8b60ce05c1decfe3ad16b72230967de01f',
            capturedAtUtc: moveInUtc,
            claimedDeduction: 280,
          ),
          EvidenceItem(
            id: 'dl2',
            name: 'Timber Floorboards',
            moveInRating: ConditionRating.good,
            moveOutRating: ConditionRating.good,
            moveInNotes: 'Clean oak boards with normal micro-scratches along hallway entry.',
            moveOutNotes: 'Swept, mopped, no deep gouges or stains.',
            moveInPhotoSha256: '6b86b273ff34fce19d6b804eff5a3f5747ada4eaa22f1d49',
            capturedAtUtc: moveInUtc,
          ),
        ],
      ),
      InspectionRoom(
        id: 'demo_bath',
        name: 'Bathroom',
        iconKey: 'bath',
        items: [
          EvidenceItem(
            id: 'db1',
            name: 'Shower Screen & Silicone Seal',
            moveInRating: ConditionRating.good,
            moveOutRating: ConditionRating.good,
            moveInNotes: 'Glass clear, silicone intact with slight yellowing at lower corner.',
            moveOutNotes: 'Descaled and mould-free at exit.',
            moveInPhotoSha256: 'd4735e3a265e16eee03f59718b9b5d03019c07d8b6c51f90',
            capturedAtUtc: moveInUtc,
          ),
          EvidenceItem(
            id: 'db2',
            name: 'Vanity Basin & Mirror',
            moveInRating: ConditionRating.excellent,
            moveOutRating: ConditionRating.excellent,
            moveInNotes: 'Zero chips or silvering; drain clear.',
            moveOutNotes: 'Verified clean and intact.',
            capturedAtUtc: moveInUtc,
          ),
        ],
      ),
      InspectionRoom(
        id: 'demo_keys',
        name: 'Keys & Utility Meters',
        iconKey: 'key',
        items: [
          EvidenceItem(
            id: 'dky1',
            name: '2x Security Fobs, 2x Front Keys, 1x Mailbox',
            moveInRating: ConditionRating.excellent,
            moveOutRating: ConditionRating.excellent,
            moveInNotes: 'Full key set photographed laid flat on kitchen counter.',
            moveOutNotes: 'All 5 items returned to agent desk.',
            moveInPhotoSha256: 'ef2d127de37b942baad06145e54b0c619a1f22327b2ebbcf',
            capturedAtUtc: moveInUtc,
          ),
        ],
      ),
    ],
    certificates: const [],
  );
}
