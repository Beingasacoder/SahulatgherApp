import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/bid_repository.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart';

enum MyBidFilter { pending, accepted, completed, rejected }

class MyBidsState {
  final MyBidFilter filter;
  final List<Bid> bids;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? error;
  final int pendingCount;
  final int acceptedCount;
  final int completedCount;
  final int rejectedCount;

  const MyBidsState({
    this.filter = MyBidFilter.pending,
    this.bids = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.error,
    this.pendingCount = 0,
    this.acceptedCount = 0,
    this.completedCount = 0,
    this.rejectedCount = 0,
  });

  MyBidsState copyWith({
    MyBidFilter? filter,
    List<Bid>? bids,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? error,
    int? pendingCount,
    int? acceptedCount,
    int? completedCount,
    int? rejectedCount,
  }) {
    return MyBidsState(
      filter: filter ?? this.filter,
      bids: bids ?? this.bids,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      error: error,
      pendingCount: pendingCount ?? this.pendingCount,
      acceptedCount: acceptedCount ?? this.acceptedCount,
      completedCount: completedCount ?? this.completedCount,
      rejectedCount: rejectedCount ?? this.rejectedCount,
    );
  }
}

class MyBidsNotifier extends Notifier<MyBidsState> with WidgetsBindingObserver {
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  DocumentSnapshot? _lastDoc;
  List<Bid> _latestRawBids = const [];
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

    ref.listen(firebaseUserProvider, (prev, next) {
      if (next.value != null && !_isDisposed) {
        _startSubscription();
      }
    });

    ref.listen(workerBookingsProvider, (_, __) {
      if (!_isDisposed && _latestRawBids.isNotEmpty) {
        _applyBidsAndBookings(_latestRawBids);
      }
    });

    Future.microtask(() {
      if (!_isDisposed && _isAppInForeground) {
        _startSubscription();
      }
    });

    return const MyBidsState(
      bids: [],
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isDisposed) return;
    _isAppInForeground = state == AppLifecycleState.resumed;
    if (_isAppInForeground) {
      _startSubscription();
    } else {
      _cancelSubscription();
    }
  }

  void setFilter(MyBidFilter newFilter) {
    if (_isDisposed) return;
    if (state.filter == newFilter) return;
    state = state.copyWith(filter: newFilter);
    _lastDoc = null;
    _startSubscription();
  }

  List<String> _getStatusesForFilter(MyBidFilter filter) {
    switch (filter) {
      case MyBidFilter.pending:
        return ['pending', 'withdrawn'];
      case MyBidFilter.accepted:
        return ['accepted', 'hired'];
      case MyBidFilter.completed:
        return ['completed'];
      case MyBidFilter.rejected:
        return ['rejected'];
    }
  }

  void _applyBidsAndBookings(List<Bid> rawBids) {
    final bookings = ref.read(workerBookingsProvider).valueOrNull ?? const [];
    final completedBookingIds = <String>{};
    final completedJobToBookingId = <String, String>{};
    for (final bk in bookings) {
      if (bk.rawStatus == 'completedByWorker' ||
          bk.rawStatus == 'approved' ||
          bk.rawStatus == 'paid') {
        completedBookingIds.add(bk.id);
        final jId = bk.jobId?.trim() ?? '';
        if (jId.isNotEmpty) {
          completedJobToBookingId[jId] = bk.id;
        }
      }
    }

    final normalizedBids = rawBids.map((b) {
      final bId = b.bookingId?.trim() ?? '';
      final jId = b.jobId.trim();
      final matchedByJob = jId.isNotEmpty ? completedJobToBookingId[jId] : null;
      final isCompletedBooking =
          (bId.isNotEmpty && completedBookingIds.contains(bId)) ||
              matchedByJob != null;

      if ((b.status == BidStatus.accepted ||
              b.status == BidStatus.hired ||
              b.status == BidStatus.completed) &&
          isCompletedBooking) {
        return b.copyWith(
          status: BidStatus.completed,
          bookingId: bId.isNotEmpty ? bId : matchedByJob,
        );
      }
      return b;
    }).toList();

    final statuses = _getStatusesForFilter(state.filter);
    final filteredBids = normalizedBids.where((b) {
      final s = b.status.name.toLowerCase();
      return statuses.contains(s);
    }).toList();

    filteredBids.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final pendingCount = normalizedBids
        .where((b) =>
            b.status == BidStatus.pending ||
            b.status == BidStatus.withdrawn ||
            b.status == BidStatus.shortlisted ||
            b.status == BidStatus.interview)
        .length;
    final acceptedCount = normalizedBids
        .where((b) =>
            b.status == BidStatus.accepted || b.status == BidStatus.hired)
        .length;
    final completedCount =
        normalizedBids.where((b) => b.status == BidStatus.completed).length;
    final rejectedCount =
        normalizedBids.where((b) => b.status == BidStatus.rejected).length;

    state = state.copyWith(
      bids: filteredBids,
      isLoading: false,
      hasMore: false,
      pendingCount: pendingCount,
      acceptedCount: acceptedCount,
      completedCount: completedCount,
      rejectedCount: rejectedCount,
      error: null,
    );

    _resolveMissingClientNames(filteredBids);
  }

  void _startSubscription() {
    if (_isDisposed) return;
    _cancelSubscription();

    final user = ref.read(firebaseUserProvider).value;
    if (user == null) {
      state = state.copyWith(
        bids: [],
        isLoading: false,
        error: null,
      );
      return;
    }

    state = state.copyWith(isLoading: state.bids.isEmpty, error: null);

    final repo = ref.read(bidRepositoryProvider);
    final statuses = _getStatusesForFilter(state.filter);

    // Sync legacy bids in background if any
    repo.syncLegacyBids(user.uid);

    _subscription = repo.watchMyBidsSnapshots(user.uid, statuses).listen(
      (snap) {
        if (_isDisposed) return;
        _latestRawBids =
            snap.docs.map((d) => Bid.fromMap(d.id, d.data())).toList();
        _lastDoc = snap.docs.isNotEmpty ? snap.docs.last : null;
        _applyBidsAndBookings(_latestRawBids);
      },
      onError: (err) {
        debugPrint('MyBidsNotifier Stream error: $err');
        if (_isDisposed) return;
        // Do NOT wipe out existing bids if stream encounters an error
        state = state.copyWith(
          isLoading: false,
          error: err.toString(),
        );
      },
    );
  }

  Future<void> loadMore() async {
    if (_isDisposed ||
        state.isLoadingMore ||
        !state.hasMore ||
        _lastDoc == null) return;

    final user = ref.read(firebaseUserProvider).value;
    if (user == null) return;

    state = state.copyWith(isLoadingMore: true);

    try {
      final repo = ref.read(bidRepositoryProvider);
      final statuses = _getStatusesForFilter(state.filter);
      final nextSnap = await repo.loadMoreMyBidsSnapshots(
        user.uid,
        statuses,
        _lastDoc!,
        limit: 20,
      );

      if (_isDisposed) return;

      final newBids =
          nextSnap.docs.map((d) => Bid.fromMap(d.id, d.data())).toList();
      _lastDoc = nextSnap.docs.isNotEmpty ? nextSnap.docs.last : _lastDoc;

      state = state.copyWith(
        bids: [...state.bids, ...newBids],
        isLoadingMore: false,
        hasMore: nextSnap.docs.length >= 20,
      );
    } catch (e) {
      if (!_isDisposed) {
        state = state.copyWith(isLoadingMore: false);
      }
    }
  }

  void _cancelSubscription() {
    _subscription?.cancel();
    _subscription = null;
  }

  void _resolveMissingClientNames(List<Bid> bids) {
    for (final bid in bids) {
      final isGeneric = bid.clientName.isEmpty ||
          bid.clientName.toLowerCase() == 'client' ||
          bid.clientName.toLowerCase() == 'customer';
      final hasClientId = bid.clientId != null && bid.clientId!.isNotEmpty;

      if (isGeneric && hasClientId) {
        FirebaseFirestore.instance
            .collection('users')
            .doc(bid.clientId)
            .get()
            .then((doc) {
          if (_isDisposed || !doc.exists) return;
          final realName = (doc.data()?['name'] ?? doc.data()?['fullName'])
              ?.toString()
              .trim();
          if (realName != null && realName.isNotEmpty) {
            state = state.copyWith(
              bids: state.bids
                  .map((b) =>
                      b.id == bid.id ? b.copyWith(clientName: realName) : b)
                  .toList(),
            );
            final user = ref.read(firebaseUserProvider).value;
            if (user != null) {
              FirebaseFirestore.instance
                  .collection('workers')
                  .doc(user.uid)
                  .collection('bids')
                  .doc(bid.jobId.isNotEmpty ? bid.jobId : bid.id)
                  .update({'clientName': realName}).catchError((_) {});
            }
          }
        }).catchError((_) {});
      }
    }
  }

  Future<void> refresh() async {
    _lastDoc = null;
    _startSubscription();
  }
}

final myBidsProvider = NotifierProvider<MyBidsNotifier, MyBidsState>(
  () => MyBidsNotifier(),
);
