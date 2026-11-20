import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/firebase/worker_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

class CnicInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text.replaceAll('-', '');
    if (text.length > 13) {
      text = text.substring(0, 13);
    }
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      if ((i == 4 || i == 11) && i != text.length - 1) {
        buffer.write('-');
      }
    }
    final string = buffer.toString();
    return TextEditingValue(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}

class WorkerOnboardingStep2Screen extends ConsumerStatefulWidget {
  const WorkerOnboardingStep2Screen({super.key});

  @override
  ConsumerState<WorkerOnboardingStep2Screen> createState() =>
      _WorkerOnboardingStep2ScreenState();
}

class _WorkerOnboardingStep2ScreenState
    extends ConsumerState<WorkerOnboardingStep2Screen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _cnicController;
  late final TextEditingController _cityController;
  late final TextEditingController _experienceController;
  late final TextEditingController _dailyRateController;
  late final TextEditingController _bioController;

  final List<String> _selectedSkills = ['Electrician'];
  bool _isLoading = false;

  final List<Map<String, String>> _availableSkills = [
    {'en': 'Electrician', 'ur': 'الیکٹریشن'},
    {'en': 'Plumber', 'ur': 'پلمبر'},
    {'en': 'Carpenter', 'ur': 'کارپینٹر'},
    {'en': 'Painter', 'ur': 'پینٹر'},
    {'en': 'Mason', 'ur': 'مستری'},
    {'en': 'AC Technician', 'ur': 'اے سی ٹیکنیشن'},
    {'en': 'Welder', 'ur': 'ویلڈر'},
    {'en': 'Cleaner', 'ur': 'صفائی کا عملہ'},
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _cnicController = TextEditingController();
    _cityController = TextEditingController(text: 'Lahore');
    _experienceController = TextEditingController(text: '5');
    _dailyRateController = TextEditingController(text: '1500');
    _bioController = TextEditingController();

    _loadExistingWorkerData();
  }

  Future<void> _loadExistingWorkerData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final worker = await ref.read(workerServiceProvider).getWorker(user.uid);
      if (worker != null && mounted) {
        setState(() {
          if (worker.name.isNotEmpty) _nameController.text = worker.name;
          if (worker.cnic.isNotEmpty) _cnicController.text = worker.cnic;
          if (worker.city.isNotEmpty) _cityController.text = worker.city;
          if (worker.skills.isNotEmpty) {
            _selectedSkills.clear();
            _selectedSkills.addAll(worker.skills);
          }
          if (worker.experienceYears > 0) {
            _experienceController.text = worker.experienceYears.toString();
          }
          if (worker.dailyRate > 0) {
            _dailyRateController.text = worker.dailyRate.toInt().toString();
          }
          if (worker.bio != null && worker.bio!.isNotEmpty) {
            _bioController.text = worker.bio!;
          }
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cnicController.dispose();
    _cityController.dispose();
    _experienceController.dispose();
    _dailyRateController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _toggleSkill(String skill) {
    setState(() {
      if (_selectedSkills.contains(skill)) {
        if (_selectedSkills.length > 1) {
          _selectedSkills.remove(skill);
        }
      } else {
        _selectedSkills.add(skill);
      }
    });
  }

  Future<void> _submitWorkerRegistration() async {
    final strings = ref.read(appStringsProvider);

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedSkills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.selectAtLeastOneSkill),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.isUrdu
              ? 'صارف لاگ ان نہیں ہے۔ براہ کرم دوبارہ لاگ ان کریں۔'
              : 'User not logged in. Please sign in again.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final name = _nameController.text.trim();
      final cnic = _cnicController.text.trim();
      final city = _cityController.text.trim();
      final bio = _bioController.text.trim();
      final expYears = int.tryParse(_experienceController.text.trim().replaceAll(RegExp(r'\D'), '')) ?? 1;
      final dailyRate = double.tryParse(_dailyRateController.text.trim().replaceAll(RegExp(r'\D'), '')) ?? 1500.0;

      // 1. Save / Update in workers collection
      final worker = WorkerModel(
        uid: user.uid,
        name: name,
        phone: user.phoneNumber ?? '',
        profession: _selectedSkills.first,
        skills: _selectedSkills,
        city: city,
        cnic: cnic,
        experienceYears: expYears,
        dailyRate: dailyRate,
        bio: bio.isNotEmpty ? bio : null,
        rating: 5.0,
        totalJobs: 0,
        isAvailable: true,
        verificationStatus: 'pending',
      );

      await ref.read(workerServiceProvider).saveWorkerProfile(worker);

      // 2. Also ensure user document reflects worker details
      await ref.read(firestoreServiceProvider).saveUser(
        uid: user.uid,
        phone: user.phoneNumber ?? '',
        role: 'worker',
      );

      await ref.read(firestoreServiceProvider).updateUserProfile(
        uid: user.uid,
        name: name,
        phone: user.phoneNumber ?? '',
        city: city,
        bio: bio,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.workerRegisterSuccess),
          backgroundColor: AppColors.green,
        ),
      );

      // Navigate to next onboarding step: Certificate / CNIC upload
      Navigator.pushNamed(
        context,
        AppRoutes.workerCertificates,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.isUrdu
              ? 'خرابی پیش آئی: $e'
              : 'Error saving profile: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          strings.registrationTitle,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz, color: Colors.black87),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 12,
                ),
                children: [
                  // Step Title & Progress Percentage
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          strings.workerStep2Title,
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      Text(
                        strings.sixtySixPercentCompleted,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Progress Bar (Orange 66%)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(
                      value: 0.66,
                      minHeight: 5,
                      backgroundColor: Color(0xFFE5E7EB),
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.orange),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 1. Full Name Field
                  _buildFieldLabel(strings.fullNameLabelWithSub),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                    decoration: _inputDecoration(
                      hint: strings.fullNamePlaceholder,
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return strings.pleaseFillAllFields;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // 2. CNIC Number Field
                  _buildFieldLabel(strings.cnicLabelWithSub),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _cnicController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      CnicInputFormatter(),
                    ],
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                    decoration: _inputDecoration(
                      hint: strings.cnicHintPlaceholder,
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return strings.pleaseFillAllFields;
                      }
                      final digits = val.replaceAll(RegExp(r'\D'), '');
                      if (digits.length != 13) {
                        return strings.invalidCnicError;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // 3. City Field
                  _buildFieldLabel(strings.cityLabelWithSub),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _cityController,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                    decoration: _inputDecoration(
                      hint: strings.cityPlaceholder,
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return strings.pleaseFillAllFields;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // 4. Skills Selector Chips
                  _buildFieldLabel(strings.selectSkillsLabelWithSub),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _availableSkills.map((skillItem) {
                      final skillName = skillItem['en']!;
                      final displayName = isUrdu ? skillItem['ur']! : skillName;
                      final isSelected = _selectedSkills.contains(skillName);

                      return InkWell(
                        onTap: () => _toggleSkill(skillName),
                        borderRadius: BorderRadius.circular(24),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.green
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.green
                                  : const Color(0xFFD1D5DB),
                              width: 1.2,
                            ),
                          ),
                          child: Text(
                            displayName,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF374151),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),

                  // 5. Experience (Years) & Daily Rate (Rs) Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Experience Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel(strings.experienceYearsLabelWithSub),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _experienceController,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                              decoration: _inputDecoration(
                                hint: strings.experienceYearsPlaceholder,
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return strings.pleaseFillAllFields;
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Daily Rate Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel(strings.dailyRateLabelWithSub),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _dailyRateController,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                              decoration: _inputDecoration(
                                hint: strings.dailyRatePlaceholder,
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return strings.pleaseFillAllFields;
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 6. About Yourself (Bio) Field
                  _buildFieldLabel(strings.aboutYourselfLabelWithSub),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _bioController,
                    maxLines: 4,
                    minLines: 3,
                    textInputAction: TextInputAction.newline,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                    decoration: _inputDecoration(
                      hint: strings.aboutYourselfHint,
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return strings.pleaseFillAllFields;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 36),

                  // Submit / Next Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submitWorkerRegistration,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              strings.workerRegisterNextBtn,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFF9CA3AF),
        fontSize: 14.5,
        fontWeight: FontWeight.normal,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: Color(0xFFD1D5DB),
          width: 1.2,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: AppColors.green,
          width: 1.8,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.2,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.8,
        ),
      ),
    );
  }
}
