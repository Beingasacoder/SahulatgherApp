import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/bid_repository.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_nav_provider.dart';

enum MyBidFilter { pending, accepted, rejected }

class MyBidsState {
  final MyBidFilter filter;
  final List<Bid> bids;
  final bool isLoading;
  final String? error;
  final int pendingCount;
  final int acceptedCount;
  final int rejectedCount;

  const MyBidsState({
    this.filter = MyBidFilter.pending,
    this.bids = const [],
    this.isLoading = false,
    this.error,
    this.pendingCount = 5,
    this.acceptedCount = 2,
    this.rejectedCount = 1,
  });

  MyBidsState copyWith({
    MyBidFilter? filter,
    List<Bid>? bids,
    bool? isLoading,
    String? error,
    int? pendingCount,
    int? acceptedCount,
    int? rejectedCount,
  }) {
    return MyBidsState(
      filter: filter ?? this.filter,
      bids: bids ?? this.bids,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      pendingCount: pendingCount ?? this.pendingCount,
      acceptedCount: acceptedCount ?? this.acceptedCount,
      rejectedCount: rejectedCount ?? this.rejectedCount,
    );
  }
}

class MyBidsNotifier extends Notifier<MyBidsState> with WidgetsBindingObserver {
  StreamSubscription<List<Bid>>? _subscription;
  bool _isTabVisible = false;
  bool _isAppInForeground = true;
  bool _isDisposed = false;

  @override
  MyBidsState build() {
    _isDisposed = false;
    WidgetsBinding.instance.addObserver(this);

    ref.onDispose(() {
      _isDisposed = true;
      WidgetsBinding.instance.removeObserver(this);
      _cancelSubscription();
    });

    // Check initial tab visibility
    final initialTab = ref.read(workerNavProvider).index;
    _isTabVisible = initialTab == 1;

    // Listen to tab changes without rebuilding the entire notifier
    ref.listen<int>(workerNavProvider.select((nav) => nav.index), (previous, next) {
      final isVisible = next == 1;
      if (isVisible != _isTabVisible) {
        _isTabVisible = isVisible;
        _updateSubscription();
      }
    });

    // If tab is visible initially, schedule subscription after build finishes
    if (_isTabVisible) {
      Future.microtask(() {
        if (!_isDisposed && _isTabVisible && _isAppInForeground) {
          _updateSubscription();
        }
      });
    }

    return MyBidsState(
      bids: _initialMockBids.where((b) => b.status == BidStatus.pending).toList(),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isDisposed) return;
    _isAppInForeground = state == AppLifecycleState.resumed;
    _updateSubscription();
  }

  void setFilter(MyBidFilter newFilter) {
    if (_isDisposed) return;
    if (state.filter == newFilter) return;
    state = state.copyWith(filter: newFilter);
    _updateSubscription();
  }

  List<String> _getStatusesForFilter(MyBidFilter filter) {
    switch (filter) {
      case MyBidFilter.pending:
        return ['pending'];
      case MyBidFilter.accepted:
        return ['accepted'];
      case MyBidFilter.rejected:
        return ['rejected', 'withdrawn'];
    }
  }

  void _updateSubscription() {
    if (_isDisposed) return;
    if (!_isTabVisible || !_isAppInForeground) {
      _cancelSubscription();
      return;
    }

    _startSubscription();
  }

  void _startSubscription() {
    if (_isDisposed) return;
    _cancelSubscription();

    final user = ref.read(firebaseUserProvider).value;
    if (user == null) {
      // Mock / Offline data matching the active filter
      final statuses = _getStatusesForFilter(state.filter);
      final filtered = _initialMockBids.where((b) => statuses.contains(b.status.name)).toList();
      state = state.copyWith(
        bids: filtered,
        isLoading: false,
        error: null,
      );
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    final repo = ref.read(bidRepositoryProvider);
    final statuses = _getStatusesForFilter(state.filter);

    _subscription = repo.watchMyBids(user.uid, statuses).listen(
      (liveBids) {
        if (_isDisposed) return;
        state = state.copyWith(
          bids: liveBids,
          isLoading: false,
          error: null,
          pendingCount: state.filter == MyBidFilter.pending ? liveBids.length : state.pendingCount,
          acceptedCount: state.filter == MyBidFilter.accepted ? liveBids.length : state.acceptedCount,
          rejectedCount: state.filter == MyBidFilter.rejected ? liveBids.length : state.rejectedCount,
        );
      },
      onError: (err) {
        if (_isDisposed) return;
        // If Firestore index is pending or collectionGroup fails, gracefully show mock data
        final fallback = _initialMockBids.where((b) => statuses.contains(b.status.name)).toList();
        state = state.copyWith(
          bids: fallback,
          isLoading: false,
          error: err.toString(),
        );
      },
    );
  }

  void _cancelSubscription() {
    _subscription?.cancel();
    _subscription = null;
  }

  Future<void> refresh() async {
    _startSubscription();
  }

  // 8 realistic mock bids matching the user's design: 5 Pending, 2 Accepted, 1 Rejected
  static final List<Bid> _initialMockBids = [
    // 5 Pending bids
    Bid(
      id: 'mock_bid_1',
      jobId: 'job_101',
      jobTitle: 'Electrical Repair Needed',
      clientName: 'Ahmed Khan',
      price: 3200,
      etaLabel: '2 hours',
      message: '"DHA Phase 5 — available for immediate start"',
      status: BidStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    Bid(
      id: 'mock_bid_2',
      jobId: 'job_102',
      jobTitle: 'Electrical Repair Needed',
      clientName: 'Ahmed Khan',
      price: 1100,
      etaLabel: 'Tomorrow morning',
      message: '"Gulshan area — can visit tomorrow for inspection"',
      status: BidStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(hours: 24)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 20)), // Edited
    ),
    Bid(
      id: 'mock_bid_3',
      jobId: 'job_103',
      jobTitle: 'UPS Battery Installation',
      clientName: 'Muhammad Rashid',
      price: 2500,
      etaLabel: 'Same day',
      message: '"Model Town — tools and genuine parts available"',
      status: BidStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    Bid(
      id: 'mock_bid_4',
      jobId: 'job_104',
      jobTitle: 'Short Circuit & Breaker Fix',
      clientName: 'Tariq Ali',
      price: 4000,
      etaLabel: '1 day',
      message: '"Johar Town — Complete short circuit repair"',
      status: BidStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Bid(
      id: 'mock_bid_5',
      jobId: 'job_105',
      jobTitle: 'Ceiling Fan & Board Wiring',
      clientName: 'Bilal Siddiqui',
      price: 1800,
      etaLabel: 'Same day',
      message: '"Cantt — Same day UPS installation and testing"',
      status: BidStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      updatedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),

    // 2 Accepted bids
    Bid(
      id: 'mock_bid_6',
      jobId: 'job_106',
      jobTitle: 'Commercial AC Wiring',
      clientName: 'Ahmed Khan',
      price: 8500,
      etaLabel: '2 days',
      message: '"Gulberg III — 5 years commercial AC experience"',
      status: BidStatus.accepted,
      bookingId: 'booking_201',
      createdAt: DateTime(2026, 10, 12),
      updatedAt: DateTime(2026, 10, 12),
    ),
    Bid(
      id: 'mock_bid_7',
      jobId: 'job_107',
      jobTitle: 'Main Distribution Box Upgrade',
      clientName: 'Usman Khalid',
      price: 6200,
      etaLabel: '1 day',
      message: '"Wapda Town — High voltage breaker fitting"',
      status: BidStatus.accepted,
      bookingId: 'booking_202',
      createdAt: DateTime(2026, 10, 15),
      updatedAt: DateTime(2026, 10, 15),
    ),

    // 1 Rejected bid
    Bid(
      id: 'mock_bid_8',
      jobId: 'job_108',
      jobTitle: 'Generator Changeover Switch',
      clientName: 'Hamza Karim',
      price: 5500,
      etaLabel: '3 hours',
      message: '"Faisal Town — Industrial generator maintenance"',
      status: BidStatus.rejected,
      createdAt: DateTime(2026, 10, 18),
      updatedAt: DateTime(2026, 10, 18),
    ),
  ];
}

final myBidsProvider = NotifierProvider<MyBidsNotifier, MyBidsState>(
  MyBidsNotifier.new,
);
