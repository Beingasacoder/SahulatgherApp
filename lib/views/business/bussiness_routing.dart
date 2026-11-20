import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/views/business/jobs_post/job_post.dart';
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
  late int _currentIndex;

  final List<Widget> _screens = const [
    BusinessDashboardScreen(),
    StaffManagementScreen(),
    BulkJobPostScreen(),
    BusinessProfileSettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 3).toInt();
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final navItems = ref.watch(businessNavProvider);
    final strings = ref.watch(appStringsProvider);
    final labels = [
      strings.dashboard,
      strings.navStaff,
      strings.navJob,
      strings.navProfile,
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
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
