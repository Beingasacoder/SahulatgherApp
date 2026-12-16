import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/core/services/category_cache_service.dart';
import 'package:sahulatgher/core/services/platform_settings_service.dart';
import 'package:sahulatgher/core/utils/household_category_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/business/business_jobs.dart';
import 'package:sahulatgher/models/firebase/category_firebase_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';
import 'package:sahulatgher/views/business/jobs_post/meri_posts_sheet.dart';

class _BulkJobPostUiState {
  final bool isPosting;
  final bool isSinglePost;

  const _BulkJobPostUiState({
    this.isPosting = false,
    this.isSinglePost = false,
  });

  _BulkJobPostUiState copyWith({bool? isPosting, bool? isSinglePost}) {
    return _BulkJobPostUiState(
      isPosting: isPosting ?? this.isPosting,
      isSinglePost: isSinglePost ?? this.isSinglePost,
    );
  }
}

class _BulkJobPostUiNotifier extends AutoDisposeNotifier<_BulkJobPostUiState> {
  @override
  _BulkJobPostUiState build() => const _BulkJobPostUiState();

  void setPosting(bool value) => state = state.copyWith(isPosting: value);
  void setSinglePost(bool value) => state = state.copyWith(isSinglePost: value);
}

final _bulkJobPostUiProvider =
    NotifierProvider.autoDispose<_BulkJobPostUiNotifier, _BulkJobPostUiState>(
  _BulkJobPostUiNotifier.new,
);

class BulkJobPostScreen extends ConsumerStatefulWidget {
  const BulkJobPostScreen({super.key});

  @override
  ConsumerState<BulkJobPostScreen> createState() => _BulkJobPostScreenState();
}

class _BulkJobPostScreenState extends ConsumerState<BulkJobPostScreen> {
  Future<void> _publish() async {
    if (ref.read(_bulkJobPostUiProvider).isPosting) return;
    final business = ref.read(currentBusinessModelProvider).value;
    final positions = ref.read(bulkJobProvider);
    final strings = ref.read(appStringsProvider);

    if (business == null || !business.isApproved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'جاب پوسٹ کرنے سے پہلے کمپنی کی تصدیق ضروری ہے۔'
                : 'Company verification must be approved before posting jobs.',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    ref.read(_bulkJobPostUiProvider.notifier).setPosting(true);
    try {
      await ref.read(businessServiceProvider).publishBulkJobPost(
            business: business,
            positions: positions,
          );
      ref.read(bulkJobProvider.notifier).reset();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'جاب پوسٹ کامیابی سے شائع ہو گئی!'
                : 'Bulk job post published successfully!',
          ),
          backgroundColor: AppColors.green,
        ),
      );
      showMeriPostsSheet(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        ref.read(_bulkJobPostUiProvider.notifier).setPosting(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final positions = ref.watch(bulkJobProvider);
    final strings = ref.watch(appStringsProvider);
    final pad = Responsive.horizontalPadding(context);
    final business = ref.watch(currentBusinessModelProvider).value;
    final settings = ref.watch(platformSettingsProvider).value;
    final maxPositions = settings?.business.maxPositionsPerPost ?? 10;
    final categories = ref.watch(mainCategoriesProvider).value ??
        const <CategoryFirebaseModel>[];

    final isVerifiedApproved = business?.isApproved == true;
    final totalWorkers =
        positions.fold<int>(0, (sum, p) => sum + p.workersNeeded);

    final uiState = ref.watch(_bulkJobPostUiProvider);
    final isSinglePost = uiState.isSinglePost;
    final isPosting = uiState.isPosting;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: Navigator.canPop(context)
            ? IconButton(
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        title: Text(
          isSinglePost
              ? (strings.isUrdu ? 'سنگل جاب پوسٹ' : 'Single Job Post')
              : strings.newBulkJobPost,
        ),
        actions: [
          TextButton.icon(
            onPressed: () => showMeriPostsSheet(context),
            icon: const Icon(Icons.list_alt, size: 18, color: AppColors.navy),
            label: Text(
              strings.isUrdu ? 'میری پوسٹس' : 'My Posts',
              style: const TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.contentMaxWidth(context),
          ),
          child: ListView(
            padding: EdgeInsets.fromLTRB(pad, 8, pad, 24),
            children: [
              if (!isVerifiedApproved) ...[
                InkWell(
                  onTap: () {
                    Navigator.of(context, rootNavigator: true)
                        .pushNamed(AppRoutes.businessVerification);
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFDBA74)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified_user_outlined,
                            color: Color(0xFFC2410C), size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            strings.isUrdu
                                ? 'جاب پوسٹ کرنے کے لیے کمپنی کی تصدیق (Approved) ضروری ہے۔ یہاں ٹیپ کریں۔'
                                : 'Verification approval required to publish jobs. Tap to open Verification.',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF9A3412),
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right, size: 18),
                      ],
                    ),
                  ),
                ),
              ],
              // Post Mode Toggle: Single Worker vs Bulk Hiring
              Container(
                padding: const EdgeInsets.all(4),
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          ref
                              .read(_bulkJobPostUiProvider.notifier)
                              .setSinglePost(true);
                          ref
                              .read(bulkJobProvider.notifier)
                              .enforceSingleMode();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSinglePost
                                ? Colors.white
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            strings.isUrdu ? 'سنگل پوسٹ' : 'Single Post',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: isSinglePost
                                  ? AppColors.navy
                                  : AppColors.textGrey,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => ref
                            .read(_bulkJobPostUiProvider.notifier)
                            .setSinglePost(false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: !isSinglePost
                                ? Colors.white
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            strings.isUrdu ? 'بلک پوسٹ' : 'Bulk Post',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: !isSinglePost
                                  ? AppColors.navy
                                  : AppColors.textGrey,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                strings.bulkJobSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: Responsive.fontSize(context, 15),
                    ),
              ),
              const SizedBox(height: 16),
              for (int i = 0;
                  i < (isSinglePost ? 1 : positions.length);
                  i++) ...[
                _PositionCard(
                  index: i + 1,
                  position: positions[i],
                  categories: categories,
                  isSinglePost: isSinglePost,
                  defaultLocation: business != null
                      ? (business.area.isNotEmpty
                          ? '${business.area}, ${business.city}'
                          : business.city)
                      : '',
                ),
                const SizedBox(height: 16),
              ],
              if (!isSinglePost && positions.length < maxPositions)
                OutlinedButton.icon(
                  onPressed: () => ref
                      .read(bulkJobProvider.notifier)
                      .addPosition(maxPositions: maxPositions),
                  icon: const Icon(Icons.add),
                  label: Text(strings.addAnotherPosition),
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size.fromHeight(
                      Responsive.buttonHeight(context),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              // Post Summary
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Roles: ${positions.length}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.navy,
                      ),
                    ),
                    Text(
                      'Total Workers Requested: $totalWorkers',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.green,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed:
                    (isPosting || !isVerifiedApproved) ? null : _publish,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  minimumSize: Size.fromHeight(
                    Responsive.buttonHeight(context),
                  ),
                ),
                child: isPosting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        strings.postJobs,
                        style: const TextStyle(color: Colors.white),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PositionCard extends ConsumerWidget {
  final int index;
  final JobPositionModel position;
  final List<CategoryFirebaseModel> categories;
  final bool isSinglePost;
  final String defaultLocation;

  const _PositionCard({
    required this.index,
    required this.position,
    required this.categories,
    required this.isSinglePost,
    required this.defaultLocation,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(bulkJobProvider.notifier);
    final strings = ref.watch(appStringsProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isSinglePost
                      ? (strings.isUrdu ? 'جاب کی تفصیلات' : 'Job Details')
                      : (strings.isUrdu
                          ? 'اسامی #$index کی تفصیلات'
                          : 'Position #$index Details'),
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context, 18),
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
              ),
              if (!isSinglePost)
                InkWell(
                  onTap: () => notifier.removePosition(position.id),
                  child: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                    size: 22,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          _LabeledField(
            fieldKey: 'title-${position.id}',
            label: strings.positionTitle,
            hint: 'Security Guards',
            initialValue: position.title,
            onChanged: (v) => notifier.updatePosition(position.id, title: v),
          ),
          if (categories.isNotEmpty) ...[
            Text(strings.category, style: _labelStyle(context)),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: DropdownButtonFormField<String>(
                initialValue: categories.any((c) => c.id == position.categoryId)
                    ? position.categoryId
                    : null,
                hint: Text(
                  strings.isUrdu ? 'کیٹگری منتخب کریں' : 'Select Category',
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context, 13.5),
                    color: const Color(0xFF9CA3AF),
                  ),
                ),
                items: categories
                    .map(
                      (c) => DropdownMenuItem<String>(
                        value: c.id,
                        child: Text(
                          c.localizedName(strings.isUrdu),
                          style: TextStyle(
                            fontSize: Responsive.fontSize(context, 14),
                            color: AppColors.navy,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (catId) {
                  if (catId == null) return;
                  final cat = categories.firstWhere((c) => c.id == catId);
                  final isUnskilled = cat.type.toLowerCase() == 'unskilled' ||
                      isHouseholdCategory(cat.nameEn);
                  notifier.updatePosition(
                    position.id,
                    categoryId: cat.id,
                    category: cat.nameEn,
                    workerType: isUnskilled ? 'unskilled' : 'skilled',
                  );
                },
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: AppColors.green,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
          ] else
            _LabeledField(
              fieldKey: 'cat-${position.id}',
              label: strings.category,
              hint: 'Cleaner / Electrician',
              initialValue: position.category,
              onChanged: (v) => notifier.updatePosition(
                position.id,
                category: v,
                categoryId: v.trim().toLowerCase(),
                workerType: isHouseholdCategory(v) ? 'unskilled' : 'skilled',
              ),
            ),
          if (position.categoryId.isNotEmpty) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: position.workerType == 'unskilled'
                    ? const Color(0xFFFFF7ED)
                    : const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: position.workerType == 'unskilled'
                      ? const Color(0xFFFED7AA)
                      : const Color(0xFFA7F3D0),
                ),
              ),
              child: Text(
                position.workerType == 'unskilled'
                    ? (strings.isUrdu
                        ? 'غیر ہنرمند کیٹگری: ایڈمن پینل کے ذریعے ورکر تفویض کیا جائے گا۔'
                        : 'Unskilled Category: Routed to Admin Panel for worker assignment.')
                    : (strings.isUrdu
                        ? 'ہنرمند کیٹگری: ہنرمند ورکر فیڈ میں پوسٹ ہوگی۔'
                        : 'Skilled Category: Posted to Skilled Workers feed.'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: position.workerType == 'unskilled'
                      ? const Color(0xFFC2410C)
                      : const Color(0xFF047857),
                ),
              ),
            ),
          ],
          if (!isSinglePost)
            Row(
              children: [
                Expanded(
                  child:
                      Text(strings.workersNeeded, style: _labelStyle(context)),
                ),
                _CounterButton(
                  icon: Icons.remove,
                  onTap: () => notifier.decrement(position.id),
                ),
                SizedBox(
                  width: 36,
                  child: Text(
                    '${position.workersNeeded}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.fontSize(context, 16),
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                _CounterButton(
                  icon: Icons.add,
                  highlighted: true,
                  onTap: () => notifier.increment(position.id),
                ),
              ],
            ),
          const SizedBox(height: 14),
          _LabeledField(
            fieldKey: 'loc-${position.id}',
            label: strings.location,
            hint: defaultLocation.isNotEmpty
                ? defaultLocation
                : 'DHA Phase 8, Karachi',
            initialValue: position.location,
            onChanged: (v) => notifier.updatePosition(position.id, location: v),
          ),
          _LabeledField(
            fieldKey: 'sal-${position.id}',
            label: strings.monthlySalary,
            hint: '25000',
            initialValue: position.salary,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (v) => notifier.updatePosition(position.id, salary: v),
          ),
          _LabeledField(
            fieldKey: 'desc-${position.id}',
            label: strings.isUrdu
                ? 'تفصیلات اور شرائط'
                : 'Tafseelat & Requirements',
            hint: strings.isUrdu
                ? 'کام کی تفصیلات لکھیں...'
                : 'Shift timing, experience & duties...',
            initialValue: position.description,
            maxLines: 3,
            onChanged: (v) =>
                notifier.updatePosition(position.id, description: v),
          ),
        ],
      ),
    );
  }
}

TextStyle _labelStyle(BuildContext context) => TextStyle(
      fontSize: Responsive.fontSize(context, 14),
      fontWeight: FontWeight.w700,
      color: AppColors.navy,
    );

class _LabeledField extends StatelessWidget {
  final String fieldKey;
  final String label;
  final String hint;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;

  const _LabeledField({
    required this.fieldKey,
    required this.label,
    required this.hint,
    required this.initialValue,
    required this.onChanged,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _labelStyle(context)),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextFormField(
              key: ValueKey(fieldKey),
              initialValue: initialValue,
              onChanged: onChanged,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              maxLines: maxLines,
              style: TextStyle(
                fontSize: Responsive.fontSize(context, 14),
                color: AppColors.navy,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: Responsive.fontSize(context, 13.5),
                  color: const Color(0xFF9CA3AF),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColors.green,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool highlighted;

  const _CounterButton({
    required this.icon,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = highlighted ? AppColors.orange : AppColors.navy;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: highlighted ? AppColors.orangeLight : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: highlighted ? AppColors.orange : AppColors.border,
          ),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}
