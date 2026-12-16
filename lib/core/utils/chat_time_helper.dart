import 'package:cloud_firestore/cloud_firestore.dart';

class ChatTimeHelper {
  static String formatTime(DateTime dt, {required bool isUrdu}) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inSeconds < 60) {
      return isUrdu ? 'ابھی' : 'Just now';
    } else if (diff.inMinutes < 60) {
      return isUrdu ? '${diff.inMinutes} منٹ پہلے' : '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24 && dt.day == now.day) {
      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final minute = dt.minute.toString().padLeft(2, '0');
      final period = dt.hour >= 12
          ? (isUrdu ? 'دوپہر' : 'PM')
          : (isUrdu ? 'صبح' : 'AM');
      return '$hour:$minute $period';
    } else if (diff.inDays < 2 || (diff.inHours < 48 && dt.day == now.day - 1)) {
      return isUrdu ? 'کل' : 'Yesterday';
    } else if (diff.inDays < 7) {
      return isUrdu ? '${diff.inDays} دن پہلے' : '${diff.inDays}d ago';
    } else {
      return '${dt.day}/${dt.month}/${dt.year}';
    }
  }

  static String formatTimestamp(Timestamp? ts, {required bool isUrdu}) {
    if (ts == null) return isUrdu ? 'ابھی' : 'Just now';
    return formatTime(ts.toDate(), isUrdu: isUrdu);
  }

  static String formatBubbleTime(DateTime dt, {required bool isUrdu}) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12
        ? (isUrdu ? 'دوپہر' : 'PM')
        : (isUrdu ? 'صبح' : 'AM');
    return '$hour:$minute $period';
  }

  static String formatBubbleTimestamp(Timestamp? ts, {required bool isUrdu}) {
    if (ts == null) return isUrdu ? 'ابھی' : 'Just now';
    return formatBubbleTime(ts.toDate(), isUrdu: isUrdu);
  }
}
