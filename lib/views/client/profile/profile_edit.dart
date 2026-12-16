import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/profile/profile_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/address_service.dart';
import 'package:sahulatgher/core/services/firestore_service.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/core/utils/suspension_helper.dart';
import 'package:sahulatgher/models/profile/profile_edit.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/profile_nav_widget/profile_edit.dart';

class _ClientProfileUiState {
  final File? profileImage;
  final String? existingProfilePicUrl;
  final bool isExistingProfile;
  final bool isLoading;

  const _ClientProfileUiState({
    this.profileImage,
    this.existingProfilePicUrl,
    this.isExistingProfile = false,
    this.isLoading = false,
  });

  _ClientProfileUiState copyWith({
    File? profileImage,
    String? existingProfilePicUrl,
    bool? isExistingProfile,
    bool? isLoading,
  }) {
    return _ClientProfileUiState(
      profileImage: profileImage ?? this.profileImage,
      existingProfilePicUrl:
          existingProfilePicUrl ?? this.existingProfilePicUrl,
      isExistingProfile: isExistingProfile ?? this.isExistingProfile,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class _ClientProfileNotifier extends AutoDisposeNotifier<_ClientProfileUiState> {
  @override
  _ClientProfileUiState build() => const _ClientProfileUiState();

  void setLoaded({required bool isExisting, String? picUrl}) =>
      state = state.copyWith(
        isExistingProfile: isExisting,
        existingProfilePicUrl: picUrl,
      );

  void setProfileImage(File? file) =>
      state = state.copyWith(profileImage: file);
  void setLoading(bool value) => state = state.copyWith(isLoading: value);
}

final _clientProfileUiProvider = NotifierProvider.autoDispose<
    _ClientProfileNotifier, _ClientProfileUiState>(
  _ClientProfileNotifier.new,
);

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final user = ref.read(authServiceProvider).currentUser;
      if (user != null) {
        if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) {
          _phoneController.text = user.phoneNumber!;
        }

        // Load existing Firestore profile if available
        try {
          final doc =
              await ref.read(firestoreServiceProvider).getUser(user.uid);
          if (doc != null && mounted) {
            final name = doc['name'] as String?;
            final email = doc['email'] as String?;
            final phone = doc['phone'] as String?;
            final city = doc['city'] as String?;
            final pic = (doc['photoUrl'] as String?) ??
                (doc['profilePicUrl'] as String?);

            if (name != null && name.trim().isNotEmpty) {
              _nameController.text = name;
              if (email != null) _emailController.text = email;
              if (phone != null && phone.isNotEmpty) {
                _phoneController.text = phone;
              }
              ref.read(_clientProfileUiProvider.notifier).setLoaded(
                    isExisting: true,
                    picUrl: pic,
                  );
              if (city != null && profileCities.contains(city)) {
                ref.read(selectedCityProvider.notifier).changeCity(city);
              }
            }
          }
        } catch (e) {
          debugPrint('Error loading existing profile: $e');
        }
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    ref.read(_clientProfileUiProvider.notifier).setLoading(true);

    try {
      final user = ref.read(authServiceProvider).currentUser;
      if (user == null) {
        throw Exception('User is not logged in');
      }

      final uiState = ref.read(_clientProfileUiProvider);
      String? profilePicUrl = uiState.existingProfilePicUrl;
      if (uiState.profileImage != null) {
        final uploadRes = await ref
            .read(cloudinaryServiceProvider)
            .uploadImage(uiState.profileImage!, folder: 'users/profile');
        profilePicUrl = uploadRes.url;
      }

      final firestoreService = FirestoreService();
      await firestoreService.updateUserProfile(
        uid: user.uid,
        name: _nameController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        phone: _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : (user.phoneNumber ?? ''),
        city: ref.read(selectedCityProvider),
        profilePicUrl: profilePicUrl,
      );

      if (!mounted) return;

      if (ref.read(_clientProfileUiProvider).isExistingProfile &&
          Navigator.canPop(context)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ref.read(appStringsProvider).isUrdu
                  ? 'پروفائل کامیابی سے محفوظ ہو گئی!'
                  : 'Profile updated successfully!',
            ),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        if (!mounted) return;
        Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
          AppRoutes.clientMainShell,
          (route) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving profile: $e'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        ref.read(_clientProfileUiProvider.notifier).setLoading(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedCity = ref.watch(selectedCityProvider);
    final strings = ref.watch(appStringsProvider);
    final uiState = ref.watch(_clientProfileUiProvider);
    final isExistingProfile = uiState.isExistingProfile;

    final title =
        isExistingProfile ? strings.editProfile : strings.createProfile;
    final buttonLabel =
        isExistingProfile ? strings.saveProfile : strings.createProfile;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: Responsive.fontSize(context, 18),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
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
                    padding: EdgeInsets.fromLTRB(
                      Responsive.wp(context, 6),
                      Responsive.wp(context, 7),
                      Responsive.wp(context, 6),
                      16,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ProfileSetupAvatar(
                            imageFile: uiState.profileImage,
                            networkImageUrl: uiState.existingProfilePicUrl,
                            onTap: () async {
                              final userProfile =
                                  ref.read(currentUserProfileProvider).value;
                              if (isAccountSuspended(
                                  userStatus: userProfile?.status)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      strings.isUrdu
                                          ? 'آپ کا اکاؤنٹ مستقل طور پر معطل ہے۔ آپ تصویر اپلوڈ نہیں کر سکتے۔'
                                          : 'Your account is permanently suspended. Image upload is disabled.',
                                    ),
                                    backgroundColor: const Color(0xFFB91C1C),
                                  ),
                                );
                                return;
                              }
                              final file =
                                  await ImagePickerHelper.pickImageWithDialog(
                                      context);
                              if (file != null) {
                                ref
                                    .read(_clientProfileUiProvider.notifier)
                                    .setProfileImage(file);
                              }
                            },
                          ),
                          const SizedBox(height: 28),
                          ProfileTextField(
                            label: strings.fullName,
                            controller: _nameController,
                            isRequired: true,
                          ),
                          const SizedBox(height: 22),
                          ProfileTextField(
                            label: strings.emailAddressOptional,
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 22),
                          ProfileTextField(
                            label: strings.phoneNumber,
                            controller: _phoneController,
                            hintText: '+92 300 1234567',
                            keyboardType: TextInputType.phone,
                            isRequired: true,
                            readOnly: true,
                          ),
                          const SizedBox(height: 26),
                          ProfileCityDropdown(
                            selectedCity: selectedCity,
                            cities: profileCities,
                            onChanged: (city) {
                              if (city != null) {
                                ref
                                    .read(selectedCityProvider.notifier)
                                    .changeCity(city);
                              }
                            },
                          ),
                          if (isExistingProfile) ...[
                            const SizedBox(height: 26),
                            Text(
                              strings.myAddresses,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 10),
                            ...(ref.watch(clientAddressesProvider).value ??
                                    const [])
                                .map((addr) => Card(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      child: ListTile(
                                        leading: const Icon(
                                          Icons.location_on_outlined,
                                          color: AppColors.navy,
                                        ),
                                        title: Text(addr.label,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600)),
                                        subtitle: Text(addr.fullAddress),
                                        trailing: IconButton(
                                          icon: const Icon(Icons.edit_outlined,
                                              color: AppColors.orange),
                                          onPressed: () {
                                            Navigator.of(context,
                                                    rootNavigator: true)
                                                .pushNamed(
                                              AppRoutes.addAddress,
                                              arguments: addr,
                                            );
                                          },
                                        ),
                                      ),
                                    )),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    Responsive.wp(context, 5),
                    8,
                    Responsive.wp(context, 5),
                    16,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: Responsive.buttonHeight(context),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: uiState.isLoading ? null : _saveProfile,
                      child: uiState.isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              buttonLabel,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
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
