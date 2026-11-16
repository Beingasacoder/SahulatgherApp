import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/business%20provider/business%20provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/view/Business%20Screens/jobs_post/job_post.dart';
import 'package:sahulatgher/view/Business%20Screens/profile_managment/Profile%20&%20Settings.dart';
import 'package:sahulatgher/view/Business%20Screens/rejester/dashbord_screen.dart';
import 'package:sahulatgher/view/Business%20Screens/staff/staff.dart';
import 'package:sahulatgher/view/worker%20portion/navtab.dart';

class WorkerMainShell extends ConsumerStatefulWidget {
  final int initialIndex;

  const WorkerMainShell({super.key, this.initialIndex = 0});

  @override
  ConsumerState<WorkerMainShell> createState() => _WorkerMainShellState();
}

class _WorkerMainShellState extends ConsumerState<WorkerMainShell> {
  late int _currentIndex;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();

    _currentIndex = widget.initialIndex.clamp(0, 3).toInt();

    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;

    setState(() {
      _currentIndex = index;
    });

    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    final navItems = ref.watch(workerNavProvider);
    final strings = ref.watch(appStringsProvider);
    final labels = [
      strings.businessDashboard,
      strings.navStaff,
      strings.navPostJob,
      strings.settings,
    ];

    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: [
          BusinessDashboardScreen(),

          StaffManagementScreen(),

          const BulkJobPostScreen(),

          const BusinessProfileSettingsScreen(),
        ],
      ),

      bottomNavigationBar: NavBarContainer(
        children: List.generate(navItems.length, (index) {
          final item = navItems[index];

          return NavTabItem(
            key: ValueKey('business-tab-${item.svgPath}-$index'),
            svgPath: item.svgPath,
            fallbackIcon: item.fallbackIcon,
            label: index < labels.length ? labels[index] : null,
            selected: index == _currentIndex,
            onTap: () => _onTabTapped(index),
          );
        }),
      ),
    );
  }
}
