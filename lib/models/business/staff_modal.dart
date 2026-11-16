enum StaffStatus { active, leave, terminated }

enum StaffFilter { all, active, leave, terminated }

class StaffModel {
  final String id;
  final String name;
  final String role;
  final String? urduName;
  final String? urduRole;
  final StaffStatus status;

  const StaffModel({
    required this.id,
    required this.name,
    required this.role,
    this.urduName,
    this.urduRole,
    required this.status,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}