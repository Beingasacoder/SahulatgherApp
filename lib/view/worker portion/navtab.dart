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
          height: 64,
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

  const NavTabItem({
    super.key,
    required this.svgPath,
    required this.fallbackIcon,
    this.label,
    required this.selected,
    required this.onTap,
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
            SvgPicture.asset(
              svgPath,
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(itemColor, BlendMode.srcIn),
              placeholderBuilder: (context) =>
                  Icon(fallbackIcon, size: 24, color: itemColor),
              errorBuilder: (context, error, stackTrace) {
                return Icon(fallbackIcon, size: 24, color: itemColor);
              },
            ),
            if (label != null) ...[
              const SizedBox(height: 3),
              Text(
                label!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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
