import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/theme/theme.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/views/client/home/category_grid.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedModeIndex = 0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hPad = Responsive.horizontalPadding(context);
    final currentLanguage = ref.watch(languageProvider);
    final strings = ref.watch(appStringsProvider);
    final userProfile = ref.watch(currentUserProfileProvider).value;
    final clientName = (userProfile?.name != null &&
            userProfile!.name!.trim().isNotEmpty)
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
                                        style: TextStyle(color: AppColors.orange),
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
                                  onChanged: (newLang) {
                                    if (newLang != null) {
                                      ref
                                          .read(languageProvider.notifier)
                                          .selectLanguage(newLang);
                                    }
                                  },
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            IconButton(
                              onPressed: () {
                                Navigator.of(context, rootNavigator: true).pushNamed(
                                  AppRoutes.clientNotifications,
                                );
                              },
                              icon: const Icon(
                                Icons.notifications_none,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Search
                        TextField(
                          readOnly: true,
                          onTap: () {
                            Navigator.of(context, rootNavigator: true).pushNamed(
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
                              selected: _selectedModeIndex == 0,
                              onTap: () {
                                setState(() => _selectedModeIndex = 0);
                                Navigator.of(context, rootNavigator: true).pushNamed(
                                  AppRoutes.clientHousehold,
                                );
                              },
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: _ModeCard(
                              title: strings.postJob,
                              subtitle: strings.postJobSubtitle,
                              selected: _selectedModeIndex == 1,
                              onTap: () {
                                setState(() => _selectedModeIndex = 1);
                                Navigator.of(context, rootNavigator: true).pushNamed(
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
                              Navigator.of(context, rootNavigator: true).pushNamed(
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
                                Navigator.of(context, rootNavigator: true).pushNamed(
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
                          Navigator.of(context, rootNavigator: true).pushNamed(
                            AppRoutes.clientElectrician,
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

  static const List<Map<String, dynamic>> categories = [
    {
      'title': 'Bijli Mistri',
      'urduTitle': 'بجلی مستری',
      'subtitle': 'Electrician',
      'urduSubtitle': 'الیکٹریشن',
      'icon': Icons.electric_bolt,
    },
    {
      'title': 'Plumber Mistri',
      'urduTitle': 'پلمبر مستری',
      'subtitle': 'Plumber',
      'urduSubtitle': 'پلمبر',
      'icon': Icons.water_drop_outlined,
    },
    {
      'title': 'Kaam Wali',
      'urduTitle': 'کام والی',
      'subtitle': 'Maid / Helper',
      'urduSubtitle': 'گھریلو ملازمہ / ہیلپر',
      'icon': Icons.person_outline,
    },
    {
      'title': 'Bawarchi',
      'urduTitle': 'باورچی',
      'subtitle': 'Professional Cook',
      'urduSubtitle': 'ماہر باورچی',
      'icon': Icons.coffee_outlined,
    },
    {
      'title': 'Barhai',
      'urduTitle': 'بڑھئی',
      'subtitle': 'Carpenter',
      'urduSubtitle': 'کارپینٹر',
      'icon': Icons.home_outlined,
    },
    {
      'title': 'Driver',
      'urduTitle': 'ڈرائیور',
      'subtitle': 'Personal Driver',
      'urduSubtitle': 'پرسنل ڈرائیور',
      'icon': Icons.local_shipping_outlined,
    },
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 9,
            mainAxisSpacing: 9,
            mainAxisExtent: 108,
          ),
          itemBuilder: (context, index) {
            final item = categories[index];
            final displayTitle =
                isUrdu ? (item['urduTitle'] ?? item['title']) : item['title'];
            final displaySubtitle = isUrdu
                ? (item['urduSubtitle'] ?? item['subtitle'])
                : item['subtitle'];

            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onCategoryTap?.call(item['subtitle'] ?? item['title']),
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
                      width: 37,
                      height: 37,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE2F3FF),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        item['icon'],
                        color: const Color(0xFF244A68),
                        size: 21,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      displayTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF263445),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      displaySubtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 17),
        InkWell(
          onTap: onSeeAllTap,
          child: Text(
            isUrdu
                ? 'تمام سروس کیٹیگریز دیکھیں (31 کیٹیگریز)'
                : 'See All Categories (31 Categories)',
            style: const TextStyle(
              color: Color(0xFFE87932),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
