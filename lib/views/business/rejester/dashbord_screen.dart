import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/views/widgets/business_widgets/dashbord.dart';

class BusinessDashboardScreen extends ConsumerWidget {
  const BusinessDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(businessDashboardProvider);
    final strings = ref.watch(appStringsProvider);
    final businessProfile = ref.watch(currentBusinessProfileProvider).value;

    final companyName =
        (businessProfile?['companyName'] as String?)?.trim().isNotEmpty == true
            ? (businessProfile!['companyName'] as String).trim()
            : dashboard.companyName;
    final businessName =
        (businessProfile?['contactPerson'] as String?)?.trim().isNotEmpty == true
            ? (businessProfile!['contactPerson'] as String).trim()
            : ((businessProfile?['businessType'] as String?) ??
                dashboard.businessName);

    final rawStaff = businessProfile?['numberOfEmployees'];
    final activeStaff = rawStaff is int
        ? rawStaff
        : (rawStaff is String ? int.tryParse(rawStaff) ?? dashboard.activeStaff : dashboard.activeStaff);

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            BusinessDashboardHeader(
              companyName: companyName,
              businessName: businessName,
              activeStaff: activeStaff,
              openPosts: dashboard.openPosts,
              monthlySpend: dashboard.monthlySpend,
            ),

            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      14,
                      horizontalPadding,
                      20,
                    ),
                    children: [
                      BusinessStaffChartCard(data: dashboard.staffData),
                      const SizedBox(height: 12),
                      BusinessQuickActions(
                        onAddStaff: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.businessStaff,
                          );
                        },
                        onCreatePost: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.businessJobPost,
                          );
                        },
                      ),
                      const SizedBox(height: 14),

                      // Corporate Job Details Card
                      InkWell(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.businessJobDetails,
                          );
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    strings.isUrdu
                                        ? 'فعال کارپوریٹ پوسٹ'
                                        : 'Active Corporate Job',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_ios,
                                    size: 13,
                                    color: Color(0xFF64748B),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                strings.isUrdu
                                    ? 'آفس کلیننگ — ماہانہ معاہدہ'
                                    : 'Office Cleaning — Monthly Contract',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Text(
                                    'Rs 25,000/month',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF15803D),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    strings.isUrdu
                                        ? '· 2/4 بھرتی شدہ'
                                        : '· 2/4 Filled',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFFEA580C),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Staff & Contracts Quick Card
                      InkWell(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.businessStaffContracts,
                          );
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.badge_outlined,
                                        size: 16,
                                        color: Color(0xFF15803D),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        strings.staffAndContracts,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_ios,
                                    size: 13,
                                    color: Color(0xFF64748B),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                strings.isUrdu
                                    ? 'عملہ کی روزانہ حاضری اور معاہدات'
                                    : 'Staff Attendance & Active Contracts',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFDCFCE7),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      strings.isUrdu ? 'حاضر: 2' : 'Present: 2',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF15803D),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEF3C7),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      strings.isUrdu ? 'لیٹ: 1' : 'Late: 1',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFFD97706),
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    strings.isUrdu
                                        ? '2 فعال معاہدات'
                                        : '2 Active Contracts',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF16365C),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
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
