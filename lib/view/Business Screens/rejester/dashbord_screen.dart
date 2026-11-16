import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sahulatgher/Providers/business%20provider/business%20provider.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/view/widgets/business_widgets/dashbord.dart';

class BusinessDashboardScreen extends ConsumerWidget {

  const BusinessDashboardScreen({super.key,});

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(businessDashboardProvider);

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            BusinessDashboardHeader(
              companyName: dashboard.companyName,
              businessName: dashboard.businessName,
              activeStaff: dashboard.activeStaff,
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
                          _showMessage(
                            context,
                            'Add Staff feature coming soon.',
                          );
                        },
                        onCreatePost: () {
                          _showMessage(
                            context,
                            'Create Post feature coming soon.',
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
