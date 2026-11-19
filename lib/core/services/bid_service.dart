import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sahulatgher/models/firebase/bid_model.dart';

class BidService {
  final _db = FirebaseFirestore.instance;
  CollectionReference get _col => _db.collection('bids');

  Future<String> submitBid(BidModel bid) async {
    final doc = await _col.add(bid.toFirestore());
    return doc.id;
  }

  Stream<List<BidModel>> bidsForBooking(String bookingId) {
    return _col
        .where('bookingId', isEqualTo: bookingId)
        .snapshots()
        .map((snap) {
          final list = snap.docs.map(BidModel.fromFirestore).toList();
          list.sort((a, b) {
            final aTime = a.createdAt;
            final bTime = b.createdAt;
            if (aTime == null && bTime == null) return 0;
            if (aTime == null) return -1;
            if (bTime == null) return 1;
            return aTime.compareTo(bTime);
          });
          return list;
        });
  }

  Stream<List<BidModel>> workerBids(String workerId) {
    return _col
        .where('workerId', isEqualTo: workerId)
        .snapshots()
        .map((snap) {
          final list = snap.docs.map(BidModel.fromFirestore).toList();
          list.sort((a, b) {
            final aTime = a.createdAt;
            final bTime = b.createdAt;
            if (aTime == null && bTime == null) return 0;
            if (aTime == null) return 1;
            if (bTime == null) return -1;
            return bTime.compareTo(aTime);
          });
          return list;
        });
  }

  Future<void> acceptBid(String bidId) async {
    await _col.doc(bidId).update({'status': BidStatus.accepted.name});
  }

  Future<void> rejectBid(String bidId) async {
    await _col.doc(bidId).update({'status': BidStatus.rejected.name});
  }
}
