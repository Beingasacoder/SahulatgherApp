import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';

class ProfileSetupAvatar extends ConsumerWidget {
  final File? imageFile;
  final String? networkImageUrl;
  final VoidCallback? onTap;

  const ProfileSetupAvatar({
    super.key,
    this.imageFile,
    this.networkImageUrl,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final size = Responsive.wp(context, 28).clamp(90.0, 120.0);

    return Center(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(size),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: size,
                  height: size,
                  decoration: const BoxDecoration(
                    color: Color(0xFFDFE6EE),
                    shape: BoxShape.circle,
                  ),
                  child: imageFile != null
                      ? ClipOval(
                          child: Image.file(
                            imageFile!,
                            width: size,
                            height: size,
                            fit: BoxFit.cover,
                          ),
                        )
                      : (networkImageUrl != null && networkImageUrl!.isNotEmpty)
                          ? ClipOval(
                              child: Image.network(
                                networkImageUrl!,
                                width: size,
                                height: size,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.person_outline,
                                  size: 40,
                                  color: AppColors.navy,
                                ),
                              ),
                            )
                          : const Icon(
                              Icons.person_outline,
                              size: 40,
                              color: AppColors.navy,
                            ),
                ),
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.orange,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 2),
                    ),
                    child: const Icon(
                      Icons.photo_camera,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              (imageFile != null || (networkImageUrl != null && networkImageUrl!.isNotEmpty))
                  ? strings.changeProfilePhoto
                  : strings.uploadProfilePhoto,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: (imageFile != null || (networkImageUrl != null && networkImageUrl!.isNotEmpty)) ? AppColors.green : null,
                    fontWeight: (imageFile != null || (networkImageUrl != null && networkImageUrl!.isNotEmpty)) ? FontWeight.w600 : null,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileFieldLabel extends StatelessWidget {
  final String text;

  const ProfileFieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}

class ProfileTextField extends ConsumerWidget {
  final String label;
  final TextEditingController controller;
  final String? hintText;
  final TextInputType keyboardType;
  final bool isRequired;
  final bool readOnly;

  const ProfileTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.keyboardType = TextInputType.text,
    this.isRequired = false,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProfileFieldLabel(label),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: readOnly,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: readOnly ? AppColors.textGrey : null,
              ),
          validator: isRequired
              ? (value) {
                  if (value == null || value.trim().isEmpty) {
                    return strings.fieldRequired;
                  }
                  if (keyboardType == TextInputType.phone) {
                    final clean = value.replaceAll(RegExp(r'\D'), '');
                    if (clean.length < 10) {
                      return strings.validPhoneRequired;
                    }
                  }
                  return null;
                }
              : null,
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: hintText == null
                ? null
                : const Icon(Icons.search, color: AppColors.textGrey, size: 20),
          ),
        ),
      ],
    );
  }
}

class ProfileCityDropdown extends ConsumerWidget {
  final String selectedCity;
  final ValueChanged<String?> onChanged;
  final List<String> cities;

  const ProfileCityDropdown({
    super.key,
    required this.selectedCity,
    required this.onChanged,
    required this.cities,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProfileFieldLabel(strings.yourCity),
        DropdownButtonFormField<String>(
          value: selectedCity,
          isExpanded: true,
          icon: const Icon(
            Icons.arrow_drop_down,
            color: AppColors.textGrey,
            size: 32,
          ),
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
          items: cities.map((city) {
            return DropdownMenuItem(value: city, child: Text(city));
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
