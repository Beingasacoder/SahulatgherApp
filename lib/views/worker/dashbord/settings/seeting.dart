import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_dashbord.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/core/services/location_native_service.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/settings/setting.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/views/worker/dashbord/settings/payout.dart';
import 'package:sahulatgher/views/worker/dashbord/settings/worker_help_support.dart';
import 'package:sahulatgher/views/worker/dashbord/avalibility.dart';
import 'package:sahulatgher/views/worker/dashbord/profile/profile_edit.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_notifecation.dart';

class WorkerSettingsScreen extends ConsumerWidget {
  const WorkerSettingsScreen({super.key});

  Future<void> _handleLocationPermission(
    BuildContext context,
    WidgetRef ref,
    AppStrings strings,
  ) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          strings.isUrdu
              ? 'موبائل لوکیشن کی اجازت مانگی جا رہی ہے...'
              : 'Requesting device location permission...',
        ),
        duration: const Duration(seconds: 1),
      ),
    );

    final result = await LocationNativeService.requestLocation();
    if (!context.mounted) return;

    if (result.granted) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final lat = result.latitude ?? 31.4697;
        final lng = result.longitude ?? 74.2728;
        try {
          await ref.read(workerServiceProvider).updateWorkerLocation(
                uid: user.uid,
                lat: lat,
                lng: lng,
              );
        } catch (_) {}
      }

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'لوکیشن کی اجازت مل گئی ہے اور لوکیشن اپ ڈیٹ کر دی گئی ہے۔'
                : 'Location permission granted and updated successfully.',
          ),
          backgroundColor: Colors.green.shade700,
          duration: const Duration(seconds: 3),
        ),
      );
    } else if (result.status == 'location_disabled') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'موبائل کا GPS / Location بند ہے۔ برائے مہربانی آن کریں۔'
                : 'Device GPS is disabled. Please enable it in device settings.',
          ),
          backgroundColor: Colors.orange.shade800,
          duration: const Duration(seconds: 3),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'لوکیشن کی اجازت نہیں دی گئی۔'
                : 'Location permission was denied.',
          ),
          backgroundColor: Colors.red.shade700,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _showDeleteAccountDialog(
    BuildContext context,
    WidgetRef ref,
    AppStrings strings,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          strings.isUrdu ? 'اکاؤنٹ ختم کرنے کی درخواست' : 'Delete Account Request',
        ),
        content: Text(
          strings.isUrdu
              ? 'کیا آپ واقعی اپنا اکاؤنٹ اور تمام ذاتی ڈیٹا ختم کرنے کی درخواست دینا چاہتے ہیں؟'
              : 'Are you sure you want to request deletion of your account and all associated personal data?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(strings.isUrdu ? 'منسوخ' : 'Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final user = ref.read(firebaseUserProvider).value;
              if (user != null) {
                try {
                  await ref
                      .read(workerServiceProvider)
                      .requestAccountDeletion(user.uid);
                  await ref.read(authViewModelProvider.notifier).signOut();
                  if (context.mounted) {
                    Navigator.of(context, rootNavigator: true)
                        .pushNamedAndRemoveUntil(
                      AppRoutes.phoneLogin,
                      (route) => false,
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          strings.isUrdu
                              ? 'اکاؤنٹ حذف کرنے میں مسئلہ آیا: $e'
                              : 'Failed to delete account: $e',
                        ),
                        backgroundColor: const Color(0xFFDC2626),
                      ),
                    );
                  }
                }
              }
            },
            child: Text(
              strings.isUrdu ? 'اکاؤنٹ ختم کریں' : 'Delete Account',
              style: const TextStyle(
                color: Color(0xFFDC2626),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, WidgetRef ref) {
    final strings = ref.read(appStringsProvider);
    final currentLang = ref.read(languageProvider);

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(strings.chooseAppLanguage),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('English'),
                trailing: currentLang == AppLanguage.english
                    ? const Icon(Icons.check_circle, color: AppColors.green)
                    : null,
                onTap: () {
                  ref
                      .read(languageProvider.notifier)
                      .selectLanguage(AppLanguage.english);
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                title: const Text('اردو'),
                trailing: currentLang == AppLanguage.urdu
                    ? const Icon(Icons.check_circle, color: AppColors.green)
                    : null,
                onTap: () {
                  ref
                      .read(languageProvider.notifier)
                      .selectLanguage(AppLanguage.urdu);
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    final isOnline = ref.watch(workerOnlineProvider);
    final strings = ref.watch(appStringsProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            WorkerSettingsHeader(onBack: () => Navigator.maybePop(context)),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 16,
                    ),
                    children: [
                      const WorkerSettingsProfile(),
                      const SizedBox(height: 16),
                      WorkerSettingsProfileButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const WorkerProfileEditScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      WorkerAvailabilityTile(
                        isAvailable: isOnline,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const WorkerAvailabilityScheduleScreen(),
                            ),
                          );
                        },
                        onToggle: () {
                          ref
                              .read(workerOnlineProvider.notifier)
                              .toggleOnline(!isOnline);
                        },
                      ),
                      const SizedBox(height: 16),
                      WorkerSettingsOptionsCard(
                        onCertificates: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.workerVerification,
                          );
                        },
                        onNotifications: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const WorkerNotificationsScreen(),
                            ),
                          );
                        },
                        onLanguage: () {
                          _showLanguageDialog(context, ref);
                        },
                        onLocation: () {
                          _handleLocationPermission(context, ref, strings);
                        },
                        onSupport: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const WorkerHelpSupportScreen(),
                            ),
                          );
                        },
                        onPayout: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const WorkerPayoutSetupScreen(),
                            ),
                          );
                        },
                        onDeleteAccount: () {
                          _showDeleteAccountDialog(context, ref, strings);
                        },
                      ),
                      const SizedBox(height: 20),
                      WorkerLogoutButton(
                        onPressed: () async {
                          await ref
                              .read(authViewModelProvider.notifier)
                              .signOut();
                          if (!context.mounted) return;
                          Navigator.of(context, rootNavigator: true)
                              .pushNamedAndRemoveUntil(
                            AppRoutes.phoneLogin,
                            (route) => false,
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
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
