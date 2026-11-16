import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/Home_provider/provider.dart';
import 'package:sahulatgher/view/client/Home_nav/bottom_nav.dart';
import 'package:sahulatgher/view/client/Home_nav/home_secreen.dart';
import 'package:sahulatgher/view/client/booking_nav/booking_nav_secreen.dart';
import 'package:sahulatgher/view/client/chat_nav/home_screen.dart';
import 'package:sahulatgher/view/client/profile_nav/home_profile_secreen.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  static const List<Widget> _tabScreens = [
    HomeScreen(),
    MyBookingsScreen(),
    MessagesScreen(),
    ProfileTabScreen(),
  ];

  void _handleBack() {
    final currentIndex = ref.read(bottomNavProvider);
    if (currentIndex != 0) {
      ref.read(bottomNavProvider.notifier).changeTab(0);
    } else {
      SystemNavigator.pop();
    }
  }

  void _onTabSelected(int index) {
    ref.read(bottomNavProvider.notifier).changeTab(index);
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(bottomNavProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: currentIndex,
          children: _tabScreens,
        ),
        bottomNavigationBar: BottomNavBar(
          currentIndex: currentIndex,
          onTap: _onTabSelected,
        ),
      ),
    );
  }
}
