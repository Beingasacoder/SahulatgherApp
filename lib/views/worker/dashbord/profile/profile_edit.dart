import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/geohash_helper.dart';
import 'package:sahulatgher/core/utils/household_category_helper.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/suspension_helper.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_bids.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/profile/edit_profile.dart';
import 'package:sahulatgher/theme/app_color.dart';

import 'package:sahulatgher/core/utils/resonsive/utils.dart';

import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/worker_profile/worker_profile.dart';

class _WorkerProfilePhotoUiState {
  final File? pickedImage;
  final String? profilePicUrl;
  final bool isUploadingPhoto;
  final bool isUploadingPortfolio;

  const _WorkerProfilePhotoUiState({
    this.pickedImage,
    this.profilePicUrl,
    this.isUploadingPhoto = false,
    this.isUploadingPortfolio = false,
  });

  _WorkerProfilePhotoUiState copyWith({
    File? pickedImage,
    String? profilePicUrl,
    bool? isUploadingPhoto,
    bool? isUploadingPortfolio,
  }) {
    return _WorkerProfilePhotoUiState(
      pickedImage: pickedImage ?? this.pickedImage,
      profilePicUrl: profilePicUrl ?? this.profilePicUrl,
      isUploadingPhoto: isUploadingPhoto ?? this.isUploadingPhoto,
      isUploadingPortfolio:
          isUploadingPortfolio ?? this.isUploadingPortfolio,
    );
  }
}

class _WorkerProfilePhotoNotifier
    extends AutoDisposeNotifier<_WorkerProfilePhotoUiState> {
  @override
  _WorkerProfilePhotoUiState build() => const _WorkerProfilePhotoUiState();

  void setInitialPic(String? url) => state = state.copyWith(profilePicUrl: url);
  void startUpload(File file) =>
      state = state.copyWith(pickedImage: file, isUploadingPhoto: true);
  void finishUpload(String url) =>
      state = state.copyWith(profilePicUrl: url, isUploadingPhoto: false);
  void stopUpload() => state = state.copyWith(isUploadingPhoto: false);
  void setPortfolioUploading(bool value) =>
      state = state.copyWith(isUploadingPortfolio: value);
}

final _workerProfilePhotoProvider = NotifierProvider.autoDispose<
    _WorkerProfilePhotoNotifier, _WorkerProfilePhotoUiState>(
  _WorkerProfilePhotoNotifier.new,
);

class WorkerProfileEditScreen extends ConsumerStatefulWidget {
  const WorkerProfileEditScreen({super.key});

  @override
  ConsumerState<WorkerProfileEditScreen> createState() =>
      _WorkerProfileEditScreenState();
}

class _WorkerProfileEditScreenState
    extends ConsumerState<WorkerProfileEditScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _experienceController;
  late final TextEditingController _cityController;
  late final TextEditingController _areaController;
  late final TextEditingController _bioController;
  late final TextEditingController _monthlyRateController;

  @override
  void initState() {
    super.initState();

    final profile = ref.read(workerProfileEditProvider);
    final worker = ref.read(currentWorkerProfileProvider).value;
    final userProfile = ref.read(currentUserProfileProvider).value;
    final wName = worker?.name.trim();
    final uName = userProfile?.name?.trim();
    final resolvedInitialName = (wName != null && wName.isNotEmpty)
        ? wName
        : ((uName != null && uName.isNotEmpty) ? uName : profile.name);
    final wPhone = worker?.phone.trim() ?? '';
    final uPhone = userProfile?.phone.trim() ?? '';
    final authPhone =
        FirebaseAuth.instance.currentUser?.phoneNumber?.trim() ?? '';
    final resolvedInitialPhone = wPhone.isNotEmpty
        ? wPhone
        : (uPhone.isNotEmpty ? uPhone : authPhone);
    final wCity = worker?.city.trim();
    final wArea = worker?.workArea.trim();

    final initialPic = (worker?.profilePicUrl != null &&
            worker!.profilePicUrl!.trim().isNotEmpty)
        ? worker.profilePicUrl!.trim()
        : userProfile?.photoUrl?.trim();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && initialPic != null && initialPic.isNotEmpty) {
        ref
            .read(_workerProfilePhotoProvider.notifier)
            .setInitialPic(initialPic);
      }
    });

    _nameController = TextEditingController(
      text: resolvedInitialName,
    );
    _phoneController = TextEditingController(
      text: resolvedInitialPhone,
    );
    _experienceController = TextEditingController(
      text: (worker != null && worker.experienceYears > 0)
          ? '${worker.experienceYears} Years'
          : profile.experience,
    );
    _cityController = TextEditingController(
      text: (wCity != null && wCity.isNotEmpty) ? worker!.city : profile.city,
    );
    _areaController = TextEditingController(
      text: (wArea != null && wArea.isNotEmpty) ? wArea : profile.serviceAreas,
    );
    _bioController = TextEditingController(
      text: worker?.bio ?? profile.bio,
    );
    _monthlyRateController = TextEditingController(
      text: (worker?.monthlyRate != null && worker!.monthlyRate! > 0)
          ? worker.monthlyRate!.toInt().toString()
          : '',
    );
  }

  Future<void> _pickAndUploadPhoto() async {
    final userProfile = ref.read(currentUserProfileProvider).value;
    final worker = ref.read(currentWorkerProfileProvider).value;
    if (isAccountSuspended(
      userStatus: userProfile?.status,
      workerStatus: worker?.status,
    )) {
      final isUrdu = ref.read(appStringsProvider).isUrdu;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isUrdu
                ? 'آپ کا اکاؤنٹ مستقل طور پر معطل ہے۔ آپ تصویر اپلوڈ نہیں کر سکتے۔'
                : 'Your account is permanently suspended. Image upload is disabled.',
          ),
          backgroundColor: const Color(0xFFB91C1C),
        ),
      );
      return;
    }

    final picked = await ImagePickerHelper.pickImageWithDialog(context);
    if (picked == null) return;

    final file = File(picked.path);
    ref.read(_workerProfilePhotoProvider.notifier).startUpload(file);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final storage = ref.read(storageServiceProvider);
        final uploadedUrl = await storage.uploadProfilePicture(user.uid, file);

        if (mounted) {
          ref
              .read(_workerProfilePhotoProvider.notifier)
              .finishUpload(uploadedUrl);
        }

        // Instantly update both workers and users collections so all profile screens reflect it
        await FirebaseFirestore.instance
            .collection('workers')
            .doc(user.uid)
            .set({
          'photoUrl': uploadedUrl,
          'profilePicUrl': uploadedUrl,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'photoUrl': uploadedUrl,
          'profilePicUrl': uploadedUrl,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile photo updated successfully!'),
            backgroundColor: AppColors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error uploading profile picture: $e');
      if (mounted) {
        ref.read(_workerProfilePhotoProvider.notifier).stopUpload();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to upload photo. Please try again.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<void> _pickAndUploadPortfolio() async {
    final userProfile = ref.read(currentUserProfileProvider).value;
    final worker = ref.read(currentWorkerProfileProvider).value;
    final isUrdu = ref.read(appStringsProvider).isUrdu;
    if (isAccountSuspended(
      userStatus: userProfile?.status,
      workerStatus: worker?.status,
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isUrdu
                ? 'آپ کا اکاؤنٹ مستقل طور پر معطل ہے۔ آپ تصویر اپلوڈ نہیں کر سکتے۔'
                : 'Your account is permanently suspended. Image upload is disabled.',
          ),
          backgroundColor: const Color(0xFFB91C1C),
        ),
      );
      return;
    }

    final currentPortfolio = worker?.portfolio ?? [];
    if (currentPortfolio.length >= 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isUrdu
                ? 'زیادہ سے زیادہ 10 پورٹ فولیو تصاویر شامل کی جا سکتی ہیں۔'
                : 'Maximum 10 portfolio photos allowed.',
          ),
          backgroundColor: Colors.orange.shade800,
        ),
      );
      return;
    }

    final picked = await ImagePickerHelper.pickImageWithDialog(context);
    if (picked == null) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    ref.read(_workerProfilePhotoProvider.notifier).setPortfolioUploading(true);
    try {
      final cloudinary = ref.read(cloudinaryServiceProvider);
      final res = await cloudinary.uploadImage(
        File(picked.path),
        folder: 'workers/portfolio',
      );
      final portfolioItem = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'url': res.url,
        'title': isUrdu ? 'کام کا نمونہ' : 'Work Sample',
        'createdAt': DateTime.now().toIso8601String(),
      };
      await FirebaseFirestore.instance.collection('workers').doc(user.uid).set({
        'portfolio': FieldValue.arrayUnion([portfolioItem]),
        'portfolioPhotos': FieldValue.arrayUnion([res.url]),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isUrdu
                ? 'پورٹ فولیو تصویر شامل ہو گئی!'
                : 'Portfolio photo added!',
          ),
          backgroundColor: AppColors.green,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isUrdu
                  ? 'پورٹ فولیو اپلوڈ میں خرابی: $e'
                  : 'Failed to upload portfolio photo.',
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        ref
            .read(_workerProfilePhotoProvider.notifier)
            .setPortfolioUploading(false);
      }
    }
  }

  Future<void> _deletePortfolioItem(Map<String, dynamic> item) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('workers')
          .doc(user.uid)
          .update({
        'portfolio': FieldValue.arrayRemove([item]),
        if (item['url'] != null)
          'portfolioPhotos': FieldValue.arrayRemove([item['url']]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error removing photo: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _experienceController.dispose();
    _cityController.dispose();
    _areaController.dispose();
    _bioController.dispose();
    _monthlyRateController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile(AppStrings strings) async {
    final phoneDigits =
        _phoneController.text.trim().replaceAll(RegExp(r'\D'), '');
    if (phoneDigits.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.validPhoneRequired),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    final updatedProfile = WorkerProfileEditModel(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      experience: _experienceController.text.trim(),
      city: _cityController.text.trim(),
      serviceAreas: _areaController.text.trim(),
      bio: _bioController.text.trim(),
    );

    ref.read(workerProfileEditProvider.notifier).updateProfile(updatedProfile);

    // Save to Firestore
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final existingWorker = ref.read(currentWorkerProfileProvider).value;
        final isApproved = existingWorker?.isVerified == true ||
            existingWorker?.verificationStatus == 'approved' ||
            (existingWorker?.verification != null &&
                existingWorker?.verification!['status'] == 'approved');
        final existingName = existingWorker?.name.trim() ?? '';
        final finalName = (isApproved && existingName.isNotEmpty)
            ? existingName
            : _nameController.text.trim();

        final expYears = int.tryParse(_experienceController.text
                .trim()
                .replaceAll(RegExp(r'\D'), '')) ??
            existingWorker?.experienceYears ??
            1;

        final newCity = _cityController.text.trim();
        final newArea = _areaController.text.trim();

        // Calculate coordinates and geohash with dart_geohash
        final coords = GeohashHelper.getCityCoordinates(newCity, newArea);
        final lat = existingWorker?.lat ?? coords['lat']!;
        final lng = existingWorker?.lng ?? coords['lng']!;
        final geohash = GeohashHelper.encode(lat, lng, precision: 9);

        final batch = FirebaseFirestore.instance.batch();
        final workerRef =
            FirebaseFirestore.instance.collection('workers').doc(user.uid);
        final userRef =
            FirebaseFirestore.instance.collection('users').doc(user.uid);

        batch.set(
          workerRef,
          {
            'fullName': finalName,
            'name': finalName,
            'nameLower': finalName.toLowerCase(),
            'phone': _phoneController.text.trim(),
            'city': newCity,
            'workArea': newArea,
            'workAreas': [newArea],
            'experienceYears': expYears,
            if ((existingWorker?.type == 'unskilled' ||
                    isHouseholdCategory(
                        existingWorker?.primaryCategoryId ?? '')) &&
                _monthlyRateController.text.trim().isNotEmpty)
              'monthlyRate':
                  double.tryParse(_monthlyRateController.text.trim()) ?? 0,
            'about': _bioController.text.trim(),
            'bio': _bioController.text.trim(),
            'lat': lat,
            'lng': lng,
            'geohash': geohash,
            'location': {
              'lat': lat,
              'lng': lng,
              'geohash': geohash,
            },
            if (ref.read(_workerProfilePhotoProvider).profilePicUrl != null &&
                ref
                    .read(_workerProfilePhotoProvider)
                    .profilePicUrl!
                    .isNotEmpty) ...{
              'photoUrl': ref.read(_workerProfilePhotoProvider).profilePicUrl,
              'profilePicUrl':
                  ref.read(_workerProfilePhotoProvider).profilePicUrl,
            },
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );

        batch.set(
          userRef,
          {
            'name': finalName,
            'phone': _phoneController.text.trim(),
            'city': newCity,
            if (ref.read(_workerProfilePhotoProvider).profilePicUrl != null &&
                ref
                    .read(_workerProfilePhotoProvider)
                    .profilePicUrl!
                    .isNotEmpty) ...{
              'photoUrl': ref.read(_workerProfilePhotoProvider).profilePicUrl,
              'profilePicUrl':
                  ref.read(_workerProfilePhotoProvider).profilePicUrl,
            },
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );

        await batch.commit();
      }
    } catch (e) {
      debugPrint('Error updating worker profile: $e');
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(strings.profileUpdatedSuccess),
        backgroundColor: AppColors.green,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final existingWorker = ref.watch(currentWorkerProfileProvider).value;
    final isApproved = existingWorker?.isVerified == true ||
        existingWorker?.verificationStatus == 'approved' ||
        (existingWorker?.verification != null &&
            existingWorker?.verification!['status'] == 'approved');

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            WorkerProfileEditHeader(
              onBack: () => Navigator.maybePop(context),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: Responsive.contentMaxWidth(context),
                  ),
                  child: ListView(
                    padding: EdgeInsets.all(
                      Responsive.horizontalPadding(context),
                    ),
                    children: [
                      WorkerProfileAvatar(
                        imageUrl: ref
                            .watch(_workerProfilePhotoProvider)
                            .profilePicUrl,
                        localImage:
                            ref.watch(_workerProfilePhotoProvider).pickedImage,
                        onPickImage: _pickAndUploadPhoto,
                        isUploading: ref
                            .watch(_workerProfilePhotoProvider)
                            .isUploadingPhoto,
                      ),
                      const SizedBox(height: 20),
                      WorkerProfileTextField(
                        label: strings.isUrdu ? 'پورا نام' : 'Full Name',
                        controller: _nameController,
                        enabled: !isApproved,
                        helperText: isApproved
                            ? (strings.isUrdu
                                ? 'تصدیق شدہ نام تبدیل کرنے کے لیے سپورٹ سے رابطہ کریں۔'
                                : 'Verified name cannot be edited directly. Contact support.')
                            : null,
                      ),
                      const SizedBox(height: 14),
                      WorkerProfileTextField(
                        label: strings.phoneNumber,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 14),
                      WorkerProfileTextField(
                        label: strings.experienceLabel,
                        controller: _experienceController,
                      ),
                      if (existingWorker?.type == 'unskilled' ||
                          isHouseholdCategory(
                              existingWorker?.primaryCategoryId ?? '')) ...[
                        const SizedBox(height: 14),
                        WorkerProfileTextField(
                          label: strings.isUrdu
                              ? 'ماہانہ تنخواہ (روپے)'
                              : 'Monthly Rate (PKR)',
                          controller: _monthlyRateController,
                          keyboardType: TextInputType.number,
                        ),
                      ],
                      const SizedBox(height: 14),
                      WorkerProfileTextField(
                        label: strings.yourCity,
                        controller: _cityController,
                      ),
                      const SizedBox(height: 14),
                      WorkerProfileTextField(
                        label: strings.serviceAreas,
                        controller: _areaController,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 14),
                      WorkerProfileTextField(
                        label: strings.aboutMe,
                        controller: _bioController,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 18),
                      _buildPortfolioSection(
                        isUrdu: strings.isUrdu,
                        portfolio: existingWorker?.portfolio ?? const [],
                        isUploading: ref
                            .watch(_workerProfilePhotoProvider)
                            .isUploadingPortfolio,
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
            WorkerProfileSaveButton(
              onPressed: () => _saveProfile(strings),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPortfolioSection({
    required bool isUrdu,
    required List<Map<String, dynamic>> portfolio,
    required bool isUploading,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isUrdu
                  ? 'کام کا پورٹ فولیو (${portfolio.length}/10)'
                  : 'Work Portfolio (${portfolio.length}/10)',
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
            TextButton.icon(
              onPressed: isUploading ? null : _pickAndUploadPortfolio,
              icon: isUploading
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_photo_alternate_outlined, size: 18),
              label: Text(
                isUrdu ? 'تصویر شامل کریں' : 'Add Photo',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.green,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (portfolio.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              isUrdu
                  ? 'ابھی کوئی پورٹ فولیو تصویر شامل نہیں کی گئی۔ اپنے کام کی تصاویر شامل کریں۔'
                  : 'No portfolio photos added yet. Add photos of your work.',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textGrey,
              ),
            ),
          )
        else
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: portfolio.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (ctx, i) {
                final item = portfolio[i];
                final url =
                    (item['url'] ?? item['imageUrl'] ?? '').toString().trim();
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: url.isNotEmpty
                            ? Image.network(
                                url,
                                width: 92,
                                height: 92,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.broken_image_rounded,
                                  color: Colors.grey,
                                ),
                              )
                            : const Icon(Icons.image_outlined, color: Colors.grey),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _deletePortfolioItem(item),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }
}
