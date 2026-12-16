import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_router.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/viewmodels/business/business_badges_provider.dart';
import 'package:sahulatgher/viewmodels/business/business_nav_provider.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';
import 'package:sahulatgher/views/business/jobs_post/job_post.dart';
import 'package:sahulatgher/views/business/profile_managment/business_alert.dart';
import 'package:sahulatgher/views/business/profile_managment/business_invoice.dart';
import 'package:sahulatgher/views/business/profile_managment/profile_and_settings.dart';
import 'package:sahulatgher/views/business/rejester/dashbord_screen.dart';
import 'package:sahulatgher/views/business/staff/staff_management.dart';
import 'package:sahulatgher/views/worker/navtab.dart';

class BusinessMainShell extends ConsumerStatefulWidget {
  final int initialIndex;

  const BusinessMainShell({super.key, this.initialIndex = 0});

  @override
  ConsumerState<BusinessMainShell> createState() => _BusinessMainShellState();
}

class _BusinessMainShellState extends ConsumerState<BusinessMainShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialIndex > 0) {
        ref.read(businessShellNavProvider).select(widget.initialIndex);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final nav = ref.watch(businessShellNavProvider);
    final navItems = ref.watch(businessNavProvider);
    final strings = ref.watch(appStringsProvider);
    final jobsBadge = ref.watch(businessJobsBadgeProvider);

    final labels = [
      strings.dashboard,
      strings.navStaff,
      strings.navJob,
      strings.navProfile,
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (nav.handleBack()) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: nav.index,
          children: [
            // Tab 0: Dashboard
            BusinessTabNavigator(
              navKey: nav.keys[0],
              root: const BusinessDashboardScreen(),
              tabIndex: 0,
            ),
            // Tab 1: Staff Management
            BusinessTabNavigator(
              navKey: nav.keys[1],
              root: const StaffManagementScreen(),
              tabIndex: 1,
            ),
            // Tab 2: Bulk Job Post
            BusinessTabNavigator(
              navKey: nav.keys[2],
              root: const BulkJobPostScreen(),
              tabIndex: 2,
            ),
            // Tab 3: Profile & Settings
            BusinessTabNavigator(
              navKey: nav.keys[3],
              root: const BusinessProfileSettingsScreen(),
              tabIndex: 3,
            ),
          ],
        ),
        bottomNavigationBar: NavBarContainer(
          children: List.generate(navItems.length, (index) {
            final item = navItems[index];
            final badgeCount = index == 2 ? jobsBadge : 0;

            return NavTabItem(
              key: ValueKey('business-tab-${item.svgPath}-$index'),
              svgPath: item.svgPath,
              fallbackIcon: item.fallbackIcon,
              label: index < labels.length ? labels[index] : null,
              selected: index == nav.index,
              badgeCount: badgeCount,
              onTap: () => nav.select(index),
            );
          }),
        ),
      ),
    );
  }
}

class BusinessTabNavigator extends StatelessWidget {
  final GlobalKey<NavigatorState> navKey;
  final Widget root;
  final int tabIndex;

  const BusinessTabNavigator({
    super.key,
    required this.navKey,
    required this.root,
    required this.tabIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navKey,
      onGenerateRoute: (settings) {
        if (settings.name == '/' || settings.name == null) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => root,
          );
        }
        // Tab-internal routes (keep bottom navigation bar visible)
        switch (settings.name) {
          case AppRoutes.businessAlerts:
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const BusinessAlertsScreen(),
            );
          case AppRoutes.businessInvoice:
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const BusinessInvoicesScreen(),
            );
          case AppRoutes.businessDashboard:
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const BusinessDashboardScreen(),
            );
          case AppRoutes.businessStaff:
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const StaffManagementScreen(),
            );
          case AppRoutes.businessJobPost:
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const BulkJobPostScreen(),
            );
          case AppRoutes.businessProfile:
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const BusinessProfileSettingsScreen(),
            );
          default:
            return AppRouter.onGenerateRoute(settings);
        }
      },
    );
  }
}
