import 'package:cloud_firestore/cloud_firestore.dart';

class WorkerModel {
  final String uid;
  final String fullName;
  final String nameLower;
  final String? photoUrl;
  final String city;
  final List<String> categoryIds;
  final String primaryCategoryId;
  final List<String> skills;
  final int experienceYears;
  final double dailyRate;
  final double visitFee;
  final String? about;
  final List<String> workAreas;
  final List<Map<String, dynamic>> portfolio;
  final Map<String, dynamic>? location; // {lat, lng, geohash}
  final Map<String, dynamic>?
      availability; // {online, days, startTime, endTime, radiusKm, emergency}
  final Map<String, dynamic>? ratingData; // {sum, count, avg}
  final int jobsCompleted;
  final Map<String, dynamic>?
      verification; // {status, submittedAt, reviewedAt, reviewedBy, rejectReason, attempt}
  final Map<String, dynamic>?
      badges; // {cnicVerified, policeVerified, skillVerified}
  final bool isVerified;
  final Map<String, dynamic>?
      onboarding; // {step: registration|category|description|portfolio|preview|verification|done}
  final String? employedBy;
  final String? contractId;
  final String? type; // skilled | unskilled
  final String status; // active | suspended | blocked | delete_requested
  final double? monthlyRate;
  final Timestamp? lastJobsSeenAt;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  // Backwards-compatibility getters
  String get name => fullName;
  String get profession =>
      primaryCategoryId.isNotEmpty ? primaryCategoryId : 'Worker';
  String? get profilePicUrl => photoUrl;
  String? get bio => about;
  String get workArea => workAreas.isNotEmpty ? workAreas.first : '';
  int get totalJobs => jobsCompleted;
  String get verificationStatus =>
      (verification?['status'] as String?) ??
      (isVerified ? 'approved' : 'draft');
  double get rating => (ratingData?['avg'] as num?)?.toDouble() ?? 0.0;
  bool get isAvailable {
    if (availability != null) {
      if (availability!['online'] is bool)
        return availability!['online'] as bool;
      if (availability!['isOnline'] is bool)
        return availability!['isOnline'] as bool;
    }
    return true;
  }

  double? get lat => (location?['lat'] as num?)?.toDouble();
  double? get lng => (location?['lng'] as num?)?.toDouble();
  String? get geohash => location?['geohash'] as String?;
  final String phone;
  String get cnic => '';
  String? get cnicUrl => null;
  String? get certificateUrl => null;
  Map<String, dynamic>? get verificationDocuments => null;

  const WorkerModel._({
    required this.uid,
    required this.fullName,
    required this.nameLower,
    this.photoUrl,
    this.phone = '',
    this.city = '',
    this.categoryIds = const [],
    this.primaryCategoryId = '',
    this.skills = const [],
    this.experienceYears = 0,
    this.dailyRate = 0,
    this.visitFee = 0,
    this.about,
    this.workAreas = const [],
    this.portfolio = const [],
    this.location,
    this.availability,
    this.ratingData,
    this.jobsCompleted = 0,
    this.verification,
    this.badges,
    this.isVerified = false,
    this.onboarding,
    this.employedBy,
    this.contractId,
    this.type,
    this.status = 'active',
    this.monthlyRate,
    this.lastJobsSeenAt,
    this.createdAt,
    this.updatedAt,
  });

  /// Factory constructor that supports new spec fields and all legacy arguments
  factory WorkerModel({
    required String uid,
    String? fullName,
    String? name,
    String? nameLower,
    String? photoUrl,
    String? profilePicUrl,
    String city = '',
    List<String> categoryIds = const [],
    String? primaryCategoryId,
    String? profession,
    List<String> skills = const [],
    int experienceYears = 0,
    double dailyRate = 0,
    double visitFee = 0,
    String? about,
    String? bio,
    List<String> workAreas = const [],
    String? workArea,
    List<Map<String, dynamic>> portfolio = const [],
    Map<String, dynamic>? location,
    double? lat,
    double? lng,
    String? geohash,
    Map<String, dynamic>? availability,
    bool? isAvailable,
    Map<String, dynamic>? ratingData,
    double? rating,
    int jobsCompleted = 0,
    int? totalJobs,
    Map<String, dynamic>? verification,
    String? verificationStatus,
    Map<String, dynamic>? badges,
    bool isVerified = false,
    Map<String, dynamic>? onboarding,
    String? employedBy,
    String? contractId,
    String? type,
    String status = 'active',
    double? monthlyRate,
    Timestamp? lastJobsSeenAt,
    Timestamp? createdAt,
    Timestamp? updatedAt,
    // Safely accepted legacy fields
    String? phone,
    String? cnic,
    String? cnicUrl,
    String? certificateUrl,
    Map<String, dynamic>? verificationDocuments,
  }) {
    final resolvedName = fullName ?? name ?? '';
    final resolvedLower = nameLower ??
        (resolvedName.isNotEmpty ? resolvedName.toLowerCase() : '');
    final resolvedPhoto = photoUrl ?? profilePicUrl;
    final resolvedAbout = about ?? bio;
    final resolvedPrimaryCat = primaryCategoryId ??
        profession ??
        (categoryIds.isNotEmpty ? categoryIds.first : '');
    final resolvedAreas = workAreas.isNotEmpty
        ? workAreas
        : (workArea != null && workArea.isNotEmpty
            ? [workArea]
            : const <String>[]);
    final resolvedJobs = jobsCompleted > 0 ? jobsCompleted : (totalJobs ?? 0);

    Map<String, dynamic>? resolvedLoc = location;
    if (resolvedLoc == null && lat != null && lng != null) {
      resolvedLoc = {
        'lat': lat,
        'lng': lng,
        if (geohash != null) 'geohash': geohash,
      };
    }

    Map<String, dynamic>? resolvedAvail = availability;
    if (resolvedAvail == null && isAvailable != null) {
      resolvedAvail = {
        'online': isAvailable,
        'isOnline': isAvailable,
      };
    }

    Map<String, dynamic>? resolvedRating = ratingData;
    if (resolvedRating == null && rating != null) {
      resolvedRating = {
        'sum': rating,
        'count': 1,
        'avg': rating,
      };
    }

    Map<String, dynamic>? resolvedVerif = verification;
    if (resolvedVerif == null && verificationStatus != null) {
      resolvedVerif = {
        'status': verificationStatus,
      };
    }

    return WorkerModel._(
      uid: uid,
      fullName: resolvedName,
      nameLower: resolvedLower,
      photoUrl: resolvedPhoto,
      city: city,
      categoryIds: categoryIds,
      primaryCategoryId: resolvedPrimaryCat,
      skills: skills,
      experienceYears: experienceYears,
      dailyRate: dailyRate,
      visitFee: visitFee,
      about: resolvedAbout,
      workAreas: resolvedAreas,
      portfolio: portfolio,
      location: resolvedLoc,
      availability: resolvedAvail,
      ratingData: resolvedRating,
      jobsCompleted: resolvedJobs,
      verification: resolvedVerif,
      badges: badges,
      isVerified: isVerified,
      phone: phone ?? '',
      onboarding: onboarding,
      employedBy: employedBy,
      contractId: contractId,
      type: type,
      status: status,
      monthlyRate: monthlyRate,
      lastJobsSeenAt: lastJobsSeenAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory WorkerModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};

    final rawLoc = data['location'] as Map<String, dynamic>?;
    final parsedLat = (data['lat'] as num?)?.toDouble() ??
        (rawLoc != null ? (rawLoc['lat'] as num?)?.toDouble() : null);
    final parsedLng = (data['lng'] as num?)?.toDouble() ??
        (rawLoc != null ? (rawLoc['lng'] as num?)?.toDouble() : null);
    final parsedGeohash = (data['geohash'] as String?) ??
        (rawLoc != null ? rawLoc['geohash'] as String? : null);

    final resolvedLoc = (parsedLat != null && parsedLng != null)
        ? {
            'lat': parsedLat,
            'lng': parsedLng,
            if (parsedGeohash != null) 'geohash': parsedGeohash,
          }
        : rawLoc;

    final rawVerif = data['verification'] as Map<String, dynamic>?;
    final verifStatus = ((rawVerif?['status'] as String?) ??
            (data['verificationStatus'] as String?) ??
            (data['status'] as String?) ??
            'draft')
        .toLowerCase();
    final isVerif = data['isVerified'] == true ||
        data['isVerified'] == 'true' ||
        verifStatus == 'approved' ||
        verifStatus == 'verified';

    final fName =
        (data['fullName'] as String?) ?? (data['name'] as String?) ?? '';
    final fPhoto =
        (data['photoUrl'] as String?) ?? (data['profilePicUrl'] as String?);
    final fAbout = (data['about'] as String?) ?? (data['bio'] as String?);

    // Categories
    List<String> cats = [];
    if (data['categoryIds'] is List) {
      cats = List<String>.from(data['categoryIds'] as List);
    }
    final primaryCat = (data['primaryCategoryId'] as String?) ??
        (data['profession'] as String?) ??
        (cats.isNotEmpty ? cats.first : '');

    // Work Areas
    List<String> areas = [];
    if (data['workAreas'] is List) {
      areas = List<String>.from(data['workAreas'] as List);
    } else if (data['workArea'] is String &&
        (data['workArea'] as String).isNotEmpty) {
      areas = [data['workArea'] as String];
    }

    // Portfolio
    List<Map<String, dynamic>> port = [];
    if (data['portfolio'] is List) {
      port = (data['portfolio'] as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    // Rating
    Map<String, dynamic>? rData = data['rating'] as Map<String, dynamic>?;
    if (rData == null && data['rating'] is num) {
      rData = {
        'sum': (data['rating'] as num).toDouble(),
        'count': 1,
        'avg': (data['rating'] as num).toDouble(),
      };
    }

    return WorkerModel(
      uid: doc.id,
      fullName: fName,
      nameLower: (data['nameLower'] as String?) ?? fName.toLowerCase(),
      photoUrl: fPhoto,
      city: data['city'] as String? ?? '',
      categoryIds: cats,
      primaryCategoryId: primaryCat,
      skills: List<String>.from(data['skills'] ?? []),
      experienceYears: (data['experienceYears'] as num?)?.toInt() ?? 0,
      dailyRate: (data['dailyRate'] as num?)?.toDouble() ?? 0.0,
      visitFee: (data['visitFee'] as num?)?.toDouble() ?? 0.0,
      about: fAbout,
      workAreas: areas,
      portfolio: port,
      location: resolvedLoc,
      availability: data['availability'] as Map<String, dynamic>?,
      ratingData: rData,
      jobsCompleted: (data['jobsCompleted'] as num?)?.toInt() ??
          (data['totalJobs'] as num?)?.toInt() ??
          0,
      verification: rawVerif,
      badges: data['badges'] as Map<String, dynamic>?,
      isVerified: isVerif,
      phone: (data['phone'] as String?) ?? (data['mobile'] as String?) ?? '',
      onboarding: data['onboarding'] as Map<String, dynamic>?,
      employedBy: data['employedBy']?.toString(),
      contractId: data['contractId']?.toString(),
      type: data['type']?.toString(),
      status: data['status']?.toString() ?? 'active',
      monthlyRate: (data['monthlyRate'] as num?)?.toDouble(),
      lastJobsSeenAt: data['lastJobsSeenAt'] as Timestamp?,
      createdAt: data['createdAt'] as Timestamp?,
      updatedAt: data['updatedAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'fullName': fullName,
        'nameLower': nameLower.isNotEmpty ? nameLower : fullName.toLowerCase(),
        if (phone.isNotEmpty) 'phone': phone,
        if (photoUrl != null) 'photoUrl': photoUrl,
        if (photoUrl != null)
          'profilePicUrl': photoUrl, // backwards compatibility
        'city': city,
        'categoryIds': categoryIds,
        'primaryCategoryId': primaryCategoryId,
        'profession': primaryCategoryId, // backwards compatibility
        'skills': skills,
        'experienceYears': experienceYears,
        'dailyRate': dailyRate,
        'visitFee': visitFee,
        if (about != null) 'about': about,
        if (about != null) 'bio': about, // backwards compatibility
        'workAreas': workAreas,
        if (workAreas.isNotEmpty)
          'workArea': workAreas.first, // backwards compatibility
        'portfolio': portfolio,
        if (location != null) 'location': location,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
        if (geohash != null) 'geohash': geohash,
        if (availability != null) 'availability': availability,
        if (ratingData != null) 'rating': ratingData,
        'jobsCompleted': jobsCompleted,
        'totalJobs': jobsCompleted, // backwards compatibility
        'isVerified': isVerified,
        if (verification != null) 'verification': verification,
        if (badges != null) 'badges': badges,
        if (onboarding != null) 'onboarding': onboarding,
        'employedBy': employedBy,
        if (contractId != null) 'contractId': contractId,
        if (type != null) 'type': type,
        if (monthlyRate != null) 'monthlyRate': monthlyRate,
        if (lastJobsSeenAt != null) 'lastJobsSeenAt': lastJobsSeenAt,
        if (createdAt != null) 'createdAt': createdAt,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  WorkerModel copyWith({
    String? uid,
    String? fullName,
    String? nameLower,
    String? photoUrl,
    String? city,
    List<String>? categoryIds,
    String? primaryCategoryId,
    List<String>? skills,
    int? experienceYears,
    double? dailyRate,
    double? visitFee,
    String? about,
    List<String>? workAreas,
    List<Map<String, dynamic>>? portfolio,
    Map<String, dynamic>? location,
    Map<String, dynamic>? availability,
    Map<String, dynamic>? ratingData,
    int? jobsCompleted,
    Map<String, dynamic>? verification,
    Map<String, dynamic>? badges,
    bool? isVerified,
    String? phone,
    Map<String, dynamic>? onboarding,
    String? employedBy,
    String? contractId,
    String? type,
    String status = 'active',
    double? monthlyRate,
    Timestamp? lastJobsSeenAt,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    return WorkerModel(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      nameLower: nameLower ?? this.nameLower,
      photoUrl: photoUrl ?? this.photoUrl,
      city: city ?? this.city,
      categoryIds: categoryIds ?? this.categoryIds,
      primaryCategoryId: primaryCategoryId ?? this.primaryCategoryId,
      skills: skills ?? this.skills,
      experienceYears: experienceYears ?? this.experienceYears,
      dailyRate: dailyRate ?? this.dailyRate,
      visitFee: visitFee ?? this.visitFee,
      about: about ?? this.about,
      workAreas: workAreas ?? this.workAreas,
      portfolio: portfolio ?? this.portfolio,
      location: location ?? this.location,
      availability: availability ?? this.availability,
      ratingData: ratingData ?? this.ratingData,
      jobsCompleted: jobsCompleted ?? this.jobsCompleted,
      verification: verification ?? this.verification,
      badges: badges ?? this.badges,
      isVerified: isVerified ?? this.isVerified,
      phone: phone ?? this.phone,
      onboarding: onboarding ?? this.onboarding,
      employedBy: employedBy ?? this.employedBy,
      contractId: contractId ?? this.contractId,
      lastJobsSeenAt: lastJobsSeenAt ?? this.lastJobsSeenAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
