import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/category_cache_service.dart';
import 'package:sahulatgher/core/utils/household_category_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/firebase/category_firebase_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/theme/font_color.dart';
import 'package:sahulatgher/views/client/home/show_filter.dart';
import 'package:sahulatgher/views/widgets/category_icon_view.dart';

class CategoryGrid extends ConsumerWidget {
  final SearchFilters filters;

  const CategoryGrid({super.key, this.filters = SearchFilters.none});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catsAsync = ref.watch(mainCategoriesProvider);
    final isUrdu = ref.watch(appStringsProvider).isUrdu;
    final isTablet = Responsive.isTablet(context);

    final columns = isTablet ? 5 : 4;
    final tileSize = Responsive.wp(context, isTablet ? 11 : 15);

    return catsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            isUrdu ? 'کیٹیگریز لوڈ نہیں ہو سکیں' : 'Failed to load categories',
            style: const TextStyle(color: AppColors.textGrey, fontSize: 13),
          ),
        ),
      ),
      data: (categories) {
        if (categories.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Text(
                isUrdu
                    ? 'ابھی کوئی کیٹیگری موجود نہیں ہے'
                    : 'No categories available yet',
                style: const TextStyle(color: AppColors.textGrey, fontSize: 13),
              ),
            ),
          );
        }

        final skilledCats = categories
            .where((c) => c.type.toLowerCase() != 'unskilled')
            .toList();
        final unskilledCats = categories
            .where((c) => c.type.toLowerCase() == 'unskilled')
            .toList();

        Widget buildGrid(List<CategoryFirebaseModel> list) {
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisExtent: tileSize + (isTablet ? 65 : 68),
              crossAxisSpacing: Responsive.wp(context, 2),
              mainAxisSpacing: Responsive.hp(context, 0.5),
            ),
            itemBuilder: (context, index) {
              final category = list[index];

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (category.subCount > 0) {
                    Navigator.of(context).pushNamed(
                      AppRoutes.clientSubcategories,
                      arguments: category,
                    );
                    return;
                  }
                  if (isHouseholdCategory(category.nameEn)) {
                    Navigator.of(context, rootNavigator: true).pushNamed(
                      AppRoutes.clientHousehold,
                      arguments: category.nameEn,
                    );
                    return;
                  }
                  Navigator.of(context).pushNamed(
                    AppRoutes.clientElectrician,
                    arguments: category.nameEn,
                  );
                },
                child: _CategoryItem(category: category, size: tileSize),
              );
            },
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (skilledCats.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  isUrdu ? 'ہنرمند خدمات (Skilled)' : 'Skilled Services',
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context, 14),
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
              ),
              buildGrid(skilledCats),
            ],
            if (skilledCats.isNotEmpty && unskilledCats.isNotEmpty)
              const SizedBox(height: 16),
            if (unskilledCats.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  isUrdu
                      ? 'گھریلو و غیر ہنرمند خدمات (Unskilled)'
                      : 'Unskilled / Home Services',
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context, 14),
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
              ),
              buildGrid(unskilledCats),
            ],
          ],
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
  final CategoryFirebaseModel category;
  final double size;

  const _CategoryItem({required this.category, required this.size});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final en = category.nameEn.trim().isNotEmpty
        ? category.nameEn.trim()
        : category.id;
    final ur =
        category.nameLocal.trim().isNotEmpty ? category.nameLocal.trim() : en;

    final primaryText = isUrdu ? ur : en;
    final secondaryText = isUrdu ? en : ur;
    final isUnskilled = category.type.toLowerCase() == 'unskilled';
    final bgColor =
        isUnskilled ? const Color(0xFFFDE8EE) : const Color(0xFFE0F2FE);
    final fgColor =
        isUnskilled ? const Color(0xFFE11D48) : const Color(0xFF0284C7);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(14),
          ),
          clipBehavior: Clip.antiAlias,
          child: CategoryIconView(
            iconValue: category.icon,
            categoryName: en,
            isUnskilled: isUnskilled,
            color: fgColor,
            size: size * 0.5,
            fillContainer: true,
            borderRadius: BorderRadius.circular(14),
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
              fontSize: Responsive.fontSize(context, 11),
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
