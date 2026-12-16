import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/theme/app_color.dart';

class SearchFilters {
  final String? serviceType;
  final String? priceRange;
  final bool urgentOnly;

  const SearchFilters({
    this.serviceType,
    this.priceRange,
    this.urgentOnly = false,
  });

  static const none = SearchFilters();
}

Future<SearchFilters?> showFilterSheet(
  BuildContext context,
  SearchFilters currentFilters,
) {
  return showModalBottomSheet<SearchFilters>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (context) {
      return _FilterSheetContent(currentFilters: currentFilters);
    },
  );
}

class _FilterSheetNotifier
    extends AutoDisposeFamilyNotifier<SearchFilters, SearchFilters> {
  @override
  SearchFilters build(SearchFilters arg) => arg;

  void setServiceType(String? value) => state = SearchFilters(
        serviceType: value,
        priceRange: state.priceRange,
        urgentOnly: state.urgentOnly,
      );

  void setPriceRange(String? value) => state = SearchFilters(
        serviceType: state.serviceType,
        priceRange: value,
        urgentOnly: state.urgentOnly,
      );

  void setUrgentOnly(bool value) => state = SearchFilters(
        serviceType: state.serviceType,
        priceRange: state.priceRange,
        urgentOnly: value,
      );
}

final _filterSheetProvider = NotifierProvider.autoDispose
    .family<_FilterSheetNotifier, SearchFilters, SearchFilters>(
  _FilterSheetNotifier.new,
);

class _FilterSheetContent extends ConsumerWidget {
  final SearchFilters currentFilters;

  const _FilterSheetContent({required this.currentFilters});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filterState = ref.watch(_filterSheetProvider(currentFilters));
    final notifier = ref.read(_filterSheetProvider(currentFilters).notifier);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Filter Services',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),

            const SizedBox(height: 16),

            const Text(
              'Service Type',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 10),

            Wrap(
              spacing: 8,
              children: ['Skilled', 'Unskilled'].map((item) {
                return ChoiceChip(
                  label: Text(item),
                  selected: filterState.serviceType == item,
                  onSelected: (selected) {
                    notifier.setServiceType(selected ? item : null);
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            const Text(
              'Price Range',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 10),

            Wrap(
              spacing: 8,
              children: ['Under Rs. 1000', 'Rs. 1000 - 3000', 'Above Rs. 3000']
                  .map((item) {
                    return ChoiceChip(
                      label: Text(item),
                      selected: filterState.priceRange == item,
                      onSelected: (selected) {
                        notifier.setPriceRange(selected ? item : null);
                      },
                    );
                  })
                  .toList(),
            ),

            const SizedBox(height: 12),

            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Urgent Services Only'),
              value: filterState.urgentOnly,
              activeColor: AppColors.green,
              onChanged: (value) {
                notifier.setUrgentOnly(value ?? false);
              },
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, filterState),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Apply Filters'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
