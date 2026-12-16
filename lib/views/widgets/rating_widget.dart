import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/viewmodels/home/provider.dart';

import 'package:sahulatgher/theme/app_color.dart';

class RatingStars extends ConsumerWidget {
  const RatingStars({super.key});

  String getRatingText(int rating, bool isUrdu) {
    switch (rating) {
      case 1:
        return isUrdu ? 'بہت برا!' : 'Very Poor!';
      case 2:
        return isUrdu ? 'برا!' : 'Poor!';
      case 3:
        return isUrdu ? 'ٹھیک تھا!' : 'Okay!';
      case 4:
        return isUrdu ? 'بہت اچھا!' : 'Very Good!';
      case 5:
        return isUrdu ? 'شاندار!' : 'Excellent!';
      default:
        return isUrdu ? 'اپنی ریٹنگ منتخب کریں' : 'Select your rating';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rating = ref.watch(reviewProvider);
    final isUrdu = ref.watch(appStringsProvider).isUrdu;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            final isSelected = index < rating;

            return GestureDetector(
              onTap: () {
                ref.read(reviewProvider.notifier).updateRating(index + 1);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Icon(
                  isSelected ? Icons.star : Icons.star_border_rounded,
                  color: isSelected
                      ? AppColors.orange
                      : const Color(0xFFE3E6EA),
                  size: 32,
                ),
              ),
            );
          }),
        ),

        const SizedBox(height: 8),

        Text(
          getRatingText(rating, isUrdu),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.orange,
          ),
        ),
      ],
    );
  }
}

class ReviewHeader extends StatelessWidget {
  const ReviewHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      color: AppColors.navy,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
          ),

          const Expanded(
            child: Text(
              'Rate your experience',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz, color: Colors.white),
            onSelected: (value) {
              if (value == 'close') {
                Navigator.pop(context);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'close', child: Text('Close')),
            ],
          ),
        ],
      ),
    );
  }
}


class ReviewTextField extends ConsumerWidget {
  final TextEditingController controller;

  const ReviewTextField({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = ref.watch(appStringsProvider).isUrdu;
    return TextField(
      controller: controller,
      maxLines: 4,
      maxLength: 500,
      textCapitalization: TextCapitalization.sentences,
      style: const TextStyle(
        fontSize: 13,
        color: AppColors.navy,
      ),
      decoration: InputDecoration(
        hintText: isUrdu
            ? 'اپنا تجربہ لکھیں (اختیاری)...'
            : 'Write about your experience (optional)...',
        hintStyle: const TextStyle(
          fontSize: 12,
          color: Color(0xFF9CA3AF),
        ),
        counterText: '',
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        contentPadding: const EdgeInsets.all(14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: AppColors.green,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}