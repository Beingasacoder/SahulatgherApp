import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/saved_workers_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/eletrition.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

class SavedWorkersScreen extends ConsumerWidget {
  const SavedWorkersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedAsync = ref.watch(savedWorkersStreamProvider);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          isUrdu ? 'محفوظ کاریگر' : 'Saved Workers',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.contentMaxWidth(context),
          ),
          child: savedAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => Center(
              child: Text(
                isUrdu
                    ? 'ڈیٹا لوڈ نہیں ہو سکا'
                    : 'Failed to load saved workers',
                style: const TextStyle(color: AppColors.textGrey),
              ),
            ),
            data: (workers) {
              if (workers.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.favorite_border_rounded,
                        size: 56,
                        color: AppColors.textGrey,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isUrdu
                            ? 'ابھی کوئی کاریگر محفوظ نہیں ہے'
                            : 'No saved workers yet',
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.textGrey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 14),
                itemCount: workers.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final w = workers[index];
                  final parts = w.name
                      .trim()
                      .split(RegExp(r'\s+'))
                      .where((p) => p.isNotEmpty)
                      .toList();
                  final init = parts.isEmpty
                      ? 'W'
                      : (parts.length >= 2
                          ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
                          : parts[0]
                              .substring(0, parts[0].length >= 2 ? 2 : 1)
                              .toUpperCase());

                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: AppColors.navy,
                        backgroundImage:
                            (w.photoUrl != null && w.photoUrl!.isNotEmpty)
                                ? NetworkImage(w.photoUrl!)
                                : null,
                        child: (w.photoUrl == null || w.photoUrl!.isEmpty)
                            ? Text(
                                init,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              )
                            : null,
                      ),
                      title: Text(
                        w.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      subtitle: Text(
                        '${w.categoryName} · ⭐ ${w.rating.toStringAsFixed(1)} · Rs ${w.visitFee}',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                      trailing: IconButton(
                        icon:
                            const Icon(Icons.favorite, color: Colors.redAccent),
                        onPressed: () async {
                          final user = ref.read(firebaseUserProvider).value;
                          if (user == null) return;
                          await ref
                              .read(savedWorkersServiceProvider)
                              .removeSavedWorker(user.uid, w.workerId);
                        },
                      ),
                      onTap: () {
                        Navigator.of(context, rootNavigator: true).pushNamed(
                          AppRoutes.clientWorkerDetail,
                          arguments: ElectricianModel(
                            workerId: w.workerId,
                            name: w.name,
                            initial: init,
                            rating: w.rating.toStringAsFixed(1),
                            jobs: '0',
                            distance: '2.0',
                            price: '${w.visitFee}',
                            status: 'Available now',
                            category: w.categoryName,
                            photoUrl: w.photoUrl,
                          ),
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
    );
  }
}
