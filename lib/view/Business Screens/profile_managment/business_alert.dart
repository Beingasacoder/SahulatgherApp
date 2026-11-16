import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/model/business%20modal/business_account_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/business_widgets/Profile%20&%20Settings.dart';

class BusinessAlertsScreen extends ConsumerWidget {
  const BusinessAlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BusinessAccountContainer(
          child: Column(
            children: [
              BusinessAccountHeader(title: strings.notificationsAndAlerts),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  children: [
                    _section(strings.today, BusinessAccountData.todayAlerts, strings),
                    _section(strings.thisWeek, BusinessAccountData.weeklyAlerts, strings),
                    _section(strings.previous, BusinessAccountData.previousAlerts, strings),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String title, List<BusinessAlert> alerts, AppStrings strings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BusinessSectionTitle(title),
        ...alerts.map(
          (alert) => Container(
            margin: const EdgeInsets.only(bottom: 7),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: const Color(0xFFE2E6EA)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: alert.color.withValues(alpha: 0.09),
                  child: Icon(
                    alert.icon,
                    size: 18,
                    color: alert.color,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.isUrdu ? (alert.urduTitle ?? alert.title) : alert.title,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        strings.isUrdu ? (alert.urduDescription ?? alert.description) : alert.description,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.blueGrey,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        strings.isUrdu ? (alert.urduTime ?? alert.time) : alert.time,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}