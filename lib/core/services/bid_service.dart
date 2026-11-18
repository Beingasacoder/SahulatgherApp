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
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) => snap.docs.map(BidModel.fromFirestore).toList());
  }

  Stream<List<BidModel>> workerBids(String workerId) {
    return _col
        .where('workerId', isEqualTo: workerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(BidModel.fromFirestore).toList());
  }

  Future<void> acceptBid(String bidId) async {
    await _col.doc(bidId).update({'status': BidStatus.accepted.name});
  }

  Future<void> rejectBid(String bidId) async {
    await _col.doc(bidId).update({'status': BidStatus.rejected.name});
  }
}
