import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
