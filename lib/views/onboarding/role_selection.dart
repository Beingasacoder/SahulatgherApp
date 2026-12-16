import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

class _RoleSelectionLoadingNotifier extends AutoDisposeNotifier<bool> {
  @override
  bool build() => false;

  void setLoading(bool value) => state = value;
}

final _roleSelectionLoadingProvider =
    NotifierProvider.autoDispose<_RoleSelectionLoadingNotifier, bool>(
  _RoleSelectionLoadingNotifier.new,
);

class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() =>
      _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _redirectIfExistingRole());
  }

  Future<void> _redirectIfExistingRole() async {
    final user = ref.read(authServiceProvider).currentUser;
    if (user == null) return;
    try {
      final userDoc =
          await ref.read(firestoreServiceProvider).getUser(user.uid);
      final existingRole = (userDoc?['role'] as String?)?.trim().toLowerCase();
      if (!mounted) return;
      if (existingRole == 'client' ||
          existingRole == 'worker' ||
          existingRole == 'business') {
        await _navigateToRoleHome(existingRole!, user.uid, userDoc);
      }
    } catch (_) {}
  }

  Future<void> _navigateToRoleHome(
    String roleName,
    String uid,
    Map<String, dynamic>? userDoc,
  ) async {
    if (!mounted) return;
    switch (roleName) {
      case 'client':
        final hasProfile = userDoc != null &&
            (userDoc['name'] as String?)?.trim().isNotEmpty == true;
        Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
          hasProfile ? AppRoutes.clientMainShell : AppRoutes.clientEditProfile,
          (route) => false,
        );
        break;
      case 'worker':
        final worker = await ref.read(workerServiceProvider).getWorker(uid);
        if (!mounted) return;
        final targetRoute = WorkerService.resolveOnboardingRoute(worker);
        Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
          targetRoute,
          (route) => false,
        );
        break;
      case 'business':
        final businessDoc =
            await ref.read(businessServiceProvider).getBusiness(uid);
        final hasBusiness = businessDoc != null &&
            (businessDoc['companyName'] as String?)?.trim().isNotEmpty == true;
        if (!mounted) return;
        Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
          hasBusiness
              ? AppRoutes.businessMainShell
              : AppRoutes.businessRegistration,
          (route) => false,
        );
        break;
    }
  }

  Future<void> _onContinue(int selectedRole) async {
    if (ref.read(_roleSelectionLoadingProvider)) return;
    ref.read(_roleSelectionLoadingProvider.notifier).setLoading(true);
    final strings = ref.read(appStringsProvider);
    try {
      final user = ref.read(authServiceProvider).currentUser;
      final roleName = selectedRole == 0
          ? 'client'
          : selectedRole == 1
              ? 'worker'
              : 'business';

      if (user != null) {
        final userDoc =
            await ref.read(firestoreServiceProvider).getUser(user.uid);
        final existingRole =
            (userDoc?['role'] as String?)?.trim().toLowerCase() ?? '';
        if (existingRole.isNotEmpty &&
            (existingRole == 'client' ||
                existingRole == 'worker' ||
                existingRole == 'business') &&
            existingRole != roleName) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  strings.isUrdu
                      ? 'یہ نمبر پہلے سے $existingRole اکاؤنٹ کے طور پر رجسٹرڈ ہے۔ ایک صارف صرف ایک ہی اکاؤنٹ بنا سکتا ہے۔'
                      : 'This account is already registered as $existingRole. One user can only create one account.',
                ),
                backgroundColor: Colors.red.shade700,
              ),
            );
            await _navigateToRoleHome(existingRole, user.uid, userDoc);
          }
          return;
        }

        await ref.read(authViewModelProvider.notifier).saveUserRole(
              user.uid,
              user.phoneNumber ?? '',
              roleName,
            );
        if (roleName == 'client') {
          bool alreadyHasLocation = false;
          try {
            final prefs = await SharedPreferences.getInstance();
            alreadyHasLocation =
                (prefs.getBool('location_completed_${user.uid}') ?? false) ||
                    (prefs.getBool('location_completed') ?? false);
            if (!alreadyHasLocation) {
              final addrSnap = await FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .collection('addresses')
                  .limit(1)
                  .get();
              if (addrSnap.docs.isNotEmpty) {
                alreadyHasLocation = true;
                await prefs.setBool('location_completed', true);
                await prefs.setBool('location_completed_${user.uid}', true);
              }
            }
          } catch (_) {}
          if (!mounted) return;
          if (!alreadyHasLocation) {
            Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
              AppRoutes.locationPermission,
              (route) => false,
            );
            return;
          }
        }
        await _navigateToRoleHome(roleName, user.uid, userDoc);
        return;
      }

      if (!mounted) return;
      switch (selectedRole) {
        case 0:
          Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
            AppRoutes.clientEditProfile,
            (route) => false,
          );
          break;
        case 1:
          Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
            AppRoutes.workerStep1,
            (route) => false,
          );
          break;
        case 2:
          Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
            AppRoutes.businessRegistration,
            (route) => false,
          );
          break;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        ref.read(_roleSelectionLoadingProvider.notifier).setLoading(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedRole = ref.watch(roleSelectionProvider);
    final strings = ref.watch(appStringsProvider);
    final isLoading = ref.watch(_roleSelectionLoadingProvider);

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
                          onPressed: isLoading
                              ? null
                              : () => _onContinue(selectedRole),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.green,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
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
