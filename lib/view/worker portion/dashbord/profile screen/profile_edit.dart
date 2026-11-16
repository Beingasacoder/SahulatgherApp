import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/worker%20provider/home_nav/worker%20bottom%20nav%20provider/worker_bids.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/model/Worker/onbording/Dashbord/profile%20modal/edit_profile.dart';
import 'package:sahulatgher/theme/app_color.dart';

import 'package:sahulatgher/core/utils/resonsive/utils.dart';

import 'package:sahulatgher/view/widgets/worker_widgets/Dashbord_widget/worker%20profile/worker_profile.dart';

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

  @override
  void initState() {
    super.initState();

    final profile = ref.read(workerProfileEditProvider);

    _nameController = TextEditingController(text: profile.name);
    _phoneController = TextEditingController(text: profile.phone);
    _experienceController =
        TextEditingController(text: profile.experience);
    _cityController = TextEditingController(text: profile.city);
    _areaController =
        TextEditingController(text: profile.serviceAreas);
    _bioController = TextEditingController(text: profile.bio);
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

  void _saveProfile(AppStrings strings) {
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

    ref
        .read(workerProfileEditProvider.notifier)
        .updateProfile(updatedProfile);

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
                      const WorkerProfileAvatar(),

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
