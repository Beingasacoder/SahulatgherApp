import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/category_cache_service.dart';
import 'package:sahulatgher/models/firebase/category_firebase_model.dart';
import 'package:sahulatgher/viewmodels/home/categories_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/household_category_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/service_category_model.dart';
import 'package:sahulatgher/theme/app_color.dart';

class AllCategoriesScreen extends ConsumerWidget {
  const AllCategoriesScreen({super.key});

  void _onCategoryTap(
    BuildContext context,
    ServiceCategoryItem item,
    List<CategoryFirebaseModel> liveCats,
  ) {
    if (isHouseholdCategory(item.englishName)) {
      Navigator.of(context, rootNavigator: true).pushNamed(
        AppRoutes.clientHousehold,
        arguments: item.englishName,
      );
      return;
    }
    final match = liveCats.where(
      (c) => c.nameEn.toLowerCase() == item.englishName.toLowerCase(),
    );
    if (match.isNotEmpty && match.first.subCount > 0) {
      Navigator.of(context).pushNamed(
        AppRoutes.clientSubcategories,
        arguments: match.first,
      );
      return;
    }
    Navigator.of(context).pushNamed(
      AppRoutes.clientElectrician,
      arguments: item.englishName,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(clientCategoriesProvider);
    final liveCats = ref.watch(mainCategoriesProvider).value ?? const [];
    final strings = ref.watch(appStringsProvider);
    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(
              Icons.arrow_back,
              color: AppColors.navy,
              size: 22,
            ),
          ),
          title: Text(
            strings.allCategoriesTitle,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          centerTitle: true,
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: Color(0xFFE2E8F0)),
          ),
        ),
        body: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int s = 0; s < sections.length; s++) ...[
                      _CategorySectionWidget(
                        section: sections[s],
                        isGroupedCard: s == 0,
                        onItemTap: (item) =>
                            _onCategoryTap(context, item, liveCats),
                      ),
                      if (s != sections.length - 1)
                        const SizedBox(height: 24),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategorySectionWidget extends ConsumerWidget {
  final ServiceCategorySection section;
  final bool isGroupedCard;
  final ValueChanged<ServiceCategoryItem> onItemTap;

  const _CategorySectionWidget({
    required this.section,
    required this.isGroupedCard,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    final sectionTitle = strings.isUrdu
        ? (section.title == 'Home Services'
            ? strings.homeServices
            : strings.skilledTrades)
        : section.title;

    final bannerText = section.subtitleBanner != null
        ? (strings.isUrdu ? strings.lowestRatesBanner : section.subtitleBanner!)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title
        Text(
          sectionTitle,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 8),

        // Optional subtitle banner
        if (bannerText != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFA7F3D0)),
            ),
            child: Text(
              bannerText,
              style: const TextStyle(
                color: Color(0xFF047857),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Items list
        if (isGroupedCard)
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x06000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: List.generate(section.items.length, (index) {
                final item = section.items[index];
                final isLast = index == section.items.length - 1;

                return Column(
                  children: [
                    _CategoryListTile(
                      item: item,
                      onTap: () => onItemTap(item),
                    ),
                    if (!isLast)
                      const Divider(
                        height: 1,
                        indent: 68,
                        color: Color(0xFFF1F5F9),
                      ),
                  ],
                );
              }),
            ),
          )
        else
          Column(
            children: section.items.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x06000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: _CategoryListTile(
                  item: item,
                  onTap: () => onItemTap(item),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}

class _CategoryListTile extends ConsumerWidget {
  final ServiceCategoryItem item;
  final VoidCallback onTap;

  const _CategoryListTile({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            // Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: item.iconBgColor,
              ),
              child: Icon(
                item.icon,
                color: item.iconColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title: Urdu name primary when Urdu is active, English primary otherwise
                  Row(
                    children: [
                      Text(
                        strings.isUrdu ? item.urduName : item.englishName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        strings.isUrdu ? item.englishName : item.urduName,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),

                  // Subtitle: Workers badge & optional Price
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${item.workerCount} ${strings.workersCount}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                      if (item.startingPrice != null) ...[
                        const SizedBox(width: 10),
                        Text(
                          strings.isUrdu
                              ? '${item.startingPrice} روپے سے'
                              : 'from Rs ${item.startingPrice}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF059669),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Trailing Chevron
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF94A3B8),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

