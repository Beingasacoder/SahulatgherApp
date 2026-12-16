import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/routes/app_router.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/contract_invoice_service.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/home/provider.dart';
import 'package:sahulatgher/views/client/home/bottom_nav.dart';
import 'package:sahulatgher/views/client/home/home_secreen.dart';
import 'package:sahulatgher/views/client/booking/booking_nav_secreen.dart';
import 'package:sahulatgher/views/client/chat_nav/home_screen.dart';
import 'package:sahulatgher/views/client/profile/home_profile_secreen.dart';

class _InitializedTabsNotifier extends AutoDisposeNotifier<Set<int>> {
  @override
  Set<int> build() => const {0};

  void addTab(int index) {
    if (!state.contains(index)) {
      state = {...state, index};
    }
  }
}

final _initializedTabsProvider =
    NotifierProvider.autoDispose<_InitializedTabsNotifier, Set<int>>(
  _InitializedTabsNotifier.new,
);

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell>
    with WidgetsBindingObserver {
  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    4,
    (_) => GlobalKey<NavigatorState>(),
  );

  static const List<Widget> _tabRoots = [
    HomeScreen(),
    MyBookingsScreen(),
    MessagesScreen(),
    ProfileTabScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _touchLastSeen();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _touchLastSeen();
    }
  }

  void _touchLastSeen() {
    final user = ref.read(firebaseUserProvider).value;
    if (user != null) {
      ref.read(firestoreServiceProvider).updateLastSeenIfNeeded(user.uid);
      ref
          .read(contractInvoiceServiceProvider)
          .ensureMonthlyInvoicesOnceDaily(user.uid);
    }
  }

  void _handleBack() {
    final currentIndex = ref.read(bottomNavProvider);
    final currentNav = _navigatorKeys[currentIndex].currentState;
    if (currentNav != null && currentNav.canPop()) {
      currentNav.pop();
    } else if (currentIndex != 0) {
      ref.read(bottomNavProvider.notifier).changeTab(0);
    } else {
      SystemNavigator.pop();
    }
  }

  void _onTabSelected(int index) {
    ref.read(_initializedTabsProvider.notifier).addTab(index);
    final currentIndex = ref.read(bottomNavProvider);
    if (index == currentIndex) {
      _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
    } else {
      ref.read(bottomNavProvider.notifier).changeTab(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(bottomNavProvider);
    final initializedTabs = ref.watch(_initializedTabsProvider);

    // Sign out immediately if user status is blocked
    ref.listen(currentUserProfileProvider, (prev, next) async {
      final profile = next.value;
      if (profile != null && profile.status == 'blocked') {
        await ref.read(authServiceProvider).signOut();
        if (!context.mounted) return;
        Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
          AppRoutes.phoneLogin,
          (route) => false,
        );
      }
    });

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
          children: List.generate(_tabRoots.length, (i) {
            if (!initializedTabs.contains(i) && i != currentIndex) {
              return const SizedBox.shrink();
            }
            return Navigator(
              key: _navigatorKeys[i],
              onGenerateRoute: (settings) {
                if (settings.name == '/' || settings.name == null) {
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => _tabRoots[i],
                  );
                }
                return AppRouter.onGenerateRoute(settings);
              },
            );
          }),
        ),
        bottomNavigationBar: BottomNavBar(
          currentIndex: currentIndex,
          onTap: _onTabSelected,
        ),
      ),
    );
  }
}
