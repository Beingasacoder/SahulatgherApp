import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/location_native_service.dart';
import 'package:sahulatgher/core/services/verification_repository.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/geohash_helper.dart';
import 'package:sahulatgher/core/utils/household_category_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/worker/onboarding/step1.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/certifecate.dart';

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

class _WorkerStep2UiState {
  final bool isLoading;
  final bool isUnskilled;

  const _WorkerStep2UiState({
    this.isLoading = false,
    this.isUnskilled = false,
  });

  _WorkerStep2UiState copyWith({bool? isLoading, bool? isUnskilled}) {
    return _WorkerStep2UiState(
      isLoading: isLoading ?? this.isLoading,
      isUnskilled: isUnskilled ?? this.isUnskilled,
    );
  }
}

class _WorkerStep2Notifier extends AutoDisposeNotifier<_WorkerStep2UiState> {
  @override
  _WorkerStep2UiState build() => const _WorkerStep2UiState();

  void setLoading(bool value) => state = state.copyWith(isLoading: value);
  void setUnskilled(bool value) => state = state.copyWith(isUnskilled: value);
}

final _workerStep2StateProvider =
    NotifierProvider.autoDispose<_WorkerStep2Notifier, _WorkerStep2UiState>(
  _WorkerStep2Notifier.new,
);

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
  late final TextEditingController _workAreaController;
  late final TextEditingController _experienceController;
  late final TextEditingController _rateController;
  late final TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _cnicController = TextEditingController();
    _cityController = TextEditingController();
    _workAreaController = TextEditingController();
    _experienceController = TextEditingController();
    _rateController = TextEditingController();
    _bioController = TextEditingController();

    _loadExistingWorkerData();
  }

  Future<void> _loadExistingWorkerData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final worker = await ref.read(workerServiceProvider).getWorker(user.uid);
      if (worker != null && mounted) {
        final unskilled = worker.type == 'unskilled' ||
            isHouseholdCategory(worker.primaryCategoryId);
        ref.read(_workerStep2StateProvider.notifier).setUnskilled(unskilled);
        if (worker.name.isNotEmpty) _nameController.text = worker.name;
        if (worker.city.isNotEmpty) _cityController.text = worker.city;
        if (worker.workArea.isNotEmpty) _workAreaController.text = worker.workArea;
        if (worker.experienceYears > 0) {
          _experienceController.text = worker.experienceYears.toString();
        }
        if (unskilled && (worker.monthlyRate ?? 0) > 0) {
          _rateController.text = worker.monthlyRate!.toInt().toString();
        } else if (worker.dailyRate > 0) {
          _rateController.text = worker.dailyRate.toInt().toString();
        }
        if (worker.bio != null && worker.bio!.isNotEmpty) {
          _bioController.text = worker.bio!;
        }
      }

      // Check private identity document for CNIC
      final identitySnap = await FirebaseFirestore.instance
          .doc('workers/${user.uid}/private/identity')
          .get();
      if (identitySnap.exists && mounted) {
        final rawCnic = identitySnap.data()?['cnicNumber'] as String?;
        if (rawCnic != null && rawCnic.isNotEmpty && _cnicController.text.isEmpty) {
          _cnicController.text = rawCnic;
        }
      }

      if (_cityController.text.trim().isEmpty ||
          _workAreaController.text.trim().isEmpty) {
        final gps = await LocationNativeService.requestLocation();
        if (mounted &&
            gps.granted &&
            gps.latitude != null &&
            gps.longitude != null) {
          final geo = await LocationNativeService.reverseGeocode(
            gps.latitude!,
            gps.longitude!,
          );
          if (mounted && geo != null) {
            if (_cityController.text.trim().isEmpty && geo.city.isNotEmpty) {
              _cityController.text = geo.city;
            }
            if (_workAreaController.text.trim().isEmpty &&
                geo.area.isNotEmpty) {
              _workAreaController.text = geo.area;
            }
          }
        }
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cnicController.dispose();
    _cityController.dispose();
    _workAreaController.dispose();
    _experienceController.dispose();
    _rateController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _submitWorkerRegistration() async {
    final strings = ref.read(appStringsProvider);

    if (!_formKey.currentState!.validate()) {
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

    ref.read(_workerStep2StateProvider.notifier).setLoading(true);

    try {
      final name = _nameController.text.trim();
      final cnic = _cnicController.text.trim();
      final city = _cityController.text.trim();
      final workArea = _workAreaController.text.trim();
      final bio = _bioController.text.trim();

      // Clean and validate CNIC: exactly 13 digits
      final digits = cnic.replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.length != 13) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(strings.isUrdu
                ? 'براہ کرم درست 13 ہندسوں کا قومی شناختی کارڈ نمبر درج کریں۔'
                : 'Please enter a valid 13-digit CNIC number.'),
            backgroundColor: Colors.red.shade700,
          ),
        );
        ref.read(_workerStep2StateProvider.notifier).setLoading(false);
        return;
      }

      final existingWorker = await ref.read(workerServiceProvider).getWorker(user.uid);
      final coords = GeohashHelper.getCityCoordinates(city, workArea);
      final lat = coords['lat']!;
      final lng = coords['lng']!;
      final geohash = GeohashHelper.encode(lat, lng, precision: 9);

      final expYears = int.tryParse(_experienceController.text.trim()) ?? 3;
      final enteredRate = double.tryParse(_rateController.text.trim()) ?? 1500.0;
      final isUnskilled = existingWorker?.type == 'unskilled' ||
          isHouseholdCategory(existingWorker?.primaryCategoryId ?? '');
      final dailyRate = isUnskilled ? (enteredRate / 26).roundToDouble() : enteredRate;
      final visitFee = (dailyRate * 0.3).roundToDouble();

      final skillsList = existingWorker?.skills.isNotEmpty == true
          ? existingWorker!.skills
          : [existingWorker?.primaryCategoryId.isNotEmpty == true ? existingWorker!.primaryCategoryId : 'Electrician'];

      // Single atomic WriteBatch:
      // 1. workers/{uid} (profile fields, onboarding step 'portfolio', cnic deleted)
      // 2. workers/{uid}/private/identity (cnicNumber, fullNameOnCnic)
      // 3. cnicIndex/{sha256(digits)} (uid, createdAt)
      // 4. users/{uid} (name, city, role: worker)
      final verifRepo = ref.read(verificationRepositoryProvider);
      try {
        await verifRepo.saveStep2Registration(
          uid: user.uid,
          fullName: name,
          cnicNumber: digits,
          city: city,
          workArea: workArea,
          experienceYears: expYears,
          dailyRate: dailyRate,
          visitFee: visitFee,
          monthlyRate: isUnskilled ? enteredRate : null,
          workerType: isUnskilled ? 'unskilled' : 'skilled',
          initializeEmployedByNull: existingWorker == null,
          about: bio,
          skills: skillsList,
          phone: user.phoneNumber ?? '',
          location: {
            'lat': lat,
            'lng': lng,
            'geohash': geohash,
          },
        );
      } on VerificationException catch (e) {
        ref.read(_workerStep2StateProvider.notifier).setLoading(false);
        if (mounted) {
          final isAlreadyReg = e.error == VerificationError.alreadyRegistered ||
              (e.message != null && e.message!.contains('registered'));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(isAlreadyReg
                  ? 'ye CNIC pehle se registered hai'
                  : (e.message ?? 'Registration Error')),
              backgroundColor: Colors.red.shade700,
              duration: const Duration(seconds: 4),
            ),
          );
        }
        return;
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.workerRegisterSuccess),
          backgroundColor: AppColors.green,
        ),
      );

      // Navigate to Step 3 (Show Your Work / Portfolio Photos)
      Navigator.pushNamed(
        context,
        AppRoutes.workerStep3,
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
        ref.read(_workerStep2StateProvider.notifier).setLoading(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);
    final selectedCat = ref.watch(workerCategoryProvider);
    final allCats = ref.watch(workerCategoriesListProvider).value ?? const [];
    final matchedCat = allCats
        .cast<WorkerCategoryModel?>()
        .firstWhere((c) => c?.label == selectedCat, orElse: () => null);
    final uiState = ref.watch(_workerStep2StateProvider);
    final isUnskilled = uiState.isUnskilled ||
        (matchedCat != null && !matchedCat.isSkilled) ||
        isHouseholdCategory(selectedCat);
    final isLoading = uiState.isLoading;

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
                      if (val.trim().length < 3) {
                        return strings.isUrdu
                            ? 'نام کم از کم 3 حروف کا ہونا چاہیے'
                            : 'Name must be at least 3 characters';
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

                  // 4. Work Area Field
                  _buildFieldLabel(strings.workAreaLabelWithSub),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _workAreaController,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                    decoration: _inputDecoration(
                      hint: strings.workAreaPlaceholder,
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return strings.pleaseFillAllFields;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // 5. Experience & Daily Rate
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel(strings.isUrdu ? 'تجربہ (سال)' : 'Experience (Years)'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _experienceController,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                              decoration: _inputDecoration(hint: '3'),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return strings.pleaseFillAllFields;
                                }
                                final exp = int.tryParse(val.trim());
                                if (exp == null || exp < 0) {
                                  return strings.isUrdu ? 'درست سال درج کریں' : 'Valid years';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel(
                              isUnskilled
                                  ? (strings.isUrdu
                                      ? 'ماہانہ ریٹ (روپے)'
                                      : 'Monthly Rate (PKR)')
                                  : (strings.isUrdu
                                      ? 'یومیہ ریٹ (روپے)'
                                      : 'Daily Rate (PKR)'),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _rateController,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                              decoration: _inputDecoration(
                                hint: isUnskilled ? '25000' : '1500',
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return strings.pleaseFillAllFields;
                                }
                                final rate = int.tryParse(val.trim());
                                if (rate == null || rate <= 0) {
                                  return strings.isUrdu ? 'درست رقم درج کریں' : 'Valid rate';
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
                      if (val.trim().length < 20) {
                        return strings.isUrdu
                            ? 'اپنے بارے میں کم از کم 20 حروف لکھیں'
                            : 'About must be at least 20 characters';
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
                      onPressed: isLoading ? null : _submitWorkerRegistration,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isLoading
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
