import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/core/utils/suspension_helper.dart';
import 'package:sahulatgher/models/profile/home_peofile.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

class ProfileHeader extends ConsumerWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(currentUserProfileProvider).value;
    final hPad = Responsive.horizontalPadding(context);
    final avatarSize = Responsive.wp(context, 16).clamp(56.0, 84.0);

    final displayName =
        (userProfile?.name != null && userProfile!.name!.trim().isNotEmpty)
            ? userProfile.name!.trim()
            : ((userProfile?.phone != null && userProfile!.phone.isNotEmpty)
                ? userProfile.phone
                : 'Sahulat User');

    final displayPhone =
        (userProfile?.phone != null && userProfile!.phone.isNotEmpty)
            ? userProfile.phone
            : '';

    final hasPhoto = userProfile?.profilePicUrl != null &&
        userProfile!.profilePicUrl!.trim().isNotEmpty;

    final isSuspended = isAccountSuspended(userStatus: userProfile?.status);

    return Container(
      width: double.infinity,
      color: AppColors.splashBackground,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 16),
          child: Row(
            children: [
              CircleAvatar(
                radius: avatarSize / 2,
                backgroundColor: AppColors.splashTrack,
                backgroundImage:
                    hasPhoto ? NetworkImage(userProfile.profilePicUrl!) : null,
                onBackgroundImageError: hasPhoto
                    ? (error, stackTrace) {
                        debugPrint('Image Error: $error');
                      }
                    : null,
                child: !hasPhoto
                    ? Text(
                        displayName.isNotEmpty
                            ? displayName[0].toUpperCase()
                            : '?',
                        style: TextStyle(
                          fontSize: avatarSize * 0.4,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      )
                    : null,
              ),
              SizedBox(width: Responsive.wp(context, 3.5)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    if (displayPhone.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        displayPhone,
                        style: const TextStyle(
                          color: Color(0xFF7FB2F0),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isSuspended
                      ? const Color(0xFFB91C1C)
                      : ((userProfile?.name != null &&
                              userProfile!.name!.trim().isNotEmpty)
                          ? AppColors.green
                          : AppColors.orange),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isSuspended
                      ? 'Suspended'
                      : ((userProfile?.name != null &&
                              userProfile!.name!.trim().isNotEmpty)
                          ? 'Active'
                          : 'Pending'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileMenuTile extends StatelessWidget {
  final ProfileMenuModel item;
  final VoidCallback onTap;

  const ProfileMenuTile({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Color(0xFFE9EEF5),
                  shape: BoxShape.circle,
                ),
                child: Icon(item.icon, color: AppColors.navy, size: 22),
              ),
              SizedBox(width: Responsive.wp(context, 3.5)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.subtitle,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textGrey,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileLogoutButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;

  const ProfileLogoutButton({
    super.key,
    required this.onPressed,
    this.label = 'Logout',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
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
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
          child: Text(
            label,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}
