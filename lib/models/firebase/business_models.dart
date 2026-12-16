import 'package:cloud_firestore/cloud_firestore.dart';

class BusinessVerificationInfo {
  final String status; // draft|submitted|inReview|approved|rejected|suspended
  final Timestamp? submittedAt;
  final Timestamp? reviewedAt;
  final String? reviewedBy;
  final String? rejectReason;
  final int attempt;

  const BusinessVerificationInfo({
    this.status = 'draft',
    this.submittedAt,
    this.reviewedAt,
    this.reviewedBy,
    this.rejectReason,
    this.attempt = 0,
  });

  factory BusinessVerificationInfo.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const BusinessVerificationInfo();
    return BusinessVerificationInfo(
      status: (map['status'] as String?) ?? 'draft',
      submittedAt: map['submittedAt'] as Timestamp?,
      reviewedAt: map['reviewedAt'] as Timestamp?,
      reviewedBy: map['reviewedBy'] as String?,
      rejectReason: map['rejectReason'] as String?,
      attempt: (map['attempt'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'status': status,
        if (submittedAt != null) 'submittedAt': submittedAt,
        if (reviewedAt != null) 'reviewedAt': reviewedAt,
        if (reviewedBy != null) 'reviewedBy': reviewedBy,
        if (rejectReason != null) 'rejectReason': rejectReason,
        'attempt': attempt,
      };
}

class BusinessCounters {
  final int active;
  final int leave;
  final int terminated;

  const BusinessCounters({
    this.active = 0,
    this.leave = 0,
    this.terminated = 0,
  });

  int get total => active + leave + terminated;

  factory BusinessCounters.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const BusinessCounters();
    return BusinessCounters(
      active: (map['active'] as num?)?.toInt() ?? 0,
      leave: (map['leave'] as num?)?.toInt() ?? 0,
      terminated: (map['terminated'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'active': active,
        'leave': leave,
        'terminated': terminated,
      };
}

class BusinessModel {
  final String uid;
  final String companyName;
  final String companyNameLower;
  final String contactPerson;
  final String phone;
  final String businessType;
  final String city;
  final String area;
  final Map<String, dynamic>? location; // {lat, lng, geohash}
  final BusinessVerificationInfo verification;
  final Map<String, dynamic> badges; // {ntnVerified: bool}
  final bool isVerified;
  final BusinessCounters counters;
  final int openPosts;
  final Timestamp? createdAt;

  const BusinessModel({
    required this.uid,
    required this.companyName,
    required this.companyNameLower,
    required this.contactPerson,
    required this.phone,
    required this.businessType,
    required this.city,
    this.area = '',
    this.location,
    this.verification = const BusinessVerificationInfo(),
    this.badges = const {'ntnVerified': false},
    this.isVerified = false,
    this.counters = const BusinessCounters(),
    this.openPosts = 0,
    this.createdAt,
  });

  bool get isApproved => verification.status == 'approved';
  bool get ntnVerified => badges['ntnVerified'] == true;

  factory BusinessModel.fromMap(Map<String, dynamic> data, String uid) {
    final verMap = data['verification'] is Map
        ? Map<String, dynamic>.from(data['verification'] as Map)
        : null;
    final countersMap = data['counters'] is Map
        ? Map<String, dynamic>.from(data['counters'] as Map)
        : null;
    final badgesMap = data['badges'] is Map
        ? Map<String, dynamic>.from(data['badges'] as Map)
        : const <String, dynamic>{'ntnVerified': false};
    final locMap = data['location'] is Map
        ? Map<String, dynamic>.from(data['location'] as Map)
        : null;

    return BusinessModel(
      uid: uid,
      companyName: (data['companyName'] as String?) ?? '',
      companyNameLower: (data['companyNameLower'] as String?) ??
          ((data['companyName'] as String?) ?? '').toLowerCase(),
      contactPerson: (data['contactPerson'] as String?) ?? '',
      phone: (data['phone'] as String?) ?? '',
      businessType: (data['businessType'] as String?) ?? '',
      city: (data['city'] as String?) ?? '',
      area: (data['area'] as String?) ?? '',
      location: locMap,
      verification: BusinessVerificationInfo.fromMap(verMap),
      badges: badgesMap,
      isVerified: data['isVerified'] == true,
      counters: BusinessCounters.fromMap(countersMap),
      openPosts: (data['openPosts'] as num?)?.toInt() ?? 0,
      createdAt: data['createdAt'] as Timestamp?,
    );
  }

  factory BusinessModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return BusinessModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() => {
        'companyName': companyName,
        'companyNameLower': companyNameLower,
        'contactPerson': contactPerson,
        'phone': phone,
        'businessType': businessType,
        'city': city,
        'area': area,
        if (location != null) 'location': location,
        'verification': verification.toMap(),
        'badges': badges,
        'isVerified': isVerified,
        'counters': counters.toMap(),
        'openPosts': openPosts,
        'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      };
}

class BusinessDocModel {
  final String docId; // secp|addressProof|contactCnic|ntnCertificate
  final String docType;
  final String label;
  final String url;
  final String publicId;
  final String status; // uploaded|approved|rejected
  final String? rejectReason;
  final int version;
  final Timestamp? uploadedAt;
  final Timestamp? reviewedAt;
  final String? reviewedBy;

  const BusinessDocModel({
    required this.docId,
    required this.docType,
    required this.label,
    required this.url,
    required this.publicId,
    this.status = 'uploaded',
    this.rejectReason,
    this.version = 1,
    this.uploadedAt,
    this.reviewedAt,
    this.reviewedBy,
  });

  factory BusinessDocModel.fromMap(Map<String, dynamic> data, String docId) {
    return BusinessDocModel(
      docId: docId,
      docType: (data['docType'] as String?) ?? docId,
      label: (data['label'] as String?) ?? '',
      url: (data['url'] as String?) ?? '',
      publicId: (data['publicId'] as String?) ?? '',
      status: (data['status'] as String?) ?? 'uploaded',
      rejectReason: data['rejectReason'] as String?,
      version: (data['version'] as num?)?.toInt() ?? 1,
      uploadedAt: data['uploadedAt'] as Timestamp?,
      reviewedAt: data['reviewedAt'] as Timestamp?,
      reviewedBy: data['reviewedBy'] as String?,
    );
  }

  factory BusinessDocModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return BusinessDocModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() => {
        'docType': docType,
        'label': label,
        'url': url,
        'publicId': publicId,
        'status': status,
        if (rejectReason != null) 'rejectReason': rejectReason,
        'version': version,
        'uploadedAt': uploadedAt ?? FieldValue.serverTimestamp(),
        if (reviewedAt != null) 'reviewedAt': reviewedAt,
        if (reviewedBy != null) 'reviewedBy': reviewedBy,
      };
}

class BusinessJobPosition {
  final String jobId;
  final String title;
  final String categoryId;
  final int workersNeeded;
  final int salary; // PKR integer

  const BusinessJobPosition({
    required this.jobId,
    required this.title,
    required this.categoryId,
    required this.workersNeeded,
    required this.salary,
  });

  factory BusinessJobPosition.fromMap(Map<String, dynamic> data) {
    return BusinessJobPosition(
      jobId: (data['jobId'] as String?) ?? '',
      title: (data['title'] as String?) ?? '',
      categoryId: (data['categoryId'] as String?) ?? '',
      workersNeeded: (data['workersNeeded'] as num?)?.toInt() ?? 1,
      salary: (data['salary'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'jobId': jobId,
        'title': title,
        'categoryId': categoryId,
        'workersNeeded': workersNeeded,
        'salary': salary,
      };
}

class BusinessJobPostModel {
  final String id;
  final String title;
  final List<BusinessJobPosition> positions;
  final int totalRoles;
  final int totalWorkers;
  final String city;
  final String area;
  final String status; // open|closed
  final Timestamp? createdAt;

  const BusinessJobPostModel({
    required this.id,
    required this.title,
    required this.positions,
    required this.totalRoles,
    required this.totalWorkers,
    required this.city,
    this.area = '',
    this.status = 'open',
    this.createdAt,
  });

  factory BusinessJobPostModel.fromMap(Map<String, dynamic> data, String id) {
    final rawPos = (data['positions'] as List?) ?? const [];
    final positions = rawPos
        .whereType<Map>()
        .map((m) => BusinessJobPosition.fromMap(Map<String, dynamic>.from(m)))
        .toList();

    return BusinessJobPostModel(
      id: id,
      title: (data['title'] as String?) ?? '',
      positions: positions,
      totalRoles: (data['totalRoles'] as num?)?.toInt() ?? positions.length,
      totalWorkers: (data['totalWorkers'] as num?)?.toInt() ?? 0,
      city: (data['city'] as String?) ?? '',
      area: (data['area'] as String?) ?? '',
      status: (data['status'] as String?) ?? 'open',
      createdAt: data['createdAt'] as Timestamp?,
    );
  }

  factory BusinessJobPostModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return BusinessJobPostModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'positions': positions.map((p) => p.toMap()).toList(),
        'totalRoles': totalRoles,
        'totalWorkers': totalWorkers,
        'city': city,
        'area': area,
        'status': status,
        'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      };
}

class BusinessStaffModel {
  final String workerId;
  final String name;
  final String? photoUrl;
  final String roleTitle;
  final String categoryId;
  final String status; // active|leave|terminated
  final String contractId;
  final Timestamp? hiredAt;
  final Timestamp? endedAt;
  final String? endReason;

  const BusinessStaffModel({
    required this.workerId,
    required this.name,
    this.photoUrl,
    required this.roleTitle,
    required this.categoryId,
    this.status = 'active',
    required this.contractId,
    this.hiredAt,
    this.endedAt,
    this.endReason,
  });

  factory BusinessStaffModel.fromMap(Map<String, dynamic> data, String id) {
    return BusinessStaffModel(
      workerId: id,
      name: (data['name'] as String?) ?? '',
      photoUrl: data['photoUrl'] as String?,
      roleTitle: (data['roleTitle'] as String?) ?? '',
      categoryId: (data['categoryId'] as String?) ?? '',
      status: (data['status'] as String?) ?? 'active',
      contractId: (data['contractId'] as String?) ?? '',
      hiredAt: data['hiredAt'] as Timestamp?,
      endedAt: data['endedAt'] as Timestamp?,
      endReason: data['endReason'] as String?,
    );
  }

  factory BusinessStaffModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return BusinessStaffModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        if (photoUrl != null) 'photoUrl': photoUrl,
        'roleTitle': roleTitle,
        'categoryId': categoryId,
        'status': status,
        'contractId': contractId,
        'hiredAt': hiredAt ?? FieldValue.serverTimestamp(),
        if (endedAt != null) 'endedAt': endedAt,
        if (endReason != null) 'endReason': endReason,
      };
}

class BusinessAttendanceRecord {
  final String staffId;
  final String status; // present|late|absent|leave
  final String? checkIn;
  final String? checkOut;
  final String markedBy; // business|self
  final Timestamp? updatedAt;

  const BusinessAttendanceRecord({
    required this.staffId,
    required this.status,
    this.checkIn,
    this.checkOut,
    this.markedBy = 'business',
    this.updatedAt,
  });

  bool get isOnDuty =>
      (status == 'present' || status == 'late') &&
      (checkOut == null || checkOut!.trim().isEmpty);

  factory BusinessAttendanceRecord.fromMap(
      Map<String, dynamic> data, String staffId) {
    return BusinessAttendanceRecord(
      staffId: staffId,
      status: (data['status'] as String?) ?? 'absent',
      checkIn: data['checkIn'] as String?,
      checkOut: data['checkOut'] as String?,
      markedBy: (data['markedBy'] as String?) ?? 'business',
      updatedAt: data['updatedAt'] as Timestamp?,
    );
  }

  factory BusinessAttendanceRecord.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return BusinessAttendanceRecord.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() => {
        'status': status,
        if (checkIn != null) 'checkIn': checkIn,
        if (checkOut != null) 'checkOut': checkOut,
        'markedBy': markedBy,
        'updatedAt': updatedAt ?? FieldValue.serverTimestamp(),
      };
}

class BusinessContractModel {
  final String id;
  final String partyType; // business|client
  final String partyId;
  final String businessId;
  final String staffId;
  final String workerId;
  final String jobId;
  final String bidId;
  final String roleTitle;
  final int monthlyAmount; // PKR integer
  final Timestamp? startDate;
  final Timestamp? renewalDate;
  final Map<String, String> shift; // {start: '09:00', end: '18:00'}
  final String status; // active|ended
  final Timestamp? endedAt;
  final String? endReason;
  final String? assignedByName;

  const BusinessContractModel({
    required this.id,
    this.partyType = 'business',
    required this.partyId,
    required this.businessId,
    required this.staffId,
    required this.workerId,
    required this.jobId,
    required this.bidId,
    required this.roleTitle,
    required this.monthlyAmount,
    this.startDate,
    this.renewalDate,
    this.shift = const {'start': '09:00', 'end': '18:00'},
    this.status = 'active',
    this.endedAt,
    this.endReason,
    this.assignedByName,
  });

  factory BusinessContractModel.fromMap(Map<String, dynamic> data, String id) {
    final rawShift = data['shift'] is Map
        ? Map<String, String>.from(
            (data['shift'] as Map).map(
              (k, v) => MapEntry(k.toString(), v.toString()),
            ),
          )
        : const {'start': '09:00', 'end': '18:00'};

    return BusinessContractModel(
      id: id,
      partyType: (data['partyType'] as String?) ?? 'business',
      partyId: (data['partyId'] as String?) ?? '',
      businessId: (data['businessId'] as String?) ?? '',
      staffId: (data['staffId'] as String?) ?? '',
      workerId: (data['workerId'] as String?) ?? '',
      jobId: (data['jobId'] as String?) ?? '',
      bidId: (data['bidId'] as String?) ?? '',
      roleTitle: (data['roleTitle'] as String?) ?? '',
      monthlyAmount: (data['monthlyAmount'] as num?)?.toInt() ?? 0,
      startDate: data['startDate'] as Timestamp?,
      renewalDate: data['renewalDate'] as Timestamp?,
      shift: rawShift,
      status: (data['status'] as String?) ?? 'active',
      endedAt: data['endedAt'] as Timestamp?,
      endReason: data['endReason'] as String?,
      assignedByName: data['assignedByName'] as String?,
    );
  }

  factory BusinessContractModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return BusinessContractModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() => {
        'partyType': partyType,
        'partyId': partyId,
        'businessId': businessId,
        'staffId': staffId,
        'workerId': workerId,
        'jobId': jobId,
        'bidId': bidId,
        'roleTitle': roleTitle,
        'monthlyAmount': monthlyAmount,
        'startDate': startDate ?? FieldValue.serverTimestamp(),
        if (renewalDate != null) 'renewalDate': renewalDate,
        'shift': shift,
        'status': status,
        if (endedAt != null) 'endedAt': endedAt,
        if (endReason != null) 'endReason': endReason,
        if (assignedByName != null) 'assignedByName': assignedByName,
      };
}

class BusinessInvoiceModel {
  final String id; // contractId_yyyyMM
  final String number; // INV-098
  final String title;
  final String contractId;
  final String workerId;
  final String workerName;
  final String roleTitle;
  final String categoryId;
  final String month; // yyyyMM
  final int amount; // PKR integer
  final String status; // due|verifying|paid|failed
  final Timestamp? dueDate;
  final Timestamp? issuedAt;
  final Timestamp? paidAt;
  final String? paymentId;

  const BusinessInvoiceModel({
    required this.id,
    required this.number,
    required this.title,
    required this.contractId,
    required this.workerId,
    required this.workerName,
    required this.roleTitle,
    required this.categoryId,
    required this.month,
    required this.amount,
    this.status = 'due',
    this.dueDate,
    this.issuedAt,
    this.paidAt,
    this.paymentId,
  });

  bool get isOverdue {
    if (status != 'due' || dueDate == null) return false;
    return dueDate!.toDate().isBefore(DateTime.now());
  }

  factory BusinessInvoiceModel.fromMap(Map<String, dynamic> data, String id) {
    return BusinessInvoiceModel(
      id: id,
      number: (data['number'] as String?) ?? '',
      title: (data['title'] as String?) ?? '',
      contractId: (data['contractId'] as String?) ?? '',
      workerId: (data['workerId'] as String?) ?? '',
      workerName: (data['workerName'] as String?) ?? '',
      roleTitle: (data['roleTitle'] as String?) ?? '',
      categoryId: (data['categoryId'] as String?) ?? '',
      month: (data['month'] as String?) ?? '',
      amount: (data['amount'] as num?)?.toInt() ?? 0,
      status: (data['status'] as String?) ?? 'due',
      dueDate: data['dueDate'] as Timestamp?,
      issuedAt: data['issuedAt'] as Timestamp?,
      paidAt: data['paidAt'] as Timestamp?,
      paymentId: data['paymentId'] as String?,
    );
  }

  factory BusinessInvoiceModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return BusinessInvoiceModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() => {
        'number': number,
        'title': title,
        'contractId': contractId,
        'workerId': workerId,
        'workerName': workerName,
        'roleTitle': roleTitle,
        'categoryId': categoryId,
        'month': month,
        'amount': amount,
        'status': status,
        if (dueDate != null) 'dueDate': dueDate,
        'issuedAt': issuedAt ?? FieldValue.serverTimestamp(),
        if (paidAt != null) 'paidAt': paidAt,
        if (paymentId != null) 'paymentId': paymentId,
      };
}

class BusinessStatsModel {
  final String monthId; // yyyyMM
  final int headcount;
  final int hires;
  final int terminations;
  final int attendanceMarked;
  final int attendancePresent;
  final int attendanceAbsent;
  final int spend; // PKR integer
  final Map<String, int> spendByCategory;

  const BusinessStatsModel({
    required this.monthId,
    this.headcount = 0,
    this.hires = 0,
    this.terminations = 0,
    this.attendanceMarked = 0,
    this.attendancePresent = 0,
    this.attendanceAbsent = 0,
    this.spend = 0,
    this.spendByCategory = const {},
  });

  factory BusinessStatsModel.fromMap(
      Map<String, dynamic>? data, String monthId) {
    if (data == null) return BusinessStatsModel(monthId: monthId);
    final rawSpend = data['spendByCategory'] is Map
        ? Map<String, int>.from(
            (data['spendByCategory'] as Map).map(
              (k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),
            ),
          )
        : const <String, int>{};

    return BusinessStatsModel(
      monthId: monthId,
      headcount: (data['headcount'] as num?)?.toInt() ?? 0,
      hires: (data['hires'] as num?)?.toInt() ?? 0,
      terminations: (data['terminations'] as num?)?.toInt() ?? 0,
      attendanceMarked: (data['attendanceMarked'] as num?)?.toInt() ?? 0,
      attendancePresent: (data['attendancePresent'] as num?)?.toInt() ?? 0,
      attendanceAbsent: (data['attendanceAbsent'] as num?)?.toInt() ?? 0,
      spend: (data['spend'] as num?)?.toInt() ?? 0,
      spendByCategory: rawSpend,
    );
  }

  factory BusinessStatsModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    return BusinessStatsModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() => {
        'headcount': headcount,
        'hires': hires,
        'terminations': terminations,
        'attendanceMarked': attendanceMarked,
        'attendancePresent': attendancePresent,
        'attendanceAbsent': attendanceAbsent,
        'spend': spend,
        'spendByCategory': spendByCategory,
      };
}

class BusinessPlatformSettings {
  final int invoiceDueDays;
  final int contractTermMonths;
  final int lateGraceMinutes;
  final int maxPositionsPerPost;

  const BusinessPlatformSettings({
    this.invoiceDueDays = 7,
    this.contractTermMonths = 12,
    this.lateGraceMinutes = 15,
    this.maxPositionsPerPost = 10,
  });

  factory BusinessPlatformSettings.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const BusinessPlatformSettings();
    return BusinessPlatformSettings(
      invoiceDueDays: (map['invoiceDueDays'] as num?)?.toInt() ?? 7,
      contractTermMonths: (map['contractTermMonths'] as num?)?.toInt() ?? 12,
      lateGraceMinutes: (map['lateGraceMinutes'] as num?)?.toInt() ?? 15,
      maxPositionsPerPost: (map['maxPositionsPerPost'] as num?)?.toInt() ?? 10,
    );
  }
}
