import 'package:flutter/material.dart';

class CategoryIconView extends StatelessWidget {
  final String iconValue;
  final String categoryName;
  final bool isUnskilled;
  final double size;
  final Color color;
  final bool fillContainer;
  final bool isCircle;
  final BorderRadius? borderRadius;

  const CategoryIconView({
    super.key,
    required this.iconValue,
    required this.categoryName,
    this.isUnskilled = false,
    this.size = 24,
    required this.color,
    this.fillContainer = false,
    this.isCircle = false,
    this.borderRadius,
  });

  static IconData resolveIconData({
    required String iconValue,
    required String categoryName,
    bool isUnskilled = false,
  }) {
    final l = '${iconValue.trim()} ${categoryName.trim()}'.toLowerCase();
    if (l.contains('electr') ||
        l.contains('bijli') ||
        l.contains('bolt') ||
        l.contains('flash') ||
        l.contains('zap') ||
        l.contains('plug')) {
      return Icons.bolt_rounded;
    }
    if (l.contains('plumb') ||
        l.contains('water') ||
        l.contains('droplet') ||
        l.contains('pipe')) {
      return Icons.water_drop_outlined;
    }
    if (l.contains('carpent') ||
        l.contains('barhai') ||
        l.contains('wood') ||
        l.contains('hammer')) {
      return Icons.hardware_outlined;
    }
    if (l.contains('paint') || l.contains('brush') || l.contains('rang')) {
      return Icons.format_paint_outlined;
    }
    if (l.contains('ac') ||
        l.contains('cool') ||
        l.contains('snow') ||
        l.contains('air')) {
      return Icons.ac_unit_rounded;
    }
    if (l.contains('weld') || l.contains('flame') || l.contains('fire')) {
      return Icons.local_fire_department_outlined;
    }
    if (l.contains('grill') || l.contains('grid')) {
      return Icons.grid_view_rounded;
    }
    if (l.contains('maid') ||
        l.contains('kaam wali') ||
        l.contains('clean') ||
        l.contains('broom') ||
        l.contains('sparkle')) {
      return Icons.cleaning_services_outlined;
    }
    if (l.contains('cook') ||
        l.contains('chef') ||
        l.contains('bawarchi') ||
        l.contains('kitchen') ||
        l.contains('utensil')) {
      return Icons.soup_kitchen_outlined;
    }
    if (l.contains('driv') || l.contains('car') || l.contains('truck')) {
      return Icons.directions_car_outlined;
    }
    if (l.contains('guard') || l.contains('secur') || l.contains('shield')) {
      return Icons.security_rounded;
    }
    if (l.contains('garden') ||
        l.contains('mali') ||
        l.contains('plant') ||
        l.contains('leaf') ||
        l.contains('yard')) {
      return Icons.local_florist_outlined;
    }
    if (l.contains('help') || l.contains('labor') || l.contains('users')) {
      return Icons.groups_outlined;
    }
    if (l.contains('mason') ||
        l.contains('mistri') ||
        l.contains('construct')) {
      return Icons.construction_outlined;
    }
    if (l.contains('wrench') || l.contains('tool')) {
      return Icons.build_outlined;
    }
    return isUnskilled
        ? Icons.home_repair_service_outlined
        : Icons.handyman_outlined;
  }

  static bool _isHttpUrl(String value) {
    final lower = value.toLowerCase();
    return lower.startsWith('http://') || lower.startsWith('https://');
  }

  static bool _isAsciiSlug(String value) {
    return RegExp(r'^[a-zA-Z0-9_\-\s]+$').hasMatch(value);
  }

  @override
  Widget build(BuildContext context) {
    final raw = iconValue.trim();

    if (raw.isNotEmpty && _isHttpUrl(raw)) {
      final img = Image.network(
        raw,
        width: fillContainer ? double.infinity : size,
        height: fillContainer ? double.infinity : size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Center(
          child: Icon(
            resolveIconData(
              iconValue: raw,
              categoryName: categoryName,
              isUnskilled: isUnskilled,
            ),
            color: color,
            size: size,
          ),
        ),
      );
      if (isCircle) {
        return ClipOval(child: img);
      }
      return ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(12),
        child: img,
      );
    }

    if (raw.isNotEmpty && !_isAsciiSlug(raw)) {
      return Center(
        child: Text(
          raw,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: size * 0.92, height: 1.05),
        ),
      );
    }

    return Center(
      child: Icon(
        resolveIconData(
          iconValue: raw,
          categoryName: categoryName,
          isUnskilled: isUnskilled,
        ),
        color: color,
        size: size,
      ),
    );
  }
}
