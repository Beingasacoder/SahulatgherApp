import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/category_cache_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/eletrition.dart';
import 'package:sahulatgher/models/firebase/category_firebase_model.dart';
import 'package:sahulatgher/models/firebase/worker_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/home/provider.dart';
import 'package:sahulatgher/views/client/home/category_grid.dart';
import 'package:sahulatgher/views/client/home/show_filter.dart';

class _SearchUiState {
  final List<String> recent;
  final List<CategoryFirebaseModel> matchedCategories;
  final List<WorkerModel> matchedWorkers;
  final bool isSearching;
  final String query;

  const _SearchUiState({
    this.recent = const [],
    this.matchedCategories = const [],
    this.matchedWorkers = const [],
    this.isSearching = false,
    this.query = '',
  });

  _SearchUiState copyWith({
    List<String>? recent,
    List<CategoryFirebaseModel>? matchedCategories,
    List<WorkerModel>? matchedWorkers,
    bool? isSearching,
    String? query,
  }) {
    return _SearchUiState(
      recent: recent ?? this.recent,
      matchedCategories: matchedCategories ?? this.matchedCategories,
      matchedWorkers: matchedWorkers ?? this.matchedWorkers,
      isSearching: isSearching ?? this.isSearching,
      query: query ?? this.query,
    );
  }
}

class _SearchUiNotifier extends AutoDisposeNotifier<_SearchUiState> {
  @override
  _SearchUiState build() => const _SearchUiState();

  void setRecent(List<String> list) => state = state.copyWith(recent: list);
  void setQuery(String q) => state = state.copyWith(query: q);
  void clearMatches() => state = state.copyWith(
        matchedCategories: const [],
        matchedWorkers: const [],
        isSearching: false,
      );
  void setSearching(bool v) => state = state.copyWith(isSearching: v);
  void setResults(List<CategoryFirebaseModel> cats, List<WorkerModel> workers) =>
      state = state.copyWith(
        matchedCategories: cats,
        matchedWorkers: workers,
        isSearching: false,
      );
}

final _searchUiProvider =
    NotifierProvider.autoDispose<_SearchUiNotifier, _SearchUiState>(
  _SearchUiNotifier.new,
);

class SearchFilterScreen extends ConsumerStatefulWidget {
  const SearchFilterScreen({super.key});

  @override
  ConsumerState<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends ConsumerState<SearchFilterScreen> {
  static const _recentKey = 'client_recent_searches';
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
  }

  Future<void> _loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_recentKey) ?? const [];
    if (mounted) {
      ref.read(_searchUiProvider.notifier).setRecent(saved);
    }
  }

  Future<void> _saveRecentSearch(String term) async {
    final clean = term.trim();
    if (clean.length < 2) return;
    final prefs = await SharedPreferences.getInstance();
    final currentRecent = ref.read(_searchUiProvider).recent;
    final updated = [
      clean,
      ...currentRecent.where((e) => e.toLowerCase() != clean.toLowerCase())
    ].take(8).toList();
    await prefs.setStringList(_recentKey, updated);
    if (mounted) {
      ref.read(_searchUiProvider.notifier).setRecent(updated);
    }
  }

  Future<void> _clearRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentKey);
    if (mounted) {
      ref.read(_searchUiProvider.notifier).setRecent(const []);
    }
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    ref.read(_searchUiProvider.notifier).setQuery(trimmed);
    if (trimmed.length < 2) {
      ref.read(_searchUiProvider.notifier).clearMatches();
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 400), () {
      _runSearch(trimmed);
    });
  }

  Future<void> _runSearch(String query) async {
    ref.read(_searchUiProvider.notifier).setSearching(true);
    final lower = query.toLowerCase();

    final catSource = ref.read(mainCategoriesProvider).value ?? const [];

    final catMatches = catSource.where((c) {
      return c.nameEn.toLowerCase().contains(lower) ||
          c.nameLocal.toLowerCase().contains(lower) ||
          lower.contains(c.nameEn.toLowerCase());
    }).toList();

    final workerMatches =
        await WorkerService().searchWorkersByNamePrefix(query, limit: 10);

    if (!mounted) return;
    ref.read(_searchUiProvider.notifier).setResults(catMatches, workerMatches);
  }

  Future<void> _openFilter() async {
    final currentFilters = ref.read(searchFilterProvider);
    final result = await showFilterSheet(context, currentFilters);
    if (!mounted || result == null) return;
    ref.read(searchFilterProvider.notifier).updateFilters(result);
  }

  void _useRecent(String text) {
    _controller.text = text;
    _controller.selection = TextSelection.collapsed(offset: text.length);
    _onQueryChanged(text);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filters = ref.watch(searchFilterProvider);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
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
          isUrdu ? 'تلاش اور فلٹر' : 'Search & Filter',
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
                        onChanged: _onQueryChanged,
                        onSubmitted: _saveRecentSearch,
                        decoration: InputDecoration(
                          hintText: strings.searchServicesHint,
                          prefixIcon: const Icon(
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

                const SizedBox(height: 20),

                if (ref.watch(_searchUiProvider).query.length >= 2) ...[
                  if (ref.watch(_searchUiProvider).isSearching)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (ref.watch(_searchUiProvider).matchedCategories.isEmpty &&
                      ref.watch(_searchUiProvider).matchedWorkers.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Text(
                          isUrdu
                              ? 'کوئی نتیجہ نہیں ملا'
                              : 'No matching categories or workers found',
                          style: const TextStyle(color: AppColors.textGrey),
                        ),
                      ),
                    )
                  else ...[
                    if (ref.watch(_searchUiProvider).matchedCategories.isNotEmpty) ...[
                      Text(
                        isUrdu ? 'زمرہ جات' : 'Matching Categories',
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: ref
                            .watch(_searchUiProvider)
                            .matchedCategories
                            .map((cat) {
                          return ActionChip(
                            label: Text(cat.localizedName(isUrdu)),
                            backgroundColor: Colors.white,
                            onPressed: () {
                              _saveRecentSearch(
                                  ref.read(_searchUiProvider).query);
                              Navigator.of(context).pushNamed(
                                AppRoutes.clientElectrician,
                                arguments: cat.nameEn,
                              );
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                    ],
                    if (ref.watch(_searchUiProvider).matchedWorkers.isNotEmpty) ...[
                      Text(
                        isUrdu ? 'کاریگر' : 'Matching Workers',
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      ...ref.watch(_searchUiProvider).matchedWorkers.map((w) {
                        final model = ElectricianModel.fromWorkerModel(w);
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.navy,
                              backgroundImage: (model.photoUrl != null &&
                                      model.photoUrl!.isNotEmpty)
                                  ? NetworkImage(model.photoUrl!)
                                  : null,
                              child: (model.photoUrl == null ||
                                      model.photoUrl!.isEmpty)
                                  ? Text(
                                      model.initial,
                                      style:
                                          const TextStyle(color: Colors.white),
                                    )
                                  : null,
                            ),
                            title: Text(model.name,
                                style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text('${model.category} · ⭐ ${model.rating}'),
                            trailing: Text('Rs ${model.price}',
                                style: const TextStyle(
                                    color: AppColors.green,
                                    fontWeight: FontWeight.w700)),
                            onTap: () {
                              _saveRecentSearch(
                                  ref.read(_searchUiProvider).query);
                              Navigator.of(context, rootNavigator: true).pushNamed(
                                AppRoutes.clientWorkerDetail,
                                arguments: model,
                              );
                            },
                          ),
                        );
                      }),
                    ],
                  ],
                ] else ...[
                  Text(strings.serviceCategories, style: textTheme.titleLarge),
                  const SizedBox(height: 16),
                  CategoryGrid(filters: filters),
                  const SizedBox(height: 16),
                  if (ref.watch(_searchUiProvider).recent.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isUrdu ? 'سابقہ تلاش' : 'Sabiqa Searches',
                          style: textTheme.titleLarge,
                        ),
                        TextButton(
                          onPressed: _clearRecentSearches,
                          child: Text(
                            isUrdu ? 'صاف کریں' : 'Clear',
                            style: const TextStyle(color: AppColors.orange),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (final search in ref.watch(_searchUiProvider).recent)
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
                                  style: textTheme.bodyLarge?.copyWith(fontSize: 15),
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
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
