import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_router.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/location_native_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/household_category_helper.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/bottom_nav_provider.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_badges_provider.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_nav_provider.dart';
import 'package:sahulatgher/views/worker/dashbord/active_jobs.dart';
import 'package:sahulatgher/views/worker/dashbord/chat/massage_list.dart';
import 'package:sahulatgher/views/worker/dashbord/profile/profile_edit.dart';
import 'package:sahulatgher/views/worker/dashbord/settings/payment.dart';
import 'package:sahulatgher/views/worker/dashbord/settings/seeting.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_big.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_dashbord.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_my_jobs.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_notifecation.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_profile.dart';
import 'package:sahulatgher/views/worker/navtab.dart';
import 'package:sahulatgher/views/worker/verification/worker_verification.dart';

class WorkerMainShell extends ConsumerStatefulWidget {
  final int initialIndex;

  const WorkerMainShell({super.key, this.initialIndex = 0});

  @override
  ConsumerState<WorkerMainShell> createState() => _WorkerMainShellState();
}

class _WorkerMainShellState extends ConsumerState<WorkerMainShell> {
  final List<GlobalKey<NavigatorState>> _tabKeys =
      List.generate(4, (_) => GlobalKey<NavigatorState>());

  @override
  void initState() {
    super.initState();
    ref.read(workerNavProvider).attachKeys(_tabKeys);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialIndex > 0) {
        ref.read(workerNavProvider).select(widget.initialIndex);
      }
      _syncWorkerLiveLocation();
    });
  }

  Future<void> _syncWorkerLiveLocation() async {
    final res = await LocationNativeService.requestLocation();
    if (!mounted) return;
    if (res.granted && res.latitude != null && res.longitude != null) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        try {
          await ref.read(workerServiceProvider).updateWorkerLocation(
                uid: user.uid,
                lat: res.latitude!,
                lng: res.longitude!,
              );
        } catch (_) {}
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('location_completed', true);
          await prefs.setBool('location_completed_${user.uid}', true);
        } catch (_) {}
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = ref.watch(workerNavProvider);
    final navItems = ref.watch(workerNavItemsProvider);
    final strings = ref.watch(appStringsProvider);
    final chatBadge = ref.watch(workerChatBadgeProvider);
    final worker = ref.watch(currentWorkerProfileProvider).value;
    final isUnskilled = worker != null &&
        (worker.type == 'unskilled' ||
            isHouseholdCategory(worker.primaryCategoryId));
    final myBidsBadge =
        isUnskilled ? 0 : ref.watch(workerMyBidsBadgeProvider);

    final labels = [
      strings.navJobs,
      isUnskilled ? (strings.isUrdu ? 'میری جابز' : 'My Jobs') : strings.navBids,
      strings.navChat,
      strings.navProfile,
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // Hardware back button: pop active tab first, then go to Tab 0, then exit app
        if (nav.handleBack()) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: nav.index,
          children: [
            // Tab 0: Jobs (Root: Home Dashboard)
            WorkerTabNavigator(
              navKey: _tabKeys[0],
              root: WorkerDashboardScreen(
                onNavigateToBids: () => nav.select(1),
              ),
              tabIndex: 0,
            ),

            // Tab 1: My Jobs (unskilled) or My Bids (skilled)
            WorkerTabNavigator(
              navKey: _tabKeys[1],
              root: isUnskilled
                  ? const WorkerMyJobsScreen()
                  : const WorkerBidsScreen(showBackButton: false),
              tabIndex: 1,
            ),

            // Tab 2: Chat (Root: Chat List)
            WorkerTabNavigator(
              navKey: _tabKeys[2],
              root: const WorkerMessagesListScreen(),
              tabIndex: 2,
            ),

            // Tab 3: Profile (Root: Worker Earnings & Profile Screen)
            WorkerTabNavigator(
              navKey: _tabKeys[3],
              root: const WorkerEarningsScreen(),
              tabIndex: 3,
            ),
          ],
        ),

        // Bottom Navigation Bar with Badges
        bottomNavigationBar: NavBarContainer(
          children: List.generate(navItems.length, (index) {
            final item = navItems[index];

            int badgeCount = 0;
            if (index == 1 && !isUnskilled) {
              badgeCount = myBidsBadge;
            } else if (index == 2) {
              badgeCount = chatBadge;
            }

            return NavTabItem(
              key: ValueKey('worker-tab-${item.svgPath}-$index'),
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

// Backward compatibility alias for WorkerShell
typedef WorkerShell = WorkerMainShell;

class WorkerTabNavigator extends StatelessWidget {
  final GlobalKey<NavigatorState> navKey;
  final Widget root;
  final int tabIndex;

  const WorkerTabNavigator({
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
        if (settings.name == Navigator.defaultRouteName ||
            settings.name == '/') {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => root,
          );
        }

        // Screens that show the bottom navigation bar and push inside their tab:
        Widget? page;
        switch (settings.name) {
          // Tab 0 (Jobs Tab nested screens):
          case AppRoutes.workerActiveJobs:
            page = const WorkerActiveJobsScreen();
            break;
          case AppRoutes.workerEarnings:
            page = const WorkerEarningsScreen();
            break;
          case AppRoutes.workerNotifications:
            page = const WorkerNotificationsScreen();
            break;

          // Tab 3 (Profile Tab nested screens):
          case AppRoutes.workerProfile:
            page = const WorkerMeraProfileScreen();
            break;
          case AppRoutes.workerSettings:
            page = const WorkerSettingsScreen();
            break;
          case AppRoutes.workerVerification:
            page = const WorkerVerificationStatusScreen();
            break;
          case AppRoutes.workerProfileEdit:
            page = const WorkerProfileEditScreen();
            break;

          // Fallback to AppRouter if another route is requested:
          default:
            return AppRouter.onGenerateRoute(settings);
        }

        return MaterialPageRoute(
          settings: settings,
          builder: (_) => page!,
        );
      },
    );
  }
}
