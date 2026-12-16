import 'package:sahulatgher/models/firebase/business_models.dart';

class UnskilledPlatformSettings {
  final int trialDays;
  final int noticeDays;
  final int invoiceDueDays;

  const UnskilledPlatformSettings({
    this.trialDays = 3,
    this.noticeDays = 7,
    this.invoiceDueDays = 5,
  });

  factory UnskilledPlatformSettings.fromMap(Map<String, dynamic>? data) {
    if (data == null) return const UnskilledPlatformSettings();
    return UnskilledPlatformSettings(
      trialDays: (data['trialDays'] as num?)?.toInt() ?? 3,
      noticeDays: (data['noticeDays'] as num?)?.toInt() ?? 7,
      invoiceDueDays: (data['invoiceDueDays'] as num?)?.toInt() ?? 5,
    );
  }
}

class PlatformSettingsModel {
  final int commissionPercent;
  final int platformFee;
  final int cancelFee;
  final int escrowHoldHours;
  final int categoriesVersion;
  final bool jazzcashEnabled;
  final bool easypaisaEnabled;
  final bool codEnabled;
  final String jazzcashNumber;
  final String jazzcashTitle;
  final String easypaisaNumber;
  final String easypaisaTitle;
  final String supportPhone;
  final String supportEmail;
  final bool supportTicketsEnabled;
  final BusinessPlatformSettings business;
  final UnskilledPlatformSettings unskilled;

  const PlatformSettingsModel({
    this.commissionPercent = 5,
    this.platformFee = 50,
    this.cancelFee = 200,
    this.escrowHoldHours = 24,
    this.categoriesVersion = 1,
    this.jazzcashEnabled = true,
    this.easypaisaEnabled = true,
    this.codEnabled = true,
    this.jazzcashNumber = '',
    this.jazzcashTitle = '',
    this.easypaisaNumber = '',
    this.easypaisaTitle = '',
    this.supportPhone = '',
    this.supportEmail = '',
    this.supportTicketsEnabled = true,
    this.business = const BusinessPlatformSettings(),
    this.unskilled = const UnskilledPlatformSettings(),
  });

  factory PlatformSettingsModel.fromMap(Map<String, dynamic>? data) {
    if (data == null) return const PlatformSettingsModel();
    final payments = data['payments'] is Map
        ? Map<String, dynamic>.from(data['payments'] as Map)
        : <String, dynamic>{};
    final manual = payments['manualAccounts'] is Map
        ? Map<String, dynamic>.from(payments['manualAccounts'] as Map)
        : <String, dynamic>{};
    final jc = manual['jazzcash'] is Map
        ? Map<String, dynamic>.from(manual['jazzcash'] as Map)
        : <String, dynamic>{};
    final ep = manual['easypaisa'] is Map
        ? Map<String, dynamic>.from(manual['easypaisa'] as Map)
        : <String, dynamic>{};
    final general = data['general'] is Map
        ? Map<String, dynamic>.from(data['general'] as Map)
        : <String, dynamic>{};

    return PlatformSettingsModel(
      commissionPercent: (data['commissionPercent'] as num?)?.toInt() ?? 5,
      platformFee: (data['platformFee'] as num?)?.toInt() ?? 50,
      cancelFee: (data['cancelFee'] as num?)?.toInt() ?? 200,
      escrowHoldHours: (data['escrowHoldHours'] as num?)?.toInt() ?? 24,
      categoriesVersion: (data['categoriesVersion'] as num?)?.toInt() ?? 1,
      jazzcashEnabled: payments['jazzcashEnabled'] != false,
      easypaisaEnabled: payments['easypaisaEnabled'] != false,
      codEnabled: payments['codEnabled'] != false,
      jazzcashNumber: (jc['number'] as String?) ?? '',
      jazzcashTitle: (jc['title'] as String?) ?? '',
      easypaisaNumber: (ep['number'] as String?) ?? '',
      easypaisaTitle: (ep['title'] as String?) ?? '',
      supportPhone: (general['supportPhone'] as String?) ?? '',
      supportEmail: (general['supportEmail'] as String?) ?? '',
      supportTicketsEnabled: data['supportTicketsEnabled'] != false,
      business: BusinessPlatformSettings.fromMap(
        data['business'] is Map
            ? Map<String, dynamic>.from(data['business'] as Map)
            : null,
      ),
      unskilled: UnskilledPlatformSettings.fromMap(
        data['unskilled'] is Map
            ? Map<String, dynamic>.from(data['unskilled'] as Map)
            : null,
      ),
    );
  }
}
