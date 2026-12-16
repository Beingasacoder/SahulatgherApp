import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/certifecate.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/household_category_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/worker/onboarding/step1.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/onboarding/step1.dart';

class WorkerOnboardingStep1Screen extends ConsumerWidget {
  const WorkerOnboardingStep1Screen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final maxWidth = Responsive.contentMaxWidth(context);
    final strings = ref.watch(appStringsProvider);
    final selectedCategory = ref.watch(workerCategoryProvider);
    final categoriesAsync = ref.watch(workerCategoriesListProvider);
    final allCategories =
        categoriesAsync.value ?? const <WorkerCategoryModel>[];

    final skilledCategories = allCategories
        .where((item) => item.isSkilled)
        .toList();

    final unskilledCategories = allCategories
        .where((item) => !item.isSkilled)
        .toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            // Header
            WorkerStepHeader(
              step: 1,
              stepTitle: strings.selectYourWork,
              onBack: () => Navigator.maybePop(context),
            ),

            // Scrollable Content
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.horizontalPadding(context),
                      vertical: 16,
                    ),
                    children: [
                      // Title and Dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              strings.chooseYourCategory,
                              style: TextStyle(
                                fontSize: Responsive.fontSize(context, 18),
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                          const WorkerStepDots(activeStep: 1),
                        ],
                      ),

                      const SizedBox(height: 6),

                      Text(
                        strings.categoryDescription,
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 13),
                          color: const Color(0xFF6B7280),
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Skilled Workers
                      Text(
                        strings.skilledWorkers,
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 15),
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),

                      const SizedBox(height: 12),

                      WorkerCategoryGrid(
                        categories: skilledCategories,
                        selectedCategory: selectedCategory,
                        onSelected: (category) {
                          ref
                              .read(workerCategoryProvider.notifier)
                              .selectCategory(category);
                        },
                      ),

                      const SizedBox(height: 22),

                      // Unskilled Workers
                      Text(
                        strings.unskilledWorkers,
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 15),
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),

                      const SizedBox(height: 12),

                      WorkerCategoryGrid(
                        categories: unskilledCategories,
                        selectedCategory: selectedCategory,
                        onSelected: (category) {
                          ref
                              .read(workerCategoryProvider.notifier)
                              .selectCategory(category);
                        },
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),

            // Next Button
            Padding(
              padding: EdgeInsets.only(
                left: Responsive.horizontalPadding(context),
                right: Responsive.horizontalPadding(context),
                bottom: 16,
                top: 8,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: SizedBox(
                    width: double.infinity,
                    height: Responsive.buttonHeight(context),
                    child: ElevatedButton(
                      onPressed: () async {
                        final user = FirebaseAuth.instance.currentUser;
                        final category = ref.read(workerCategoryProvider);
                        if (user != null) {
                          try {
                            final workerRef = FirebaseFirestore.instance
                                .collection('workers')
                                .doc(user.uid);
                            final existing = await workerRef.get();
                            final selectedModel = allCategories
                                .cast<WorkerCategoryModel?>()
                                .firstWhere(
                                  (c) => c?.label == category,
                                  orElse: () => null,
                                );
                            final workerType = selectedModel != null
                                ? (selectedModel.isSkilled
                                    ? 'skilled'
                                    : 'unskilled')
                                : (isHouseholdCategory(category)
                                    ? 'unskilled'
                                    : 'skilled');
                            await workerRef.set({
                              'uid': user.uid,
                              if (!existing.exists) 'employedBy': null,
                              'type': workerType,
                              'categoryIds': [category],
                              'primaryCategoryId': category,
                              'profession': category,
                              'skills': [category],
                              'onboarding': {'step': 'description'},
                              'updatedAt': FieldValue.serverTimestamp(),
                            }, SetOptions(merge: true));
                          } catch (_) {}
                        }
                        if (!context.mounted) return;
                        Navigator.pushNamed(
                          context,
                          AppRoutes.workerStep2,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        strings.next,
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 15),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
