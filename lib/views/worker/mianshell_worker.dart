import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/bottom_nav_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/views/worker/dashbord/chat/massage_list.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_big.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_dashbord.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_profile.dart';
import 'package:sahulatgher/views/worker/navtab.dart';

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
      strings.navJobs,
      strings.navBids,
      strings.navChat,
      strings.navProfile,
    ];

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _currentIndex != 0) {
          _onTabTapped(0);
        }
      },
      child: Scaffold(
        body: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          children: [
            WorkerDashboardScreen(onNavigateToBids: () => _onTabTapped(1)),
            WorkerBidsScreen(
                showBackButton: true, onBack: () => _onTabTapped(0)),
            const WorkerMessagesListScreen(),
            const WorkerMeraProfileScreen(),
          ],
        ),
        bottomNavigationBar: NavBarContainer(
          children: List.generate(navItems.length, (index) {
            final item = navItems[index];

            return NavTabItem(
              key: ValueKey('worker-tab-${item.svgPath}-$index'),
              svgPath: item.svgPath,
              fallbackIcon: item.fallbackIcon,
              label: index < labels.length ? labels[index] : null,
              selected: index == _currentIndex,
              onTap: () => _onTabTapped(index),
            );
          }),
        ),
      ),
    );
  }
}
