import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sahulatgher/Providers/Home_provider/provider.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/client/Home_nav/category_grid.dart';
import 'package:sahulatgher/view/client/Home_nav/show_filter.dart';

class SearchFilterScreen extends ConsumerStatefulWidget {
  const SearchFilterScreen({super.key});

  @override
  ConsumerState<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends ConsumerState<SearchFilterScreen> {
  final TextEditingController _controller = TextEditingController();

  static const List<String> _recent = [
    'Fan fitting service',
    'Kitchen cleaning maid',
    'Urgent water motor repair',
  ];

  Future<void> _openFilter() async {
    final currentFilters = ref.read(searchFilterProvider);

    final result = await showFilterSheet(context, currentFilters);

    if (!mounted || result == null) return;

    ref.read(searchFilterProvider.notifier).updateFilters(result);
  }

  void _useRecent(String text) {
    _controller.text = text;
    _controller.selection = TextSelection.collapsed(offset: text.length);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filters = ref.watch(searchFilterProvider);

    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Search & Filter',
          style: textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.normal,
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.contentMaxWidth(context),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        autofocus: true,
                        decoration: const InputDecoration(
                          hintText: 'Search for a service...',
                          prefixIcon: Icon(
                            Icons.search,
                            color: AppColors.navy,
                            size: 22,
                          ),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Material(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _openFilter,
                        child: const SizedBox(
                          width: 52,
                          height: 52,
                          child: Icon(Icons.tune, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                FilterChipsRow(
                  filters: filters,
                  onTap: _openFilter,
                  grid: true,
                ),

                const SizedBox(height: 24),

                Text('Services Categories', style: textTheme.titleLarge),

                const SizedBox(height: 16),

                CategoryGrid(filters: filters),

                const SizedBox(height: 16),

                Text('Recent Searches', style: textTheme.titleLarge),

                const SizedBox(height: 8),

                for (final search in _recent)
                  InkWell(
                    onTap: () => _useRecent(search),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.history,
                            color: AppColors.textGrey,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              search,
                              style: textTheme.bodyLarge?.copyWith(
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.north_west,
                            color: AppColors.textGrey,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
