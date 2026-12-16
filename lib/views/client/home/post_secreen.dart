import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/viewmodels/home/provider.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/address_service.dart';
import 'package:sahulatgher/core/services/category_cache_service.dart';
import 'package:sahulatgher/core/services/job_service.dart';
import 'package:sahulatgher/core/services/location_native_service.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:sahulatgher/core/utils/geohash_helper.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/booking/job_detail_provider.dart';
import 'package:sahulatgher/views/widgets/post_widget.dart';

class _JobPostUiState {
  final List<File> photos;
  final bool isPosting;

  const _JobPostUiState({
    this.photos = const [],
    this.isPosting = false,
  });
}

class _JobPostUiNotifier extends AutoDisposeNotifier<_JobPostUiState> {
  static const int maxPhotos = 6;

  @override
  _JobPostUiState build() => const _JobPostUiState();

  void addPhoto(File file) {
    if (state.photos.length >= maxPhotos) return;
    state = _JobPostUiState(
      photos: [...state.photos, file],
      isPosting: state.isPosting,
    );
  }

  void replacePhotoAt(int index, File file) {
    if (index < 0 || index >= state.photos.length) return;
    final next = [...state.photos];
    next[index] = file;
    state = _JobPostUiState(
      photos: next,
      isPosting: state.isPosting,
    );
  }

  void removePhotoAt(int index) {
    if (index < 0 || index >= state.photos.length) return;
    final next = [...state.photos]..removeAt(index);
    state = _JobPostUiState(
      photos: next,
      isPosting: state.isPosting,
    );
  }

  void setPosting(bool value) => state = _JobPostUiState(
        photos: state.photos,
        isPosting: value,
      );
}

final _jobPostUiProvider =
    NotifierProvider.autoDispose<_JobPostUiNotifier, _JobPostUiState>(
  _JobPostUiNotifier.new,
);

class JobPostScreen extends ConsumerStatefulWidget {
  const JobPostScreen({super.key});

  @override
  ConsumerState<JobPostScreen> createState() => _JobPostScreenState();
}

class _JobPostScreenState extends ConsumerState<JobPostScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _budgetController;

  @override
  void initState() {
    super.initState();
    final job = ref.read(jobPostProvider);
    _titleController = TextEditingController(text: job.title);
    _descController = TextEditingController(text: job.description);
    _budgetController = TextEditingController(text: job.budget);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final job = ref.watch(jobPostProvider);
    final notifier = ref.read(jobPostProvider.notifier);
    final strings = ref.watch(appStringsProvider);
    final uiState = ref.watch(_jobPostUiProvider);

    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          strings.postJob,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_horiz, color: Colors.white),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category Dropdown
                        JobSectionTitle(
                          title: strings.isUrdu ? 'سروس کی کیٹیگری' : 'Service Category',
                        ),

                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Consumer(
                            builder: (context, ref, _) {
                              final liveCats =
                                  ref.watch(mainCategoriesProvider).value ??
                                      const [];
                              final categoryNames = liveCats
                                  .where((c) =>
                                      c.type.toLowerCase().trim() == 'skilled')
                                  .map((c) => c.nameEn.trim().isNotEmpty
                                      ? c.nameEn.trim()
                                      : c.id)
                                  .toList();
                              final selectedVal =
                                  categoryNames.contains(job.category)
                                      ? job.category
                                      : null;
                              return DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: selectedVal,
                                  hint: Text(
                                    strings.isUrdu
                                        ? 'کیٹیگری منتخب کریں'
                                        : 'Select Category',
                                  ),
                                  isExpanded: true,
                                  items: categoryNames
                                      .map(
                                        (category) => DropdownMenuItem(
                                          value: category,
                                          child: Text(category),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      notifier.selectCategory(value);
                                    }
                                  },
                                ),
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Title
                        JobSectionTitle(
                          title: strings.isUrdu ? 'جاب کا عنوان' : 'Job Title',
                        ),

                        TextField(
                          controller: _titleController,
                          onChanged: notifier.updateTitle,
                          decoration: InputDecoration(
                            hintText: strings.isUrdu
                                ? 'مثلاً گھر کی وائرنگ کی مرمت'
                                : 'e.g. Need home electrical wiring repair',
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Description
                        JobSectionTitle(
                          title: strings.isUrdu ? 'کام کی تفصیل' : 'Job Description',
                        ),

                        TextField(
                          controller: _descController,
                          onChanged: notifier.updateDescription,
                          minLines: 4,
                          maxLines: 5,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText: strings.isUrdu
                                ? 'مطلوبہ کام کی تفصیل درج کریں...'
                                : 'Describe the work you need...',
                            alignLabelWithHint: true,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Estimated Budget
                        JobSectionTitle(
                          title: strings.isUrdu ? 'تخمینہ شدہ بجٹ (روپے)' : 'Estimated Budget (PKR)',
                        ),

                        TextField(
                          controller: _budgetController,
                          onChanged: notifier.updateBudget,
                          keyboardType: TextInputType.text,
                          decoration: InputDecoration(
                            hintText: strings.isUrdu
                                ? 'مثلاً 1,500 یا قابلِ گفت و شنید'
                                : 'e.g. 1500 or Negotiable',
                            prefixIcon: const Icon(
                              Icons.payments_outlined,
                              color: AppColors.green,
                              size: 20,
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        Builder(
                          builder: (context) {
                            const feePercent = 5;
                            final raw = (job.budget.isNotEmpty
                                    ? job.budget
                                    : _budgetController.text)
                                .trim()
                                .replaceAll(',', '');
                            final enteredBudget = int.tryParse(raw);
                            final hasNumericBudget =
                                enteredBudget != null && enteredBudget > 0;
                            final feeAmount = hasNumericBudget
                                ? ((enteredBudget * feePercent) / 100).round()
                                : 0;
                            final totalWithFee = hasNumericBudget
                                ? enteredBudget + feeAmount
                                : 0;

                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F9FF),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFFBAE6FD),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    size: 16,
                                    color: Color(0xFF0284C7),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      hasNumericBudget
                                          ? (strings.isUrdu
                                              ? 'نوٹ: پلیٹ فارم فیس ($feePercent%): Rs $feeAmount • کل تخمینہ: Rs $totalWithFee'
                                              : 'Note: Platform fee ($feePercent%): Rs $feeAmount • Estimated total: Rs $totalWithFee')
                                          : (strings.isUrdu
                                              ? 'نوٹ: طے شدہ رقم پر $feePercent% پلیٹ فارم فیس لاگو ہوگی۔'
                                              : 'Note: A $feePercent% platform fee applies on the agreed job amount.'),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF0369A1),
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 24),

                        // Photos (up to 6)
                        JobSectionTitle(
                          title: strings.isUrdu
                              ? 'تصاویر (اختیاری - زیادہ سے زیادہ ${_JobPostUiNotifier.maxPhotos})'
                              : 'Photos (Optional - up to ${_JobPostUiNotifier.maxPhotos})',
                          muted: true,
                        ),

                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: uiState.photos.length <
                                  _JobPostUiNotifier.maxPhotos
                              ? uiState.photos.length + 1
                              : uiState.photos.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.35,
                          ),
                          itemBuilder: (ctx, i) {
                            if (i < uiState.photos.length) {
                              return JobPhotoBox(
                                imageFile: uiState.photos[i],
                                onTap: () async {
                                  final file =
                                      await ImagePickerHelper.pickImageWithDialog(
                                    context,
                                  );
                                  if (file != null) {
                                    ref
                                        .read(_jobPostUiProvider.notifier)
                                        .replacePhotoAt(i, file);
                                  }
                                },
                                onRemove: () {
                                  ref
                                      .read(_jobPostUiProvider.notifier)
                                      .removePhotoAt(i);
                                },
                              );
                            }
                            return JobPhotoBox(
                              imageFile: null,
                              onTap: () async {
                                final file =
                                    await ImagePickerHelper.pickImageWithDialog(
                                  context,
                                );
                                if (file != null) {
                                  ref
                                      .read(_jobPostUiProvider.notifier)
                                      .addPhoto(file);
                                }
                              },
                              onRemove: () {},
                            );
                          },
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                // Fixed Submit Button
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    hPad,
                    10,
                    hPad,
                    10,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(
                        color: AppColors.border,
                      ),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      height: Responsive.buttonHeight(context),
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: uiState.isPosting
                            ? null
                            : () async {
                          final jobData = ref.read(jobPostProvider);
                          final clientProfile =
                              ref.read(currentUserProfileProvider).value;
                          final user = ref.read(firebaseUserProvider).value;
                          final defaultAddr = ref.read(defaultAddressProvider);

                          if (user == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  strings.isUrdu
                                      ? 'برائے مہربانی پہلے لاگ ان کریں۔'
                                      : 'Please sign in first.',
                                ),
                              ),
                            );
                            return;
                          }

                          final titleText = _titleController.text.trim();
                          final descText = _descController.text.trim();
                          if (jobData.category.trim().isEmpty ||
                              titleText.isEmpty ||
                              descText.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  strings.isUrdu
                                      ? 'برائے مہربانی تمام ضروری خانے (کیٹیگری، عنوان، تفصیل) پُر کریں۔'
                                      : 'Please fill all required fields (Category, Title, Description).',
                                ),
                                backgroundColor: Colors.red.shade700,
                              ),
                            );
                            return;
                          }

                          ref.read(_jobPostUiProvider.notifier).setPosting(true);
                          try {
                            String resolvedClientName = (clientProfile?.name != null &&
                                    clientProfile!.name!.trim().isNotEmpty)
                                ? clientProfile.name!.trim()
                                : (user.displayName != null &&
                                        user.displayName!.trim().isNotEmpty)
                                    ? user.displayName!.trim()
                                    : '';

                            if (resolvedClientName.isEmpty) {
                              try {
                                final uDoc = await FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(user.uid)
                                    .get();
                                if (uDoc.exists) {
                                  final n = (uDoc.data()?['name'] ??
                                          uDoc.data()?['fullName'])
                                      ?.toString()
                                      .trim();
                                  if (n != null && n.isNotEmpty) {
                                    resolvedClientName = n;
                                  }
                                }
                              } catch (_) {}
                            }

                            if (resolvedClientName.isEmpty) {
                              resolvedClientName = 'Client';
                            }

                            final resolvedLocation = defaultAddr != null
                                ? [defaultAddr.line, defaultAddr.area, defaultAddr.city]
                                    .where((p) => p.trim().isNotEmpty)
                                    .join(', ')
                                : (clientProfile?.city?.trim().isNotEmpty == true
                                    ? clientProfile!.city!.trim()
                                    : 'Lahore, Pakistan');

                            final uploadedPhotos = <String>[];
                            final cloudinary = ref.read(cloudinaryServiceProvider);
                            for (final photoFile
                                in ref.read(_jobPostUiProvider).photos) {
                              final res = await cloudinary.uploadImage(
                                photoFile,
                                folder: 'jobs/photos',
                              );
                              uploadedPhotos.add(res.url);
                            }

                            final rawBudget = _budgetController.text.trim();
                            final finalBudget = rawBudget.isNotEmpty
                                ? rawBudget
                                : (jobData.budget.trim().isNotEmpty
                                    ? jobData.budget.trim()
                                    : 'Payment not provided');

                            final defaultAddress = ref.read(defaultAddressProvider);
                            double? jobLat = defaultAddress?.lat;
                            double? jobLng = defaultAddress?.lng;
                            String? jobGeohash = defaultAddress?.geohash;
                            if (jobLat == null ||
                                jobLng == null ||
                                jobLat == 0 ||
                                jobLng == 0) {
                              final gps =
                                  await LocationNativeService.requestLocation();
                              if (gps.granted &&
                                  gps.latitude != null &&
                                  gps.longitude != null) {
                                jobLat = gps.latitude;
                                jobLng = gps.longitude;
                                jobGeohash =
                                    GeohashHelper.encode(jobLat!, jobLng!);
                              }
                            }

                            final createdJobId =
                                await ref.read(jobServiceProvider).createJob(
                                      clientId: user.uid,
                                      clientName: resolvedClientName,
                                      category: jobData.category.isNotEmpty
                                          ? jobData.category
                                          : 'General Service',
                                      title: _titleController.text
                                              .trim()
                                              .isNotEmpty
                                          ? _titleController.text.trim()
                                          : (jobData.title.isNotEmpty
                                              ? jobData.title
                                              : 'Required Service'),
                                      description: _descController.text
                                              .trim()
                                              .isNotEmpty
                                          ? _descController.text.trim()
                                          : (jobData.description.isNotEmpty
                                              ? jobData.description
                                              : 'Job posted from app'),
                                      budget: finalBudget,
                                      location: resolvedLocation,
                                      lat: jobLat,
                                      lng: jobLng,
                                      geohash: jobGeohash,
                                      photos: uploadedPhotos,
                                    );

                            ref.read(jobDetailsProvider.notifier).updateFromPost(
                                  category: jobData.category.isNotEmpty
                                      ? jobData.category
                                      : 'General Service',
                                  title: _titleController.text.trim().isNotEmpty
                                      ? _titleController.text.trim()
                                      : jobData.title,
                                  description: _descController.text.trim().isNotEmpty
                                      ? _descController.text.trim()
                                      : jobData.description,
                                  budget: finalBudget,
                                  location: resolvedLocation,
                                );

                            _titleController.clear();
                            _descController.clear();
                            _budgetController.clear();
                            ref.read(jobPostProvider.notifier).resetForm();

                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  strings.isUrdu
                                      ? 'جاب کامیابی سے پوسٹ ہو گئی!'
                                      : 'Job posted successfully!',
                                ),
                                backgroundColor: AppColors.green,
                              ),
                            );

                            Navigator.of(context, rootNavigator: true)
                                .pushReplacementNamed(
                              AppRoutes.clientJobDetail,
                              arguments: createdJobId,
                            );
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Failed to post job: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          } finally {
                            if (mounted) {
                              ref
                                  .read(_jobPostUiProvider.notifier)
                                  .setPosting(false);
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: uiState.isPosting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'Post Job',
                                style: TextStyle(
                                  fontSize: Responsive.fontSize(context, 15),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
