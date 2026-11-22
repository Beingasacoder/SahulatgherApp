import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/geohash_helper.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/models/firebase/worker_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_bids.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/profile/edit_profile.dart';
import 'package:sahulatgher/theme/app_color.dart';

import 'package:sahulatgher/core/utils/resonsive/utils.dart';

import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/worker_profile/worker_profile.dart';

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

  File? _pickedImage;
  String? _profilePicUrl;
  bool _isUploadingPhoto = false;

  @override
  void initState() {
    super.initState();

    final profile = ref.read(workerProfileEditProvider);
    final worker = ref.read(currentWorkerProfileProvider).value;
    final userProfile = ref.read(currentUserProfileProvider).value;
    final wName = worker?.name.trim();
    final wPhone = worker?.phone.trim();
    final wCity = worker?.city.trim();
    final wArea = worker?.workArea.trim();

    _profilePicUrl = (worker?.profilePicUrl != null && worker!.profilePicUrl!.trim().isNotEmpty)
        ? worker.profilePicUrl!.trim()
        : userProfile?.photoUrl?.trim();

    _nameController = TextEditingController(
      text: (wName != null && wName.isNotEmpty) ? worker!.name : profile.name,
    );
    _phoneController = TextEditingController(
      text:
          (wPhone != null && wPhone.isNotEmpty) ? worker!.phone : profile.phone,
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
  }

  Future<void> _pickAndUploadPhoto() async {
    final picked = await ImagePickerHelper.pickImageWithDialog(context);
    if (picked == null) return;

    final file = File(picked.path);
    setState(() {
      _pickedImage = file;
      _isUploadingPhoto = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final storage = ref.read(storageServiceProvider);
        final uploadedUrl = await storage.uploadProfilePicture(user.uid, file);

        if (mounted) {
          setState(() {
            _profilePicUrl = uploadedUrl;
            _isUploadingPhoto = false;
          });
        }

        // Instantly update both workers and users collections so all profile screens reflect it
        await FirebaseFirestore.instance.collection('workers').doc(user.uid).set({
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
        setState(() {
          _isUploadingPhoto = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to upload photo. Please try again.'),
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

        await ref.read(workerServiceProvider).saveWorkerProfile(
          WorkerModel(
            uid: user.uid,
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            profession: existingWorker?.profession ?? 'Worker',
            skills: existingWorker?.skills ?? ['Electrician'],
            city: newCity,
            workArea: newArea,
            lat: lat,
            lng: lng,
            geohash: geohash,
            location: {
              'lat': lat,
              'lng': lng,
              'geohash': geohash,
            },
            cnic: existingWorker?.cnic ?? '',
            experienceYears: expYears,
            dailyRate: existingWorker?.dailyRate ?? 1500,
            bio: _bioController.text.trim(),
            verificationStatus: existingWorker?.verificationStatus ?? 'pending',
            profilePicUrl: _profilePicUrl ?? existingWorker?.profilePicUrl,
            certificateUrl: existingWorker?.certificateUrl,
            cnicUrl: existingWorker?.cnicUrl,
            availability: existingWorker?.availability,
            isAvailable: existingWorker?.isAvailable ?? true,
          ),
        );

        await ref.read(firestoreServiceProvider).updateUserProfile(
          uid: user.uid,
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          city: newCity,
          photoUrl: _profilePicUrl,
        );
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
                        imageUrl: _profilePicUrl,
                        localImage: _pickedImage,
                        onPickImage: _pickAndUploadPhoto,
                        isUploading: _isUploadingPhoto,
                      ),
                      const SizedBox(height: 20),
                      WorkerProfileTextField(
                        label: strings.isUrdu ? 'پورا نام' : 'Full Name',
                        controller: _nameController,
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
}
