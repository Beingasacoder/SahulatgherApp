import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/job_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/models/firebase/message_model.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/chat/worker_chat_list.dart';
import 'package:sahulatgher/models/worker/onboarding/bottom_nav/worker_dashbord.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/chat/chat_viewmodel.dart';
import 'package:sahulatgher/core/utils/chat_time_helper.dart';

class WorkerDashboardNotifier extends Notifier<bool> {
  bool? _pendingOnline;

  @override
  bool build() {
    final worker = ref.watch(currentWorkerProfileProvider).value;
    if (_pendingOnline != null) {
      return _pendingOnline!;
    }
    if (worker != null) {
      if (worker.availability != null) {
        if (worker.availability!['online'] is bool) {
          return worker.availability!['online'] as bool;
        }
        if (worker.availability!['isOnline'] is bool) {
          return worker.availability!['isOnline'] as bool;
        }
      }
      return worker.isAvailable;
    }
    return true;
  }

  /// Optimistic update with rollback on error
  Future<void> toggleOnline(bool value) async {
    final previousState = state;
    _pendingOnline = value;
    state = value;
    try {
      final user = ref.read(firebaseUserProvider).value ??
          ref.read(authServiceProvider).currentUser;
      if (user != null) {
        await ref
            .read(workerServiceProvider)
            .toggleOnlineStatus(user.uid, value);
      }
      _pendingOnline = null;
    } catch (e) {
      _pendingOnline = null;
      state = previousState; // Rollback on error
    }
  }
}

final workerOnlineProvider = NotifierProvider<WorkerDashboardNotifier, bool>(
  WorkerDashboardNotifier.new,
);

final workerDashboardProvider = Provider<WorkerDashboardModel>((ref) {
  final worker = ref.watch(currentWorkerProfileProvider).value;
  final user = ref.watch(currentUserProfileProvider).value;
  final strings = ref.watch(appStringsProvider);
  final isUrdu = strings.isUrdu;

  final hour = DateTime.now().hour;
  final greeting = isUrdu
      ? (hour < 12 ? 'صبح بخیر،' : (hour < 17 ? 'سہ پہر بخیر،' : 'شام بخیر،'))
      : (hour < 12
          ? 'Good morning,'
          : (hour < 17 ? 'Good afternoon,' : 'Good evening,'));

  final workerName = worker?.name.trim().isNotEmpty == true
      ? worker!.name
      : (user?.name?.trim().isNotEmpty == true
          ? user!.name!
          : (isUrdu ? 'کاریگر' : 'Worker'));

  final totalEarnings = worker != null && worker.dailyRate > 0
      ? 'Rs ${worker.dailyRate.toInt()}'
      : 'Rs 0';

  final completedJobs = worker != null ? '${worker.totalJobs}' : '0';
  final rating = worker != null && worker.rating > 0
      ? worker.rating.toStringAsFixed(1)
      : '0.0';

  return WorkerDashboardModel(
    greeting: greeting,
    workerName: workerName,
    totalEarnings: totalEarnings,
    completedJobs: completedJobs,
    rating: rating,
  );
});

/// Live Stream of open jobs matching worker preferences
final liveDashboardJobsStreamProvider =
    StreamProvider.autoDispose<List<WorkerDashboardJob>>((ref) {
  final jobService = ref.watch(jobServiceProvider);
  final worker = ref.watch(currentWorkerProfileProvider).value;
  final isUrdu = ref.watch(appStringsProvider).isUrdu;
  return jobService.streamDashboardJobs(
      worker: worker, isUrdu: isUrdu, limit: 20);
});

/// Synchronous view of open jobs for widgets
final workerDashboardJobsProvider = Provider<List<WorkerDashboardJob>>((ref) {
  final asyncJobs = ref.watch(liveDashboardJobsStreamProvider);
  return asyncJobs.maybeWhen(
    data: (jobs) => jobs,
    orElse: () => const [],
  );
});

// Worker Chat List Provider
class WorkerChatListNotifier extends Notifier<List<WorkerChatListModel>> {
  static final Map<String, String> _globalNameCache = {};
  static final Map<String, String> _globalPhotoCache = {};

  static bool _isGenericName(String? name) {
    if (name == null) return true;
    final trimmed = name.trim().toLowerCase();
    return trimmed.isEmpty ||
        trimmed == 'client' ||
        trimmed == 'customer' ||
        trimmed == 'worker' ||
        trimmed == 'user' ||
        trimmed == 'sahulat worker' ||
        trimmed.startsWith('client (') ||
        trimmed.startsWith('customer (') ||
        trimmed.startsWith('worker (') ||
        trimmed.startsWith('user (') ||
        trimmed.startsWith('sahulat worker (');
  }

  @override
  List<WorkerChatListModel> build() {
    final roomsAsync = ref.watch(myChatRoomsProvider);
    final user = ref.watch(firebaseUserProvider).value;
    final myUid = user?.uid ?? '';

    final rooms = roomsAsync.value ?? [];
    final list = rooms.map((room) {
      // 1. Try to find other participant UID from participants list
      String otherUid = room.participants.firstWhere(
        (p) => p != myUid && p.isNotEmpty,
        orElse: () => '',
      );

      // 2. If missing from participants, extract other UID from room.id (e.g. uid1_uid2)
      if (otherUid.isEmpty && room.id.contains('_')) {
        final parts = room.id.split('_');
        otherUid = parts.firstWhere(
          (p) => p != myUid && p.isNotEmpty,
          orElse: () => '',
        );
      }

      // 3. Check participantNames
      String rawName = '';
      if (room.participantNames != null) {
        if (otherUid.isNotEmpty &&
            room.participantNames!.containsKey(otherUid)) {
          rawName = room.participantNames![otherUid]?.trim() ?? '';
        }
        if (_isGenericName(rawName)) {
          for (final entry in room.participantNames!.entries) {
            if (entry.key != myUid && !_isGenericName(entry.value)) {
              rawName = entry.value.trim();
              break;
            }
          }
        }
      }

      final hasValidName = !_isGenericName(rawName);

      // Check cache
      final cachedName =
          otherUid.isNotEmpty ? _globalNameCache[otherUid] : null;
      final bookingCachedName =
          (room.bookingId != null && room.bookingId!.isNotEmpty)
              ? _globalNameCache[room.bookingId!]
              : null;

      final clientName = hasValidName
          ? rawName
          : (cachedName ?? bookingCachedName ?? 'Client');

      final role = room.jobTitle ??
          room.participantRoles?[otherUid] ??
          'Service Request';
      final unread = room.unreadCounts?[myUid] ?? 0;
      final lastMsg = room.lastMessage ?? 'Conversation started';
      final formattedTime =
          ChatTimeHelper.formatTimestamp(room.lastMessageTime, isUrdu: false);
      final formattedUrduTime =
          ChatTimeHelper.formatTimestamp(room.lastMessageTime, isUrdu: true);

      return WorkerChatListModel(
        id: room.id,
        name: clientName,
        otherUserId: otherUid,
        time: formattedTime,
        urduTime: formattedUrduTime,
        message: lastMsg,
        urduMessage: lastMsg,
        unreadCount: unread,
        role: role,
        urduRole: role,
        isOnline: true,
        photoUrl: _globalPhotoCache[otherUid],
      );
    }).toList();

    // Asynchronously resolve real names and photos from users, bookings, or jobs
    for (final room in rooms) {
      String otherUid = room.participants.firstWhere(
        (p) => p != myUid && p.isNotEmpty,
        orElse: () => '',
      );
      if (otherUid.isEmpty && room.id.contains('_')) {
        final parts = room.id.split('_');
        otherUid = parts.firstWhere(
          (p) => p != myUid && p.isNotEmpty,
          orElse: () => '',
        );
      }

      final currentCached = _globalNameCache[otherUid];
      final currentPhoto = _globalPhotoCache[otherUid];
      if (currentCached != null && currentCached.isNotEmpty && currentPhoto != null) {
        continue;
      }

      String rawName = '';
      if (room.participantNames != null && otherUid.isNotEmpty) {
        rawName = room.participantNames![otherUid]?.trim() ?? '';
      }

      if (_isGenericName(rawName) || currentPhoto == null) {
        _resolveClientName(room, otherUid, myUid);
      }
    }

    return list;
  }

  void _resolveClientName(
      ChatRoomModel room, String otherUid, String myUid) async {
    String? resolvedName;
    String? resolvedPhoto;

    // 1. Try fetching from users/{otherUid}
    if (otherUid.isNotEmpty) {
      try {
        final uDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(otherUid)
            .get();
        if (uDoc.exists) {
          final data = uDoc.data();
          final n = (data?['name'] ??
                  data?['fullName'] ??
                  data?['displayName'] ??
                  data?['customerName'])
              ?.toString()
              .trim();
          if (n != null && n.isNotEmpty && !_isGenericName(n)) {
            resolvedName = n;
          }
          final p = (data?['photoUrl'] ??
                  data?['profilePicUrl'] ??
                  data?['avatarUrl'] ??
                  data?['imageUrl'])
              ?.toString()
              .trim();
          if (p != null && p.isNotEmpty) {
            resolvedPhoto = p;
          }
        }
      } catch (_) {}
    }

    if (resolvedPhoto == null && otherUid.isNotEmpty) {
      try {
        final bDoc = await FirebaseFirestore.instance
            .collection('businesses')
            .doc(otherUid)
            .get();
        if (bDoc.exists) {
          final p = (bDoc.data()?['logoUrl'] ?? bDoc.data()?['photoUrl'])
              ?.toString()
              .trim();
          if (p != null && p.isNotEmpty) {
            resolvedPhoto = p;
          }
        }
      } catch (_) {}
    }

    if (resolvedPhoto == null && otherUid.isNotEmpty) {
      try {
        final wDoc = await FirebaseFirestore.instance
            .collection('workers')
            .doc(otherUid)
            .get();
        if (wDoc.exists) {
          final p = (wDoc.data()?['photoUrl'] ?? wDoc.data()?['profilePicUrl'])
              ?.toString()
              .trim();
          if (p != null && p.isNotEmpty) {
            resolvedPhoto = p;
          }
        }
      } catch (_) {}
    }

    // 2. If not found, try fetching from bookings/{bookingId}
    if (resolvedName == null &&
        room.bookingId != null &&
        room.bookingId!.isNotEmpty) {
      try {
        final bDoc = await FirebaseFirestore.instance
            .collection('bookings')
            .doc(room.bookingId)
            .get();
        if (bDoc.exists) {
          final data = bDoc.data();
          final n =
              (data?['customerName'] ?? data?['clientName'] ?? data?['name'])
                  ?.toString()
                  .trim();
          if (n != null && n.isNotEmpty && !_isGenericName(n)) {
            resolvedName = n;
          }
        }
      } catch (_) {}
    }

    // 3. If not found, try checking jobs collection posted by otherUid
    if (resolvedName == null && otherUid.isNotEmpty) {
      try {
        final jobsSnap = await FirebaseFirestore.instance
            .collection('jobs')
            .where('postedBy', isEqualTo: otherUid)
            .limit(1)
            .get();
        if (jobsSnap.docs.isNotEmpty) {
          final data = jobsSnap.docs.first.data();
          final n =
              (data['clientName'] ?? data['customerName'])?.toString().trim();
          if (n != null && n.isNotEmpty && !_isGenericName(n)) {
            resolvedName = n;
          }
        }
      } catch (_) {}
    }

    // 4. Try checking bookings by clientId == otherUid
    if (resolvedName == null && otherUid.isNotEmpty) {
      try {
        final bSnap = await FirebaseFirestore.instance
            .collection('bookings')
            .where('clientId', isEqualTo: otherUid)
            .limit(1)
            .get();
        if (bSnap.docs.isNotEmpty) {
          final data = bSnap.docs.first.data();
          final n =
              (data['customerName'] ?? data['clientName'])?.toString().trim();
          if (n != null && n.isNotEmpty && !_isGenericName(n)) {
            resolvedName = n;
          }
        }
      } catch (_) {}
    }

    if ((resolvedName != null && resolvedName.isNotEmpty) ||
        (resolvedPhoto != null && resolvedPhoto.isNotEmpty)) {
      if (otherUid.isNotEmpty) {
        if (resolvedName != null) _globalNameCache[otherUid] = resolvedName;
        if (resolvedPhoto != null) _globalPhotoCache[otherUid] = resolvedPhoto;
      }
      if (room.bookingId != null && resolvedName != null) {
        _globalNameCache[room.bookingId!] = resolvedName;
      }

      state = state.map((c) {
        if (c.id == room.id ||
            (otherUid.isNotEmpty && c.otherUserId == otherUid)) {
          return c.copyWith(
            name: resolvedName ?? c.name,
            photoUrl: resolvedPhoto ?? c.photoUrl,
          );
        }
        return c;
      }).toList();

      // Persist permanently into Firestore chats document
      final updateData = <String, dynamic>{};
      if (otherUid.isNotEmpty) {
        if (resolvedName != null) {
          updateData['participantNames.$otherUid'] = resolvedName;
        }
        updateData['participants'] = FieldValue.arrayUnion([myUid, otherUid]);
      }
      if (updateData.isNotEmpty) {
        FirebaseFirestore.instance
            .collection('chats')
            .doc(room.id)
            .set(updateData, SetOptions(merge: true))
            .catchError((_) {});
      }
    }
  }

  void removeChat(String id) {
    state = state.where((c) => c.id != id).toList();
  }

  void markAsRead(String id) {
    final user = ref.read(firebaseUserProvider).value;
    if (user != null) {
      ref.read(chatServiceProvider).markChatAsRead(id, user.uid);
    }
  }
}

final workerChatListProvider =
    NotifierProvider<WorkerChatListNotifier, List<WorkerChatListModel>>(
  WorkerChatListNotifier.new,
);

final workerChatSearchProvider = StateProvider<String>((ref) => '');

final filteredWorkerChatsProvider = Provider<List<WorkerChatListModel>>((ref) {
  final chats = ref.watch(workerChatListProvider);
  final search = ref.watch(workerChatSearchProvider).trim().toLowerCase();

  if (search.isEmpty) return chats;

  return chats.where((chat) {
    return chat.name.toLowerCase().contains(search) ||
        chat.message.toLowerCase().contains(search) ||
        chat.role.toLowerCase().contains(search);
  }).toList();
});
