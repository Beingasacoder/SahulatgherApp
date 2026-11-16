import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/worker%20provider/home_nav/certifecate.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/onbording/step2.dart';

class WorkerOnboardingStep2Screen extends ConsumerStatefulWidget {
  const WorkerOnboardingStep2Screen({super.key});

  @override
  ConsumerState<WorkerOnboardingStep2Screen> createState() =>
      _WorkerOnboardingStep2ScreenState();
}

class _WorkerOnboardingStep2ScreenState
    extends ConsumerState<WorkerOnboardingStep2Screen> {
  late final TextEditingController _nameController;
  late final TextEditingController _experienceController;
  late final TextEditingController _aboutController;
  late final TextEditingController _areaController;

  final FocusNode _areaFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    final profile = ref.read(workerProfileProvider);

    _nameController = TextEditingController(text: profile.name);
    _experienceController = TextEditingController(text: profile.experience);
    _aboutController = TextEditingController(text: profile.about);
    _areaController = TextEditingController(text: profile.workArea);

    _nameController.addListener(_updateName);
    _experienceController.addListener(_updateExperience);
    _aboutController.addListener(_updateAbout);
    _areaController.addListener(_updateWorkArea);
  }

  void _updateName() {
    ref.read(workerProfileProvider.notifier).updateName(_nameController.text);
  }

  void _updateExperience() {
    ref
        .read(workerProfileProvider.notifier)
        .updateExperience(_experienceController.text);
  }

  void _updateAbout() {
    ref.read(workerProfileProvider.notifier).updateAbout(_aboutController.text);
  }

  void _updateWorkArea() {
    ref
        .read(workerProfileProvider.notifier)
        .updateWorkArea(_areaController.text);
  }

  @override
  void dispose() {
    _nameController.removeListener(_updateName);
    _experienceController.removeListener(_updateExperience);
    _aboutController.removeListener(_updateAbout);
    _areaController.removeListener(_updateWorkArea);

    _nameController.dispose();
    _experienceController.dispose();
    _aboutController.dispose();
    _areaController.dispose();
    _areaFocusNode.dispose();

    super.dispose();
  }

  void _goToNextStep() {
    Navigator.pushNamed(
      context,
      AppRoutes.workerStep3,
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);
    final strings = ref.watch(appStringsProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            WorkerProfileHeader(onBack: () => Navigator.maybePop(context)),

            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 16,
                    ),
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            strings.writeYourIntro,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          const WorkerStepDots(activeStep: 2),
                        ],
                      ),

                      const SizedBox(height: 16),

                      WorkerProfileTextField(
                        label: strings.fullName,
                        hint: 'Enter your full name',
                        controller: _nameController,
                      ),

                      const SizedBox(height: 18),

                      WorkerProfileTextField(
                        label: strings.experience,
                        hint: 'e.g. 5+ years of experience',
                        controller: _experienceController,
                      ),

                      const SizedBox(height: 18),

                      WorkerProfileTextField(
                        label: strings.aboutYourself,
                        hint: 'Write a short introduction about yourself',
                        controller: _aboutController,
                        maxLines: 4,
                      ),

                      const SizedBox(height: 18),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            strings.workArea,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              _areaFocusNode.requestFocus();
                            },
                            child: Text(
                              strings.edit,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF6B7280),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      WorkerProfileTextField(
                        label: '',
                        hint: 'Select your work area',
                        controller: _areaController,
                        focusNode: _areaFocusNode,
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.only(
                left: horizontalPadding,
                right: horizontalPadding,
                bottom: 16,
                top: 8,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: WorkerProfileBottomButtons(
                    onBack: () => Navigator.maybePop(context),
                    onNext: _goToNextStep,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
