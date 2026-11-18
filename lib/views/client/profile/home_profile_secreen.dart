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

  void _openMenuScreen(BuildContext context, ProfileMenuAction action) {
    switch (action) {
      case ProfileMenuAction.editProfile:
        Navigator.of(context).pushNamed(AppRoutes.clientEditProfile);
        break;

      case ProfileMenuAction.addresses:
        Navigator.of(context).pushNamed(AppRoutes.clientSavedAddresses);
        break;

      case ProfileMenuAction.payments:
        Navigator.of(context).pushNamed(AppRoutes.clientPayment);
        break;

      case ProfileMenuAction.notifications:
        Navigator.of(context).pushNamed(AppRoutes.clientNotifications);
        break;

      case ProfileMenuAction.language:
        Navigator.of(context).pushNamed(AppRoutes.language);
        break;

      case ProfileMenuAction.support:
        Navigator.of(context).pushNamed(AppRoutes.clientHelp);
        break;

      case ProfileMenuAction.about:
        Navigator.of(context).pushNamed(AppRoutes.clientComplaint);
        break;
    }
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
                        _openMenuScreen(context, item.action);
                      },
                    );
                  },
                ),
              ),
              ProfileLogoutButton(
                label: strings.logout,
                onPressed: () async {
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
