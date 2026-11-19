import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/category.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/theme/font_color.dart';
import 'package:sahulatgher/views/client/home/show_filter.dart';

class CategoryGrid extends StatelessWidget {
  final SearchFilters filters;

  const CategoryGrid({super.key, this.filters = SearchFilters.none});

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    final columns = isTablet ? 5 : 4;
    final tileSize = Responsive.wp(context, isTablet ? 11 : 15);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: kCategories.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisExtent: tileSize + (isTablet ? 65 : 68),
        crossAxisSpacing: Responsive.wp(context, 2),
        mainAxisSpacing: Responsive.hp(context, 0.5),
      ),
      itemBuilder: (context, index) {
        final category = kCategories[index];

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            Navigator.of(context).pushNamed(
              AppRoutes.clientElectrician,
              arguments: category.name,
            );
          },
          child: _CategoryItem(category: category, size: tileSize),
        );
      },
    );
  }
}


class FilterChipsRow extends ConsumerWidget {
  final SearchFilters filters;
  final VoidCallback onTap;
  final bool grid;

  const FilterChipsRow({
    super.key,
    required this.filters,
    required this.onTap,
    this.grid = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.tune,
              size: 18,
              color: AppColors.navy,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                strings.filter,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down,
              color: AppColors.navy,
            ),
          ],
        ),
      ),
    );
  }
}


class _CategoryItem extends ConsumerWidget {
  final ServiceCategory category;
  final double size;

  const _CategoryItem({required this.category, required this.size});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final primaryText = isUrdu ? category.urdu : category.name;
    final secondaryText = isUrdu ? category.name : category.urdu;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: SvgPicture.asset(
            category.iconPath,
            width: size * 0.85,
            height: size * 0.85,
            fit: BoxFit.contain,
            colorFilter: category.tint,
            placeholderBuilder: (_) => Container(
              decoration: BoxDecoration(
                color: category.fg.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.handyman_outlined,
                color: category.fg,
                size: 22,
              ),
            ),
          ),
        ),

        const SizedBox(height: 7),

        SizedBox(
          width: double.infinity,
          child: Text(
            primaryText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: Responsive.fontSize(context, isUrdu ? 13 : 12),
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
              fontFamily: isUrdu ? AppFonts.urdu : null,
            ),
          ),
        ),

        const SizedBox(height: 4),

        SizedBox(
          width: double.infinity,
          child: Text(
            secondaryText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: Responsive.fontSize(context, isUrdu ? 11 : 11),
              height: 1.4,
              color: AppColors.textGrey,
              fontFamily: isUrdu ? null : AppFonts.urdu,
            ),
          ),
        ),
      ],
    );
  }
}
