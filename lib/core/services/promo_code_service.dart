import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final promoCodeServiceProvider =
    Provider<PromoCodeService>((ref) => PromoCodeService());

class PromoValidationResult {
  final String code;
  final int discount;
  final String message;

  const PromoValidationResult({
    required this.code,
    required this.discount,
    required this.message,
  });
}

class PromoCodeService {
  final FirebaseFirestore _db;
  PromoCodeService([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  static int computeDiscount(Map<String, dynamic> data, int serviceCharge) {
    final type = (data['type'] as String?) ?? 'flat';
    final value = (data['value'] as num?)?.toInt() ?? 0;
    final maxDiscount = (data['maxDiscount'] as num?)?.toInt() ?? 0;

    int discount = type == 'percent'
        ? ((serviceCharge * value) / 100).round()
        : value;

    if (maxDiscount > 0 && discount > maxDiscount) {
      discount = maxDiscount;
    }
    if (discount > serviceCharge) {
      discount = serviceCharge;
    }
    return discount < 0 ? 0 : discount;
  }

  Future<PromoValidationResult> validatePromo(
    String rawCode,
    int serviceCharge,
  ) async {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      throw Exception('Promo code darj karein');
    }

    final doc = await _db.collection('promoCodes').doc(code).get();
    if (!doc.exists) {
      throw Exception('Promo code ghalat hai');
    }
    final data = doc.data()!;
    if (data['active'] != true) {
      throw Exception('Promo code abhi active nahi');
    }
    final expiresAt = data['expiresAt'] as Timestamp?;
    if (expiresAt != null && expiresAt.toDate().isBefore(DateTime.now())) {
      throw Exception('Promo code ki muddat khatam ho gayi');
    }
    final minAmount = (data['minAmount'] as num?)?.toInt() ?? 0;
    if (serviceCharge < minAmount) {
      throw Exception('Kam az kam Rs $minAmount zaroori hai');
    }
    final maxUses = (data['maxUses'] as num?)?.toInt() ?? 0;
    final usedCount = (data['usedCount'] as num?)?.toInt() ?? 0;
    if (maxUses > 0 && usedCount >= maxUses) {
      throw Exception('Promo code ki had poori ho chuki hai');
    }

    final discount = computeDiscount(data, serviceCharge);
    return PromoValidationResult(
      code: code,
      discount: discount,
      message: 'Rs $discount discount lag gaya!',
    );
  }
}
