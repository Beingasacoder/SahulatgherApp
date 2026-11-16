enum AttendanceStatus { present, late, absent }

class AttendanceModel {
  final String id;
  final String name;
  final String role;
  final String checkIn;
  final AttendanceStatus status;

  const AttendanceModel({
    required this.id,
    required this.name,
    required this.role,
    required this.checkIn,
    required this.status,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class ContractModel {
  final String id;
  final String name;
  final String role;
  final String monthlyPay;
  final String startDate;
  final String renewalDate;

  const ContractModel({
    required this.id,
    required this.name,
    required this.role,
    required this.monthlyPay,
    required this.startDate,
    required this.renewalDate,
  });
}
