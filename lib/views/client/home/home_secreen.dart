import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/category_cache_service.dart';
import 'package:sahulatgher/core/services/saved_workers_service.dart';
import 'package:sahulatgher/core/utils/household_category_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/theme/theme.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/client/client_notifications_provider.dart';
import 'package:sahulatgher/views/client/home/category_grid.dart';
import 'package:sahulatgher/views/widgets/category_icon_view.dart';

class _HomeModeNotifier extends AutoDisposeNotifier<int> {
  @override
  int build() => 0;

  void setMode(int index) => state = index;
}

final _homeModeProvider =
    NotifierProvider.autoDispose<_HomeModeNotifier, int>(_HomeModeNotifier.new);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hPad = Responsive.horizontalPadding(context);
    final selectedModeIndex = ref.watch(_homeModeProvider);
    final currentLanguage = ref.watch(languageProvider);
    final strings = ref.watch(appStringsProvider);
    final userProfile = ref.watch(currentUserProfileProvider).value;
    final clientName =
        (userProfile?.name != null && userProfile!.name!.trim().isNotEmpty)
            ? userProfile.name!.trim()
            : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.splashBackground,
            child: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                RichText(
                                  text: const TextSpan(
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Sahulat',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                      TextSpan(
                                        text: 'Ghar',
                                        style:
                                            TextStyle(color: AppColors.orange),
                                      ),
                                    ],
                                  ),
                                ),
                                if (clientName != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    strings.isUrdu
                                        ? 'خوش آمدید، $clientName'
                                        : 'Hello, $clientName',
                                    style: const TextStyle(
                                      color: Color(0xFF94A3B8),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.splashTrack,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: AppColors.splashLoadingText.withValues(
                                    alpha: 0.4,
                                  ),
                                ),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<AppLanguage>(
                                  value: currentLanguage,
                                  dropdownColor: AppColors.splashBackground,
                                  icon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  isDense: true,
                                  items: const [
                                    DropdownMenuItem(
                                      value: AppLanguage.english,
                                      child: Text(
                                        'English',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: AppLanguage.urdu,
                                      child: Text(
                                        'اردو',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                  onChanged: (newLang) async {
                                    if (newLang != null) {
                                      ref
                                          .read(languageProvider.notifier)
                                          .selectLanguage(newLang);
                                      final user =
                                          ref.read(firebaseUserProvider).value;
                                      if (user != null) {
                                        final code = newLang == AppLanguage.urdu
                                            ? 'ur'
                                            : 'en';
                                        await ref
                                            .read(firestoreServiceProvider)
                                            .updateUserFields(
                                                user.uid, {'language': code});
                                      }
                                    }
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Consumer(
                              builder: (context, ref, _) {
                                final hasFavorites = (ref
                                            .watch(savedWorkersStreamProvider)
                                            .value ??
                                        const [])
                                    .isNotEmpty;
                                return IconButton(
                                  tooltip: strings.isUrdu
                                      ? 'پسندیدہ کاریگر'
                                      : 'Favorite Workers',
                                  onPressed: () {
                                    Navigator.of(context, rootNavigator: true)
                                        .pushNamed(
                                      AppRoutes.clientSavedWorkers,
                                    );
                                  },
                                  icon: Icon(
                                    hasFavorites
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: hasFavorites
                                        ? Colors.redAccent
                                        : Colors.white,
                                    size: 25,
                                  ),
                                );
                              },
                            ),
                            Consumer(
                              builder: (context, ref, _) {
                                final bellCount =
                                    ref.watch(homeBellBadgeCountProvider);
                                return IconButton(
                                  onPressed: () {
                                    Navigator.of(context, rootNavigator: true)
                                        .pushNamed(
                                      AppRoutes.clientNotifications,
                                    );
                                  },
                                  icon: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      const Icon(
                                        Icons.notifications_none,
                                        color: Colors.white,
                                        size: 26,
                                      ),
                                      if (bellCount > 0)
                                        Positioned(
                                          right: -4,
                                          top: -4,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 5, vertical: 1),
                                            decoration: BoxDecoration(
                                              color: AppColors.orange,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            constraints: const BoxConstraints(
                                                minWidth: 16, minHeight: 16),
                                            child: Text(
                                              bellCount > 9
                                                  ? '9+'
                                                  : '$bellCount',
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Search
                        TextField(
                          readOnly: true,
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.clientSearchFilter,
                            );
                          },
                          decoration: InputDecoration(
                            hintText: strings.searchServicesHint,
                            hintStyle: const TextStyle(
                              color: AppColors.textGrey,
                              fontSize: 15,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: AppColors.navy,
                              size: 22,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 10,
                            ),
                            isDense: true,
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Home Content
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hiring Options
                      Row(
                        children: [
                          Expanded(
                            child: _ModeCard(
                              title: strings.directHire,
                              subtitle: strings.directHireSubtitle,
                              selected: selectedModeIndex == 0,
                              onTap: () {
                                ref.read(_homeModeProvider.notifier).setMode(0);
                                Navigator.of(context).pushNamed(
                                  AppRoutes.clientCategoryGrid,
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ModeCard(
                              title: strings.postJob,
                              subtitle: strings.postJobSubtitle,
                              selected: selectedModeIndex == 1,
                              onTap: () {
                                ref.read(_homeModeProvider.notifier).setMode(1);
                                Navigator.of(context, rootNavigator: true)
                                    .pushNamed(
                                  AppRoutes.clientJobPost,
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Categories
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(strings.categories, style: textTheme.titleLarge),
                          InkWell(
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                AppRoutes.clientCategoryGrid,
                              );
                            },
                            child: Text(
                              strings.seeAll,
                              style: const TextStyle(
                                color: Color(0xFFE87932),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      const CategoryGrid(),

                      const SizedBox(height: 16),

                      // Job Post Banner
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.orangeLight,
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusCard,
                          ),
                          border: Border.all(
                            color: AppColors.orange.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    strings.postJob,
                                    style: textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    strings.postJobSubtitle,
                                    style: textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.of(context, rootNavigator: true)
                                    .pushNamed(
                                  AppRoutes.clientJobPost,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.orange,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(0, 44),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                ),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(strings.postJob),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          strings.serviceCategories,
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                      ServiceCategoryGrid(
                        onCategoryTap: (category) {
                          final route = isHouseholdCategory(category)
                              ? AppRoutes.clientHousehold
                              : AppRoutes.clientElectrician;
                          Navigator.of(context, rootNavigator: true).pushNamed(
                            route,
                            arguments: category,
                          );
                        },
                        onSeeAllTap: () {
                          Navigator.of(context, rootNavigator: true).pushNamed(
                            AppRoutes.clientCategoryGrid,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _ModeCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? AppColors.greenLight : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? AppColors.green : AppColors.border,
          width: selected ? 1.6 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleLarge?.copyWith(fontSize: 18)),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ServiceCategoryGrid extends ConsumerWidget {
  final Function(String)? onCategoryTap;
  final VoidCallback? onSeeAllTap;

  const ServiceCategoryGrid({super.key, this.onCategoryTap, this.onSeeAllTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final catsAsync = ref.watch(mainCategoriesProvider);
    final allCats = catsAsync.value ?? const [];

    if (catsAsync.isLoading && allCats.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (allCats.isEmpty) {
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

    final skilledCats = allCats
        .where((c) => c.type.toLowerCase() != 'unskilled')
        .take(4)
        .toList();
    final unskilledCats = allCats
        .where((c) => c.type.toLowerCase() == 'unskilled')
        .take(4)
        .toList();

    Widget buildSectionGrid(List<dynamic> list) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        itemCount: list.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 9,
          mainAxisSpacing: 9,
          mainAxisExtent: 108,
        ),
        itemBuilder: (context, index) {
          final item = list[index];
          final en =
              item.nameEn.trim().isNotEmpty ? item.nameEn.trim() : item.id;
          final ur =
              item.nameLocal.trim().isNotEmpty ? item.nameLocal.trim() : en;
          final displayTitle = isUrdu ? ur : en;
          final displaySubtitle = isUrdu ? en : ur;
          final isUnskilled = item.type.toLowerCase() == 'unskilled';

          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              if (item.subCount > 0) {
                Navigator.of(context, rootNavigator: true).pushNamed(
                  AppRoutes.clientSubcategories,
                  arguments: item,
                );
                return;
              }
              onCategoryTap?.call(en);
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE1E5E9)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isUnskilled
                          ? const Color(0xFFFDE8EE)
                          : const Color(0xFFE2F3FF),
                      shape: BoxShape.circle,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: CategoryIconView(
                      iconValue: item.icon,
                      categoryName: en,
                      isUnskilled: isUnskilled,
                      color: isUnskilled
                          ? const Color(0xFFE11D48)
                          : const Color(0xFF244A68),
                      size: 22,
                      fillContainer: true,
                      isCircle: true,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF263445),
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      displaySubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (skilledCats.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Text(
              isUrdu ? 'ہنرمند خدمات (Skilled)' : 'Skilled Services',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
          ),
          buildSectionGrid(skilledCats),
        ],
        if (skilledCats.isNotEmpty && unskilledCats.isNotEmpty)
          const SizedBox(height: 14),
        if (unskilledCats.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Text(
              isUrdu
                  ? 'گھریلو و غیر ہنرمند خدمات (Unskilled)'
                  : 'Unskilled / Home Services',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
          ),
          buildSectionGrid(unskilledCats),
        ],
        const SizedBox(height: 17),
        Center(
          child: InkWell(
            onTap: onSeeAllTap,
            child: Text(
              isUrdu
                  ? 'تمام سروس کیٹیگریز دیکھیں (${allCats.length} کیٹیگریز)'
                  : 'See All Categories (${allCats.length} Categories)',
              style: const TextStyle(
                color: Color(0xFFE87932),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
