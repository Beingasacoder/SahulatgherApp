import 'package:flutter/material.dart';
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

class _FilterSheetContent extends StatefulWidget {
  final SearchFilters currentFilters;

  const _FilterSheetContent({required this.currentFilters});

  @override
  State<_FilterSheetContent> createState() => _FilterSheetContentState();
}

class _FilterSheetContentState extends State<_FilterSheetContent> {
  String? _serviceType;
  String? _priceRange;
  bool _urgentOnly = false;

  @override
  void initState() {
    super.initState();

    _serviceType = widget.currentFilters.serviceType;
    _priceRange = widget.currentFilters.priceRange;
    _urgentOnly = widget.currentFilters.urgentOnly;
  }

  void _applyFilters() {
    Navigator.pop(
      context,
      SearchFilters(
        serviceType: _serviceType,
        priceRange: _priceRange,
        urgentOnly: _urgentOnly,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  selected: _serviceType == item,
                  onSelected: (selected) {
                    setState(() {
                      _serviceType = selected ? item : null;
                    });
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
                      selected: _priceRange == item,
                      onSelected: (selected) {
                        setState(() {
                          _priceRange = selected ? item : null;
                        });
                      },
                    );
                  })
                  .toList(),
            ),

            const SizedBox(height: 12),

            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Urgent Services Only'),
              value: _urgentOnly,
              activeColor: AppColors.green,
              onChanged: (value) {
                setState(() {
                  _urgentOnly = value ?? false;
                });
              },
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _applyFilters,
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
