import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/profile/profile_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/profile/home_peofile.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/views/widgets/profile_nav_widget/home_profile_widget.dart';

class ProfileTabScreen extends ConsumerWidget {
  const ProfileTabScreen({super.key});

  void _openMenuScreen(
      BuildContext context, WidgetRef ref, ProfileMenuAction action) {
    switch (action) {
      case ProfileMenuAction.editProfile:
        Navigator.of(context).pushNamed(AppRoutes.clientEditProfile);
        break;

      case ProfileMenuAction.addresses:
        Navigator.of(context, rootNavigator: true)
            .pushNamed(AppRoutes.clientSavedAddresses);
        break;

      case ProfileMenuAction.payments:
        Navigator.of(context).pushNamed(AppRoutes.clientPaymentHistory);
        break;

      case ProfileMenuAction.notifications:
        Navigator.of(context, rootNavigator: true)
            .pushNamed(AppRoutes.clientNotifications);
        break;

      case ProfileMenuAction.language:
        _showLanguageSheet(context, ref);
        break;

      case ProfileMenuAction.support:
        Navigator.of(context).pushNamed(AppRoutes.clientHelp);
        break;

      case ProfileMenuAction.about:
        Navigator.of(context, rootNavigator: true)
            .pushNamed(AppRoutes.clientComplaint);
        break;
    }
  }

  Future<void> _showLanguageSheet(BuildContext context, WidgetRef ref) async {
    final strings = ref.read(appStringsProvider);
    final current = ref.read(languageProvider);
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text(
              strings.appLanguage,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(
                current == AppLanguage.english
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: AppColors.green,
              ),
              title: const Text('English'),
              onTap: () async {
                ref
                    .read(languageProvider.notifier)
                    .selectLanguage(AppLanguage.english);
                final uid = ref.read(firebaseUserProvider).value?.uid;
                if (uid != null) {
                  await ref
                      .read(firestoreServiceProvider)
                      .updateUserFields(uid, {'language': 'en'});
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: Icon(
                current == AppLanguage.urdu
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: AppColors.green,
              ),
              title: const Text('اردو (Urdu)'),
              onTap: () async {
                ref
                    .read(languageProvider.notifier)
                    .selectLanguage(AppLanguage.urdu);
                final uid = ref.read(firebaseUserProvider).value?.uid;
                if (uid != null) {
                  await ref
                      .read(firestoreServiceProvider)
                      .updateUserFields(uid, {'language': 'ur'});
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(profileMenuProvider);
    final strings = ref.watch(appStringsProvider);

    ProfileMenuModel localize(ProfileMenuModel item) {
      switch (item.action) {
        case ProfileMenuAction.editProfile:
          return ProfileMenuModel(
            icon: item.icon,
            title: strings.editProfile,
            subtitle: strings.editProfileSubtitle,
            action: item.action,
          );
        case ProfileMenuAction.addresses:
          return ProfileMenuModel(
            icon: item.icon,
            title: strings.myAddresses,
            subtitle: strings.myAddressesSubtitle,
            action: item.action,
          );
        case ProfileMenuAction.payments:
          return ProfileMenuModel(
            icon: item.icon,
            title: strings.paymentMethods,
            subtitle: strings.paymentMethodsSubtitle,
            action: item.action,
          );
        case ProfileMenuAction.notifications:
          return ProfileMenuModel(
            icon: item.icon,
            title: strings.notifications,
            subtitle: strings.notificationsSubtitle,
            action: item.action,
          );
        case ProfileMenuAction.language:
          return ProfileMenuModel(
            icon: item.icon,
            title: strings.appLanguage,
            subtitle: strings.appLanguageSubtitle,
            action: item.action,
          );
        case ProfileMenuAction.support:
          return ProfileMenuModel(
            icon: item.icon,
            title: strings.helpAndSupport,
            subtitle: strings.helpSubtitle,
            action: item.action,
          );
        case ProfileMenuAction.about:
          return ProfileMenuModel(
            icon: item.icon,
            title: strings.complaints,
            subtitle: strings.complaintsSubtitle,
            action: item.action,
          );
      }
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.background,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.contentMaxWidth(context),
          ),
          child: Column(
            children: [
              const ProfileHeader(),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = localize(items[index]);

                    return ProfileMenuTile(
                      item: item,
                      onTap: () {
                        _openMenuScreen(context, ref, item.action);
                      },
                    );
                  },
                ),
              ),
              ProfileLogoutButton(
                label: strings.logout,
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(strings.logout),
                      content: Text(
                        strings.isUrdu
                            ? 'کیا آپ واقعی لاگ آؤٹ کرنا چاہتے ہیں؟'
                            : 'Are you sure you want to logout?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text(strings.isUrdu ? 'نہیں' : 'Cancel'),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red),
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text(strings.logout,
                              style: const TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                  if (confirmed != true) return;
                  await ref.read(authViewModelProvider.notifier).signOut();
                  if (!context.mounted) return;
                  Navigator.of(context, rootNavigator: true)
                      .pushNamedAndRemoveUntil(
                    AppRoutes.phoneLogin,
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
