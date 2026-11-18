import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/home/provider.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/role_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/role_selection.dart';

class RoleSelectionScreen extends ConsumerWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedRole = ref.watch(roleSelectionProvider);
    final strings = ref.watch(appStringsProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              color: AppColors.splashBackground,
              padding: EdgeInsets.only(
                top: MediaQuery.paddingOf(context).top + 16,
                bottom: 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: Responsive.contentMaxWidth(context),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.horizontalPadding(context),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Sahulat ',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  TextSpan(
                                    text: 'Ghar',
                                    style: TextStyle(color: AppColors.orange),
                                  ),
                                ],
                              ),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Spacer(),
                            Icon(
                              Icons.verified_user_outlined,
                              color: Colors.white70,
                              size: 22,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          strings.whoAreYou,
                          style: TextStyle(
                            fontSize: Responsive.fontSize(context, 24),
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          strings.whoAreYouSubtitle,
                          style: TextStyle(
                            fontSize: Responsive.fontSize(context, 14),
                            color: const Color(0xFF8FB8E8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Role options
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: Responsive.contentMaxWidth(context),
                  ),
                  child: ListView.separated(
                    padding: EdgeInsets.all(
                      Responsive.horizontalPadding(context),
                    ),
                    itemCount: roleItems.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final role = roleItems[index];
                      final localizedRole = RoleModel(
                        title: index == 0
                            ? strings.clientRole
                            : index == 1
                                ? strings.workerRole
                                : strings.businessRole,
                        subtitle: index == 0
                            ? strings.clientRoleDesc
                            : index == 1
                                ? strings.workerRoleDesc
                                : strings.businessRoleDesc,
                        icon: role.icon,
                        iconColor: role.iconColor,
                        iconBackground: role.iconBackground,
                      );

                      return RoleCard(
                        role: localizedRole,
                        isSelected: selectedRole == index,
                        onTap: () {
                          ref
                              .read(roleSelectionProvider.notifier)
                              .selectRole(index);
                        },
                      );
                    },
                  ),
                ),
              ),
            ),

            // Continue button
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: Responsive.contentMaxWidth(context),
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        Responsive.horizontalPadding(context),
                        12,
                        Responsive.horizontalPadding(context),
                        16,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: Responsive.buttonHeight(context),
                        child: ElevatedButton(
                          onPressed: () async {
                            final user =
                                ref.read(authServiceProvider).currentUser;
                            if (user != null) {
                              final roleName = selectedRole == 0
                                  ? 'client'
                                  : selectedRole == 1
                                      ? 'worker'
                                      : 'business';
                              await ref
                                  .read(authViewModelProvider.notifier)
                                  .saveUserRole(
                                    user.uid,
                                    user.phoneNumber ?? '',
                                    roleName,
                                  );
                            }
                            if (!context.mounted) return;
                            switch (selectedRole) {
                              case 0:
                                if (user != null) {
                                  final userDoc = await ref
                                      .read(firestoreServiceProvider)
                                      .getUser(user.uid);
                                  final hasProfile = userDoc != null &&
                                      (userDoc['name'] as String?)
                                              ?.trim()
                                              .isNotEmpty ==
                                          true;
                                  if (!context.mounted) return;
                                  if (hasProfile) {
                                    Navigator.pushNamedAndRemoveUntil(
                                      context,
                                      AppRoutes.clientMainShell,
                                      (route) => false,
                                    );
                                    break;
                                  }
                                }
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  AppRoutes.clientEditProfile,
                                  (route) => false,
                                );
                                break;
                              case 1:
                                if (user != null) {
                                  final worker = await ref
                                      .read(workerServiceProvider)
                                      .getWorker(user.uid);
                                  final hasProfile = worker != null &&
                                      worker.name.trim().isNotEmpty;
                                  if (!context.mounted) return;
                                  if (hasProfile) {
                                    Navigator.pushNamedAndRemoveUntil(
                                      context,
                                      AppRoutes.workerMainShell,
                                      (route) => false,
                                    );
                                    break;
                                  }
                                }
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  AppRoutes.workerStep1,
                                  (route) => false,
                                );
                                break;
                              case 2:
                                if (user != null) {
                                  final businessDoc = await ref
                                      .read(businessServiceProvider)
                                      .getBusiness(user.uid);
                                  final hasBusiness = businessDoc != null &&
                                      (businessDoc['companyName'] as String?)
                                              ?.trim()
                                              .isNotEmpty ==
                                          true;
                                  if (!context.mounted) return;
                                  if (hasBusiness) {
                                    Navigator.pushNamedAndRemoveUntil(
                                      context,
                                      AppRoutes.businessMainShell,
                                      (route) => false,
                                    );
                                    break;
                                  }
                                }
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  AppRoutes.businessRegistration,
                                  (route) => false,
                                );
                                break;
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.green,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            strings.continueText,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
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
