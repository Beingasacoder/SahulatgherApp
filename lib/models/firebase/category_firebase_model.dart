import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryFirebaseModel {
  final String id;
  final String nameEn;
  final String nameLocal;
  final String type; // skilled | unskilled
  final String? parentId;
  final String icon;
  final int sortOrder;
  final bool active;
  final int subCount;
  final int? workerCount;
  final int? minRate;

  const CategoryFirebaseModel({
    required this.id,
    required this.nameEn,
    required this.nameLocal,
    this.type = 'skilled',
    this.parentId,
    this.icon = '',
    this.sortOrder = 0,
    this.active = true,
    this.subCount = 0,
    this.workerCount,
    this.minRate,
  });

  String localizedName(bool isUrdu) =>
      isUrdu && nameLocal.trim().isNotEmpty ? nameLocal : nameEn;

  factory CategoryFirebaseModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return CategoryFirebaseModel.fromJson(doc.id, data);
  }

  factory CategoryFirebaseModel.fromJson(String id, Map<String, dynamic> data) {
    final stats = data['stats'] is Map
        ? Map<String, dynamic>.from(data['stats'] as Map)
        : null;
    final rawNameEn =
        (data['nameEn'] as String?)?.trim().isNotEmpty == true
            ? (data['nameEn'] as String).trim()
            : ((data['name'] as String?) ??
                (data['englishName'] as String?) ??
                '');
    final rawType = (data['type'] as String?)?.trim();
    final resolvedType = (rawType != null && rawType.isNotEmpty)
        ? rawType
        : (data['isSkilled'] == false ? 'unskilled' : 'skilled');

    return CategoryFirebaseModel(
      id: id,
      nameEn: rawNameEn,
      nameLocal: (data['nameLocal'] as String?) ?? '',
      type: resolvedType,
      parentId: (data['parentId'] as String?)?.trim().isEmpty == true
          ? null
          : data['parentId'] as String?,
      icon: ((data['icon'] ?? data['iconUrl'] ?? data['imageUrl'] ?? '')
              as Object)
          .toString()
          .trim(),
      sortOrder: (data['sortOrder'] as num?)?.toInt() ?? 0,
      active: data['active'] != false,
      subCount: (data['subCount'] as num?)?.toInt() ?? 0,
      workerCount: (stats?['workerCount'] as num?)?.toInt(),
      minRate: (stats?['minRate'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameEn': nameEn,
        'nameLocal': nameLocal,
        'type': type,
        if (parentId != null) 'parentId': parentId,
        'icon': icon,
        'sortOrder': sortOrder,
        'active': active,
        'subCount': subCount,
        if (workerCount != null || minRate != null)
          'stats': {
            if (workerCount != null) 'workerCount': workerCount,
            if (minRate != null) 'minRate': minRate,
          },
      };
}
