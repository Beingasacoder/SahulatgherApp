import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/profile_nav_provider/profile_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/model/profile_nav/profile_edit.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/profile_nav_widget/profile_edit.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  File? _profileImage;

  final _nameController = TextEditingController(text: 'Muhammad Ali');

  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;

    final profile = ProfileSetupModel(
      name: _nameController.text.trim(),
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      city: ref.read(selectedCityProvider),
    );

    // Profile data is ready for the next setup step.

    debugPrint('Profile name: ${profile.name}');
    debugPrint('Profile city: ${profile.city}');

    Navigator.pushNamed(
      context,
      AppRoutes.locationPermission,
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedCity = ref.watch(selectedCityProvider);
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        title: Text(
          strings.editProfile,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontSize: Responsive.fontSize(context, 18),
                fontWeight: FontWeight.normal,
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
                            imageFile: _profileImage,
                            onTap: () async {
                              final file =
                                  await ImagePickerHelper.pickImageWithDialog(
                                      context);
                              if (file != null) {
                                setState(() => _profileImage = file);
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
                            hintText: 'ali@example.com',
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 22),
                          ProfileTextField(
                            label: strings.phoneNumber,
                            controller: _phoneController,
                            hintText: '+92 300 1234567',
                            keyboardType: TextInputType.phone,
                            isRequired: true,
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
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all(
                          AppColors.navy,
                        ),
                        shape: MaterialStateProperty.all(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      onPressed: _saveProfile,
                      child: Text(
                        strings.saveProfile,
                        style: const TextStyle(
                          fontWeight: FontWeight.normal,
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
