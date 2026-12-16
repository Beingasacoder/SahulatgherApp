import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

class WorkerSettingsHeader extends ConsumerWidget {
  final VoidCallback onBack;

  const WorkerSettingsHeader({super.key, required this.onBack});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Container(
      color: AppColors.splashBackground,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 22,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              Text(
                strings.settings,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.more_horiz,
                  color: Colors.white,
                  size: 24,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WorkerSettingsProfile extends ConsumerWidget {
  const WorkerSettingsProfile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final worker = ref.watch(currentWorkerProfileProvider).value;
    final userProfile = ref.watch(currentUserProfileProvider).value;

    final wName = worker?.name.trim();
    final uName = userProfile?.name?.trim();
    final name = (wName != null && wName.isNotEmpty)
        ? wName
        : ((uName != null && uName.isNotEmpty)
            ? uName
            : (strings.isUrdu ? 'کاریگر' : 'Worker'));

    final wProf = worker?.profession.trim();
    final profession = (wProf != null && wProf.isNotEmpty)
        ? wProf
        : (strings.isUrdu ? 'ماہر کاریگر' : 'Skilled Worker');

    final wCity = worker?.city.trim();
    final uCity = userProfile?.city?.trim();
    final city = (wCity != null && wCity.isNotEmpty)
        ? wCity
        : ((uCity != null && uCity.isNotEmpty) ? uCity : '');

    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'W';
    final photo =
        worker?.profilePicUrl?.trim() ?? userProfile?.photoUrl?.trim();
    final hasPhoto = photo != null && photo.isNotEmpty;

    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.splashBackground,
            image: hasPhoto
                ? DecorationImage(
                    image: NetworkImage(photo),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: !hasPhoto
              ? Center(
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              : null,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                city.isNotEmpty ? '$profession • $city' : profession,
                style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class WorkerSettingsProfileButton extends ConsumerWidget {
  final VoidCallback onPressed;

  const WorkerSettingsProfileButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.splashBackground,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          strings.editProfile,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class WorkerAvailabilityTile extends ConsumerWidget {
  final bool isAvailable;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  const WorkerAvailabilityTile({
    super.key,
    required this.isAvailable,
    required this.onTap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.power_settings_new_rounded,
              color: AppColors.green,
              size: 26,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.availableForWork,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isAvailable ? strings.onlineActive : strings.offline,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: isAvailable
                          ? AppColors.green
                          : const Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 52,
                height: 32,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: isAvailable
                      ? AppColors.green
                      : const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 200),
                  alignment: isAvailable
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  ),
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

class WorkerSettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const WorkerSettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFF1F5F9),
                ),
                child: Icon(icon, color: const Color(0xFF94A3B8), size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF9CA3AF),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WorkerSettingsOptionsCard extends ConsumerWidget {
  final VoidCallback onNotifications;
  final VoidCallback onLanguage;
  final VoidCallback onLocation;
  final VoidCallback onSupport;
  final VoidCallback? onCertificates;
  final VoidCallback? onPayout;
  final VoidCallback? onDeleteAccount;

  const WorkerSettingsOptionsCard({
    super.key,
    required this.onNotifications,
    required this.onLanguage,
    required this.onLocation,
    required this.onSupport,
    this.onCertificates,
    this.onPayout,
    this.onDeleteAccount,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          WorkerSettingsTile(
            icon: Icons.verified_user_outlined,
            title: strings.isUrdu
                ? 'مہارت اور اسناد کی تصدیق'
                : 'Skill Certification & CNIC',
            subtitle: strings.isUrdu
                ? 'اسناد اور شناختی کارڈ اپلوڈ کریں'
                : 'Upload certificates and CNIC verification',
            onTap: onCertificates ?? () {},
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          WorkerSettingsTile(
            icon: Icons.notifications_none_rounded,
            title: strings.notificationPreferences,
            subtitle: strings.alertsAndUpdates,
            onTap: onNotifications,
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          WorkerSettingsTile(
            icon: Icons.language_rounded,
            title: strings.languageUrduEnglish,
            subtitle: strings.chooseAppLanguage,
            onTap: onLanguage,
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          WorkerSettingsTile(
            icon: Icons.location_on_outlined,
            title: strings.cityLocation,
            subtitle: strings.setYourArea,
            onTap: onLocation,
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          WorkerSettingsTile(
            icon: Icons.headset_mic_outlined,
            title: strings.helpAndSupport,
            subtitle: strings.contactSupportTeam,
            onTap: onSupport,
          ),
          if (onPayout != null) ...[
            const Divider(height: 1, color: Color(0xFFF3F4F6)),
            WorkerSettingsTile(
              icon: Icons.account_balance_wallet_outlined,
              title: strings.isUrdu ? 'رقم وصولی کا کھاتہ' : 'Payout Account',
              subtitle: strings.isUrdu
                  ? 'جاز کیش، ایزی پیسہ یا بینک'
                  : 'JazzCash, Easypaisa or Bank',
              onTap: onPayout!,
            ),
          ],
          if (onDeleteAccount != null) ...[
            const Divider(height: 1, color: Color(0xFFF3F4F6)),
            WorkerSettingsTile(
              icon: Icons.person_off_outlined,
              title: strings.isUrdu
                  ? 'اکاؤنٹ ختم کرنے کی درخواست'
                  : 'Request Account Deletion',
              subtitle: strings.isUrdu
                  ? 'اکاؤنٹ اور ڈیٹا ختم کرنے کی درخواست'
                  : 'Request deletion of your account and data',
              onTap: onDeleteAccount!,
            ),
          ],
        ],
      ),
    );
  }
}

class WorkerLogoutButton extends ConsumerWidget {
  final VoidCallback onPressed;

  const WorkerLogoutButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFDC2626),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          strings.logout,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
