import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/home/provider.dart';

import 'package:sahulatgher/theme/app_color.dart';

class RatingStars extends ConsumerWidget {
  const RatingStars({super.key});

  String getRatingText(int rating) {
    switch (rating) {
      case 1:
        return 'Bohat bura!';
      case 2:
        return 'Bura!';
      case 3:
        return 'Theek tha!';
      case 4:
        return 'Bohat acha!';
      case 5:
        return 'Excellent!';
      default:
        return 'Apni rating select karein';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rating = ref.watch(reviewProvider);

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
          getRatingText(rating),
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


class ReviewTextField extends StatelessWidget {
  final TextEditingController controller;

  const ReviewTextField({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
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
        hintText: 'Apni tajurba likhein (optional)...',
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