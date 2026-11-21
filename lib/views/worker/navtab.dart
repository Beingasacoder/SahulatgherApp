import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class NavBarContainer extends StatelessWidget {
  final List<Widget> children;

  const NavBarContainer({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEAEAEA), width: 1)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 70,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: children,
          ),
        ),
      ),
    );
  }
}

class NavTabItem extends StatelessWidget {
  final String svgPath;
  final IconData fallbackIcon;
  final String? label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  const NavTabItem({
    super.key,
    required this.svgPath,
    required this.fallbackIcon,
    this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    const Color activeColor = Color(0xFF1E7A45);
    final Color inactiveColor = const Color(0xFF94A3B8);

    final Color itemColor = selected ? activeColor : inactiveColor;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                SvgPicture.asset(
                  svgPath,
                  width: 25,
                  height: 25,
                  colorFilter: ColorFilter.mode(itemColor, BlendMode.srcIn),
                  placeholderBuilder: (context) =>
                      Icon(fallbackIcon, size: 25, color: itemColor),
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(fallbackIcon, size: 25, color: itemColor);
                  },
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -5,
                    right: -7,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDC2626),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Center(
                        child: Text(
                          badgeCount > 99 ? '99+' : '$badgeCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (label != null) ...[
              const SizedBox(height: 4),
              Text(
                label!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.0,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: itemColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
