import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/category_cache_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/firebase/category_firebase_model.dart';
import 'package:sahulatgher/theme/app_color.dart';

final subcategoriesProvider = FutureProvider.autoDispose
    .family<List<CategoryFirebaseModel>, String>((ref, parentId) async {
  if (parentId.trim().isEmpty) return const [];
  return ref.read(categoryCacheServiceProvider).getSubcategories(parentId);
});

class SubcategoryListScreen extends ConsumerWidget {
  final CategoryFirebaseModel? parent;

  const SubcategoryListScreen({super.key, this.parent});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final effectiveParent = parent ??
        (routeArgs is CategoryFirebaseModel ? routeArgs : null);

    final subsAsync = ref.watch(
      subcategoriesProvider(effectiveParent?.id ?? ''),
    );

    final maxWidth = Responsive.contentMaxWidth(context);
    final hPad = Responsive.horizontalPadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back, color: AppColors.navy, size: 22),
          ),
          title: Text(
            effectiveParent?.localizedName(isUrdu) ?? strings.allCategoriesTitle,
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
        body: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: subsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: Text(
                  isUrdu ? 'زمرہ جات لوڈ نہیں ہو سکے' : 'Could not load subcategories',
                  style: const TextStyle(color: AppColors.textGrey),
                ),
              ),
              data: (subs) {
                if (subs.isEmpty) {
                  return Center(
                    child: Text(
                      isUrdu ? 'کوئی ذیلی زمرہ موجود نہیں' : 'No subcategories found',
                      style: const TextStyle(color: AppColors.textGrey),
                    ),
                  );
                }
                return ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 16),
                  itemCount: subs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = subs[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.handyman_outlined,
                            color: AppColors.navy,
                          ),
                        ),
                        title: Text(
                          item.localizedName(isUrdu),
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        subtitle: (item.workerCount != null || item.minRate != null)
                            ? Text(
                                [
                                  if (item.workerCount != null)
                                    '${item.workerCount} ${isUrdu ? "کاریگر" : "workers"}',
                                  if (item.minRate != null)
                                    isUrdu
                                        ? 'کم از کم Rs ${item.minRate}'
                                        : 'from Rs ${item.minRate}',
                                ].join(' · '),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFF64748B),
                                ),
                              )
                            : null,
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: Color(0xFF94A3B8),
                        ),
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.clientElectrician,
                            arguments: item.nameEn,
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
