import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_dashbord.dart';
import 'package:sahulatgher/viewmodels/worker_profile/setting_provide.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/views/onboarding/location_screen.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/settings/setting.dart';
import 'package:sahulatgher/views/worker/dashbord/avalibility.dart';
import 'package:sahulatgher/views/worker/dashbord/profile/profile_edit.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_notifecation.dart';

class WorkerSettingsScreen extends ConsumerWidget {
  const WorkerSettingsScreen({super.key});

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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

    final settings = ref.watch(workerSettingsProvider);
    final notifier = ref.read(workerSettingsProvider.notifier);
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
                        isAvailable: settings.isAvailable,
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
                          notifier.toggleAvailability();
                          ref
                              .read(workerOnlineProvider.notifier)
                              .toggleOnline(!settings.isAvailable);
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
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LocationPermissionScreen(),
                            ),
                          );
                        },
                        onSupport: () {
                          _showMessage(
                            context,
                            strings.isUrdu
                                ? 'سہولت گھر ہیلپ لائن: 852-724-111 42 92+'
                                : 'SahulatGhar Helpline: +92 42 111-724-852',
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      WorkerLogoutButton(
                        onPressed: () async {
                          await ref
                              .read(authViewModelProvider.notifier)
                              .signOut();
                          if (!context.mounted) return;
                          Navigator.pushNamedAndRemoveUntil(
                            context,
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
