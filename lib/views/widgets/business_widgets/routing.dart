import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/bottom_nav_provider.dart';
import 'package:sahulatgher/views/worker/dashbord/chat/massage_list.dart';
import 'package:sahulatgher/views/worker/dashbord/settings/payment.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_big.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_dashbord.dart';
import 'package:sahulatgher/views/worker/navtab.dart';

class _WorkerShellTabNotifier extends AutoDisposeFamilyNotifier<int, int> {
  @override
  int build(int initialIndex) => initialIndex.clamp(0, 3).toInt();

  void setIndex(int index) => state = index;
}

final _workerShellTabProvider =
    NotifierProvider.autoDispose.family<_WorkerShellTabNotifier, int, int>(
  _WorkerShellTabNotifier.new,
);

class WorkerMainShell extends ConsumerStatefulWidget {
  final int initialIndex;

  const WorkerMainShell({super.key, this.initialIndex = 0});

  @override
  ConsumerState<WorkerMainShell> createState() => _WorkerMainShellState();
}

class _WorkerMainShellState extends ConsumerState<WorkerMainShell> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialIndex.clamp(0, 3).toInt();
    _pageController = PageController(initialPage: initial);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    final current = ref.read(_workerShellTabProvider(widget.initialIndex));
    if (index == current) return;

    ref.read(_workerShellTabProvider(widget.initialIndex).notifier).setIndex(index);

    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    final navItems = ref.watch(workerNavItemsProvider);
    final currentIndex = ref.watch(_workerShellTabProvider(widget.initialIndex));

    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) {
          ref
              .read(_workerShellTabProvider(widget.initialIndex).notifier)
              .setIndex(index);
        },
        children: [
          WorkerDashboardScreen(onNavigateToBids: () => _onTabTapped(1)),

          WorkerBidsScreen(showBackButton: true, onBack: () => _onTabTapped(0)),

          const WorkerMessagesListScreen(),

          const WorkerEarningsScreen(),
        ],
      ),

      bottomNavigationBar: NavBarContainer(
        children: List.generate(navItems.length, (index) {
          final item = navItems[index];

          return NavTabItem(
            key: ValueKey('worker-tab-${item.svgPath}-$index'),
            svgPath: item.svgPath,
            fallbackIcon: item.fallbackIcon,

            selected: index == currentIndex,
            onTap: () => _onTabTapped(index),
          );
        }),
      ),
    );
  }
}
