import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/views/widgets/business_widgets/profile_and_settings.dart';

class BusinessProfileSettingsScreen extends ConsumerWidget {
  final VoidCallback? onInvoicesTap;
  final VoidCallback? onAlertsTap;

  const BusinessProfileSettingsScreen({
    super.key,
    this.onInvoicesTap,
    this.onAlertsTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final whatsappEnabled = ref.watch(businessWhatsAppAlertProvider);
    final currentLang = ref.watch(languageProvider);
    final strings = ref.watch(appStringsProvider);
    final businessProfile = ref.watch(currentBusinessProfileProvider).value;

    final companyName =
        (businessProfile?['companyName'] as String?)?.trim().isNotEmpty == true
            ? (businessProfile!['companyName'] as String).trim()
            : 'Al-Noor Enterprises';
    final contactPerson =
        (businessProfile?['contactPerson'] as String?)?.trim().isNotEmpty ==
                true
            ? (businessProfile!['contactPerson'] as String).trim()
            : 'Admin';
    final city = (businessProfile?['city'] as String?) ?? 'Lahore';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BusinessAccountContainer(
          child: Column(
            children: [
              BusinessAccountHeader(title: strings.profileAndSettings),
              Container(
                width: double.infinity,
                color: AppColors.navy,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.verifiedPartner,
                      style: const TextStyle(
                        color: AppColors.orange,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            companyName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(Icons.verified,
                            color: Colors.green, size: 17),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$contactPerson • $city',
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(9),
                  children: [
                    BusinessSettingsTile(
                      icon: Icons.business_outlined,
                      title: strings.companyDetails,
                      subtitle: strings.businessRegInfo,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.businessVerification,
                        );
                      },
                    ),
                    BusinessSettingsTile(
                      icon: Icons.people_outline,
                      title: strings.staffAndContracts,
                      subtitle: strings.isUrdu
                          ? 'عملہ کی حاضری اور فعال معاہدات کا انتظام'
                          : 'Manage attendance and active staff contracts',
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.businessStaffContracts,
                        );
                      },
                    ),
                    BusinessSettingsTile(
                      icon: Icons.account_balance_wallet_outlined,
                      title: strings.billingAndAutoPay,
                      subtitle: strings.jazzCashAutoPayActive,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.businessInvoice,
                        );
                      },
                    ),
                    BusinessSettingsTile(
                      icon: Icons.notifications_active_outlined,
                      title: strings.whatsappAlerts,
                      subtitle: strings.receiveDailySummaries,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.businessAlerts,
                        );
                      },
                      trailing: Switch(
                        value: whatsappEnabled,
                        activeThumbColor: AppColors.green,
                        onChanged: (value) {
                          ref
                              .read(businessWhatsAppAlertProvider.notifier)
                              .state = value;
                        },
                      ),
                    ),
                    BusinessSettingsTile(
                      icon: Icons.language,
                      title: strings.appLanguage,
                      subtitle: strings.appLanguageSubtitle,
                      trailing: DropdownButton<String>(
                        dropdownColor: AppColors.background,
                        value: currentLang == AppLanguage.urdu
                            ? 'Urdu'
                            : 'English',
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(
                            value: 'English',
                            child: Text(
                              'English',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'Urdu',
                            child: Text('Urdu', style: TextStyle(fontSize: 11)),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == 'Urdu') {
                            ref
                                .read(languageProvider.notifier)
                                .selectLanguage(AppLanguage.urdu);
                          } else if (value == 'English') {
                            ref
                                .read(languageProvider.notifier)
                                .selectLanguage(AppLanguage.english);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 7),
                    InkWell(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: AppColors.background,
                            title: Text(strings.logoutConfirmTitle),
                            content: Text(
                              strings.logoutConfirmMessage,
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(strings.cancel),
                              ),
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(context);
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
                                child: Text(
                                  strings.logout,
                                  style: const TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: const Color(0xFFE2E6EA)),
                        ),
                        child: Row(
                          children: [
                            Text(
                              strings.logout,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            const Icon(Icons.logout,
                                color: Colors.red, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
