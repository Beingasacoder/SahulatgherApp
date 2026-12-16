import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/models/firebase/business_models.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

void showMeriPostsSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const _MeriPostsSheet(),
  );
}

class _MeriPostsUiState {
  final List<BusinessJobPostModel> posts;
  final bool loading;
  final String? error;
  final Set<String> closingIds;

  const _MeriPostsUiState({
    this.posts = const [],
    this.loading = true,
    this.error,
    this.closingIds = const {},
  });

  _MeriPostsUiState copyWith({
    List<BusinessJobPostModel>? posts,
    bool? loading,
    String? error,
    bool clearError = false,
    Set<String>? closingIds,
  }) {
    return _MeriPostsUiState(
      posts: posts ?? this.posts,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
      closingIds: closingIds ?? this.closingIds,
    );
  }
}

class _MeriPostsUiNotifier extends AutoDisposeNotifier<_MeriPostsUiState> {
  @override
  _MeriPostsUiState build() => const _MeriPostsUiState();

  void startLoading() => state = state.copyWith(loading: true, clearError: true);
  void stopLoading() => state = state.copyWith(loading: false);
  void setPosts(List<BusinessJobPostModel> posts) =>
      state = state.copyWith(posts: posts, loading: false);
  void setError(String err) =>
      state = state.copyWith(error: err, loading: false);
  void addClosing(String id) =>
      state = state.copyWith(closingIds: {...state.closingIds, id});
  void removeClosing(String id) => state = state.copyWith(
      closingIds: state.closingIds.where((e) => e != id).toSet());
}

final _meriPostsUiProvider =
    NotifierProvider.autoDispose<_MeriPostsUiNotifier, _MeriPostsUiState>(
  _MeriPostsUiNotifier.new,
);

class _MeriPostsSheet extends ConsumerStatefulWidget {
  const _MeriPostsSheet();

  @override
  ConsumerState<_MeriPostsSheet> createState() => _MeriPostsSheetState();
}

class _MeriPostsSheetState extends ConsumerState<_MeriPostsSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final uid = ref.read(firebaseUserProvider).value?.uid ?? '';
    if (uid.isEmpty) {
      if (mounted) ref.read(_meriPostsUiProvider.notifier).stopLoading();
      return;
    }
    ref.read(_meriPostsUiProvider.notifier).startLoading();
    try {
      final list = await ref.read(businessServiceProvider).getJobPosts(uid);
      if (mounted) {
        ref.read(_meriPostsUiProvider.notifier).setPosts(list);
      }
    } catch (e) {
      if (mounted) {
        ref.read(_meriPostsUiProvider.notifier).setError(e.toString());
      }
    }
  }

  Future<void> _closePost(BusinessJobPostModel post) async {
    final uid = ref.read(firebaseUserProvider).value?.uid ?? '';
    if (uid.isEmpty ||
        ref.read(_meriPostsUiProvider).closingIds.contains(post.id)) {
      return;
    }
    ref.read(_meriPostsUiProvider.notifier).addClosing(post.id);
    try {
      await ref
          .read(businessServiceProvider)
          .closeJobPost(uid: uid, post: post);
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Post band kar di gayi'),
            backgroundColor: AppColors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) {
        ref.read(_meriPostsUiProvider.notifier).removeClosing(post.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final uiState = ref.watch(_meriPostsUiProvider);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      maxChildSize: 0.92,
      minChildSize: 0.45,
      builder: (ctx, scrollCtrl) {
        return Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isUrdu ? 'میری پوسٹس' : 'My Posts',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  IconButton(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh, color: AppColors.navy),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: uiState.loading
                  ? const Center(child: CircularProgressIndicator())
                  : uiState.error != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(uiState.error!,
                                  style: const TextStyle(color: Colors.red)),
                              TextButton(
                                onPressed: _load,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        )
                      : uiState.posts.isEmpty
                          ? Center(
                              child: Text(
                                isUrdu
                                    ? 'ابھی کوئی جاب پوسٹ نہیں کی گئی'
                                    : 'No job posts yet',
                                style:
                                    const TextStyle(color: AppColors.textGrey),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _load,
                              child: ListView.separated(
                                controller: scrollCtrl,
                                padding: const EdgeInsets.all(14),
                                itemCount: uiState.posts.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (_, i) {
                                  final post = uiState.posts[i];
                                  final isOpen = post.status == 'open';
                                  final isClosing =
                                      uiState.closingIds.contains(post.id);

                                  return Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border:
                                          Border.all(color: AppColors.border),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                post.title,
                                                style: const TextStyle(
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.navy,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3),
                                              decoration: BoxDecoration(
                                                color: isOpen
                                                    ? const Color(0xFFDCFCE7)
                                                    : const Color(0xFFF1F5F9),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                isOpen ? 'Open' : 'Closed',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: isOpen
                                                      ? AppColors.green
                                                      : AppColors.textGrey,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${post.totalRoles} Roles · ${post.totalWorkers} Workers · ${post.city}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textGrey,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        ...post.positions.map(
                                          (pos) => InkWell(
                                            onTap: () {
                                              Navigator.pop(context);
                                              Navigator.of(context,
                                                      rootNavigator: true)
                                                  .pushNamed(
                                                AppRoutes.businessJobDetails,
                                                arguments: pos.jobId,
                                              );
                                            },
                                            child: Container(
                                              margin: const EdgeInsets.only(
                                                  bottom: 6),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 8),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF8FAFC),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      '${pos.title} (${pos.workersNeeded}) · Rs ${pos.salary}/mo',
                                                      style: const TextStyle(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: AppColors.navy,
                                                      ),
                                                    ),
                                                  ),
                                                  const Icon(
                                                    Icons.chevron_right,
                                                    size: 18,
                                                    color: AppColors.textGrey,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (isOpen)
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: TextButton.icon(
                                              onPressed: isClosing
                                                  ? null
                                                  : () => _closePost(post),
                                              icon: isClosing
                                                  ? const SizedBox(
                                                      width: 14,
                                                      height: 14,
                                                      child:
                                                          CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                      ),
                                                    )
                                                  : const Icon(
                                                      Icons.close,
                                                      size: 16,
                                                      color: Colors.red,
                                                    ),
                                              label: Text(
                                                isUrdu
                                                    ? 'پوسٹ بند کریں'
                                                    : 'Close Post',
                                                style: const TextStyle(
                                                  color: Colors.red,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
            ),
          ],
        );
      },
    );
  }
}
