import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

class RoleNavigationHelper {
  /// Checks if the signed-in user already has a locked role in Firestore.
  /// If so, navigates directly to their role's home/onboarding screen without
  /// showing RoleSelectionScreen. Otherwise opens [AppRoutes.roleSelection].
  static Future<void> navigateToExistingRoleOrSelection(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final user = ref.read(authServiceProvider).currentUser;
    if (user != null) {
      try {
        final userDoc =
            await ref.read(firestoreServiceProvider).getUser(user.uid);
        final role = (userDoc?['role'] as String?)?.trim().toLowerCase() ?? '';
        if (!context.mounted) return;

        switch (role) {
          case 'client':
            final hasProfile = userDoc != null &&
                (userDoc['name'] as String?)?.trim().isNotEmpty == true;
            Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
              hasProfile
                  ? AppRoutes.clientMainShell
                  : AppRoutes.clientEditProfile,
              (route) => false,
            );
            return;
          case 'worker':
            final worker =
                await ref.read(workerServiceProvider).getWorker(user.uid);
            if (!context.mounted) return;
            final targetRoute = WorkerService.resolveOnboardingRoute(worker);
            Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
              targetRoute,
              (route) => false,
            );
            return;
          case 'business':
            final businessDoc =
                await ref.read(businessServiceProvider).getBusiness(user.uid);
            final hasBusiness = businessDoc != null &&
                (businessDoc['companyName'] as String?)?.trim().isNotEmpty ==
                    true;
            if (!context.mounted) return;
            Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
              hasBusiness
                  ? AppRoutes.businessMainShell
                  : AppRoutes.businessRegistration,
              (route) => false,
            );
            return;
        }
      } catch (_) {}
    }

    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.roleSelection);
  }
}
