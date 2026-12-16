import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_bids.dart';

class WorkerSubmitBidHeader extends ConsumerWidget {
  const WorkerSubmitBidHeader({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: AppColors.navy, size: 22),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          Text(
            strings.submitYourBid,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_horiz, color: AppColors.navy, size: 24),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

class WorkerBidJobTag extends ConsumerWidget {
  final String? title;
  final String? estimatedBudget;

  const WorkerBidJobTag({
    super.key,
    this.title,
    this.estimatedBudget,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final displayTitle = (title != null && title!.trim().isNotEmpty)
        ? title!.trim()
        : (isUrdu ? 'مطلوبہ کام' : 'Service Request');
    final budgetText = (estimatedBudget != null && estimatedBudget!.trim().isNotEmpty)
        ? ' • ${isUrdu ? 'کلائنٹ بجٹ: ' : 'Client Budget: '}$estimatedBudget'
        : '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          const Icon(Icons.work_outline, size: 16, color: AppColors.green),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$displayTitle$budgetText',
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF374151),
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class WorkerBidSectionTitle extends StatelessWidget {
  const WorkerBidSectionTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.navy,
      ),
    );
  }
}

class WorkerBidPriceField extends ConsumerWidget {
  const WorkerBidPriceField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.orange, width: 1.5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        keyboardType: TextInputType.number,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.navy,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          isDense: true,
          hintText: strings.isUrdu ? 'مثلاً 5,000' : 'e.g. 5,000',
          hintStyle: const TextStyle(
            color: Color(0xFF9CA3AF),
            fontSize: 14,
            fontWeight: FontWeight.normal,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

class WorkerBidDurationDropdown extends StatelessWidget {
  const WorkerBidDurationDropdown({
    super.key,
    required this.selectedDuration,
    required this.options,
    required this.onChanged,
  });

  final String selectedDuration;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          focusColor: Colors.white,
          value: options.contains(selectedDuration)
              ? selectedDuration
              : (options.isNotEmpty ? options.first : null),
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF6B7280),
          ),
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF374151),
            fontWeight: FontWeight.w500,
          ),
          items: options.map((value) {
            return DropdownMenuItem<String>(value: value, child: Text(value));
          }).toList(),
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ),
    );
  }
}

class WorkerBidMessageField extends ConsumerWidget {
  const WorkerBidMessageField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            onChanged: onChanged,
            minLines: 2,
            maxLines: 4,
            style: const TextStyle(fontSize: 13.5, color: Color(0xFF374151)),
            decoration: InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              isDense: true,
              hintText: strings.writeProposalHint,
              hintStyle: const TextStyle(
                color: Color(0xFF9CA3AF),
                fontSize: 13.5,
              ),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.search_rounded,
              size: 16,
              color: Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dynamic portfolio image gallery with add and remove actions
class WorkerBidPortfolio extends StatelessWidget {
  final List<String> existingUrls;
  final List<File> images;
  final VoidCallback onAddImage;
  final ValueChanged<int> onRemoveImage;
  final ValueChanged<int>? onRemoveExisting;

  const WorkerBidPortfolio({
    super.key,
    this.existingUrls = const [],
    this.images = const [],
    required this.onAddImage,
    required this.onRemoveImage,
    this.onRemoveExisting,
  });

  @override
  Widget build(BuildContext context) {
    final totalCount = existingUrls.length + images.length;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          if (totalCount < 5)
            InkWell(
              onTap: onAddImage,
              borderRadius: BorderRadius.circular(8),
              child: _portfolioItem(
                background: const Color(0xFFFFF7ED),
                border: const Color(0xFFFED7AA),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo_outlined,
                      color: AppColors.orange,
                      size: 24,
                    ),
                  ],
                ),
              ),
            ),
          for (int i = 0; i < existingUrls.length; i++) ...[
            const SizedBox(width: 10),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      existingUrls[i],
                      fit: BoxFit.cover,
                      width: 58,
                      height: 58,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.broken_image_outlined,
                        color: Color(0xFF94A3B8),
                        size: 22,
                      ),
                    ),
                  ),
                ),
                if (onRemoveExisting != null)
                  Positioned(
                    top: -6,
                    right: -6,
                    child: GestureDetector(
                      onTap: () => onRemoveExisting!(i),
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Color(0xFFDC2626),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          for (int i = 0; i < images.length; i++) ...[
            const SizedBox(width: 10),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      images[i],
                      fit: BoxFit.cover,
                      width: 58,
                      height: 58,
                    ),
                  ),
                ),
                Positioned(
                  top: -6,
                  right: -6,
                  child: GestureDetector(
                    onTap: () => onRemoveImage(i),
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Color(0xFFDC2626),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (existingUrls.isEmpty && images.isEmpty) ...[
            const SizedBox(width: 10),
            _portfolioItem(
              background: const Color(0xFFF8FAFC),
              border: const Color(0xFFE2E8F0),
              child: const Icon(
                Icons.image_outlined,
                color: Color(0xFF94A3B8),
                size: 26,
              ),
            ),
            const SizedBox(width: 10),
            _portfolioItem(
              background: const Color(0xFFF8FAFC),
              border: const Color(0xFFE2E8F0),
              child: const Icon(
                Icons.image_outlined,
                color: Color(0xFF94A3B8),
                size: 26,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _portfolioItem({
    required Color background,
    required Color border,
    required Widget child,
  }) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Center(child: child),
    );
  }
}

class WorkerVerifiedProfileBanner extends ConsumerWidget {
  const WorkerVerifiedProfileBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final worker = ref.watch(currentWorkerProfileProvider).value;
    final user = ref.watch(currentUserProfileProvider).value;
    final overallRating = ref.watch(workerOverallRatingProvider);

    final name = worker?.name.trim().isNotEmpty == true
        ? worker!.name
        : (user?.name?.trim().isNotEmpty == true
            ? user!.name!
            : (strings.isUrdu ? 'کاریگر' : 'Worker'));
    final profession = worker?.profession.trim().isNotEmpty == true
        ? worker!.profession
        : (strings.isUrdu ? 'کاریگر' : 'Worker');
    final realRating = overallRating.rating > 0
        ? overallRating.rating
        : (worker?.rating ?? 0.0);
    final rating = realRating.toStringAsFixed(1);
    final jobs = worker?.totalJobs ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFDCFCE7)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            color: AppColors.green,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.isUrdu
                      ? 'بطور $name — $profession'
                      : 'As $name — $profession',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF166534),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  strings.isUrdu
                      ? '★ $rating ریٹنگ | $jobs کام مکمل'
                      : '★ $rating Rating | $jobs Jobs Completed',
                  style: const TextStyle(fontSize: 11.5, color: Color(0xFF15803D)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WorkerSubmitBidButton extends ConsumerWidget {
  const WorkerSubmitBidButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
    this.label,
  });

  final VoidCallback onPressed;
  final bool isLoading;
  final String? label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final buttonText = label ?? strings.submitBid;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.green.withValues(alpha: 0.6),
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                buttonText,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}
