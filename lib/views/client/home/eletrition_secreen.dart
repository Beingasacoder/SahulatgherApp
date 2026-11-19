import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/eletrition.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/electrition_card.dart';
import 'package:sahulatgher/views/widgets/electrition_filter.dart';

class ElectricianScreen extends ConsumerStatefulWidget {
  final String? category;

  const ElectricianScreen({super.key, this.category});

  @override
  ConsumerState<ElectricianScreen> createState() => _ElectricianScreenState();
}

class _ElectricianScreenState extends ConsumerState<ElectricianScreen> {
  bool _filterRating4Plus = false;
  bool _filterAvailableToday = false;

  String _resolveCategoryTitle(String? category, AppStrings strings) {
    if (category == null || category.isEmpty) {
      return strings.electricians;
    }
    final lower = category.toLowerCase();
    if (lower.contains('electrician')) return strings.electricians;
    if (lower.contains('plumb')) return strings.plumbers;
    if (lower.contains('carpent')) return strings.carpenters;
    if (lower.contains('paint')) return strings.painters;
    if (lower.contains('maid') || lower.contains('clean')) return strings.maids;
    if (lower.contains('ac')) return strings.acTechnicians;
    if (lower.contains('driver')) return strings.drivers;
    if (lower.contains('cook')) return strings.cooks;
    return category;
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final hPad = Responsive.horizontalPadding(context);
    final categoryName = widget.category ?? 'Electrician';
    final title = _resolveCategoryTitle(widget.category, strings);

    var workers = getWorkersForCategory(widget.category);

    if (_filterRating4Plus) {
      workers = workers.where((w) {
        final r = double.tryParse(w.rating) ?? 0.0;
        return r >= 4.7;
      }).toList();
    }

    if (_filterAvailableToday) {
      workers = workers.where((w) {
        return w.status.toLowerCase().contains('now') ||
            w.status.toLowerCase().contains('today');
      }).toList();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        title: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_horiz)),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.contentMaxWidth(context),
          ),
          child: Column(
            children: [
              const SizedBox(height: 16),

              // Filter Chips Row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: hPad),
                child: Row(
                  children: [
                    // Near Me -> Opens Map Search Screen
                    ElectricianFilterChip(
                      title: strings.nearMe,
                      icon: Icons.location_on_outlined,
                      isSelected: true,
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.clientMapSearch,
                          arguments: categoryName,
                        );
                      },
                    ),
                    const SizedBox(width: 8),

                    // Rating 4+
                    ElectricianFilterChip(
                      title: strings.rating4Plus,
                      icon: Icons.star_outline,
                      isSelected: _filterRating4Plus,
                      onTap: () {
                        setState(() {
                          _filterRating4Plus = !_filterRating4Plus;
                        });
                      },
                    ),
                    const SizedBox(width: 8),

                    // Available Today
                    ElectricianFilterChip(
                      title: strings.availableToday,
                      icon: Icons.access_time,
                      isSelected: _filterAvailableToday,
                      onTap: () {
                        setState(() {
                          _filterAvailableToday = !_filterAvailableToday;
                        });
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Subheading
              Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                child: Row(
                  children: [
                    Text(
                      strings.availableProfessionals,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${workers.length} ${strings.found}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Workers List
              Expanded(
                child: workers.isEmpty
                    ? Center(
                        child: Text(
                          strings.isUrdu
                              ? 'کوئی کاریگر دستیاب نہیں ہے'
                              : 'No professionals available',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textGrey,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 20),
                        itemCount: workers.length,
                        itemBuilder: (context, index) {
                          return ElectricianCard(
                            person: workers[index],
                            onTap: () {
                              Navigator.of(
                                context,
                                rootNavigator: true,
                              ).pushNamed(AppRoutes.clientWorkerDetail);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
