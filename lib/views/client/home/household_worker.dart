import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/address_service.dart';
import 'package:sahulatgher/core/services/location_native_service.dart';
import 'package:sahulatgher/core/services/number_service.dart';
import 'package:sahulatgher/core/services/stats_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

class _HouseholdWorkUiState {
  final bool fullTime;
  final bool submitting;
  final bool fetchingLocation;

  const _HouseholdWorkUiState({
    this.fullTime = true,
    this.submitting = false,
    this.fetchingLocation = false,
  });

  _HouseholdWorkUiState copyWith({
    bool? fullTime,
    bool? submitting,
    bool? fetchingLocation,
  }) {
    return _HouseholdWorkUiState(
      fullTime: fullTime ?? this.fullTime,
      submitting: submitting ?? this.submitting,
      fetchingLocation: fetchingLocation ?? this.fetchingLocation,
    );
  }
}

class _HouseholdWorkNotifier extends AutoDisposeNotifier<_HouseholdWorkUiState> {
  @override
  _HouseholdWorkUiState build() => const _HouseholdWorkUiState();

  void setFullTime(bool value) => state = state.copyWith(fullTime: value);
  void setSubmitting(bool value) => state = state.copyWith(submitting: value);
  void setFetchingLocation(bool value) =>
      state = state.copyWith(fetchingLocation: value);
}

final _householdWorkUiProvider = NotifierProvider.autoDispose<
    _HouseholdWorkNotifier, _HouseholdWorkUiState>(
  _HouseholdWorkNotifier.new,
);

class HouseholdWorkScreen extends ConsumerStatefulWidget {
  const HouseholdWorkScreen({super.key});

  @override
  ConsumerState<HouseholdWorkScreen> createState() =>
      _HouseholdWorkScreenState();
}

class _HouseholdWorkScreenState extends ConsumerState<HouseholdWorkScreen> {
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final addr = ref.read(defaultAddressProvider);
      if (addr != null && _locationController.text.isEmpty) {
        final parts = [addr.line, addr.area, addr.city]
            .where((p) => p.trim().isNotEmpty)
            .toList();
        _locationController.text = parts.join(', ');
      } else if (_locationController.text.isEmpty) {
        final gps = await LocationNativeService.requestLocation();
        if (mounted &&
            gps.granted &&
            gps.latitude != null &&
            gps.longitude != null) {
          final geo = await LocationNativeService.reverseGeocode(
            gps.latitude!,
            gps.longitude!,
          );
          if (mounted &&
              geo != null &&
              geo.fullAddress.isNotEmpty &&
              _locationController.text.isEmpty) {
            _locationController.text = geo.fullAddress;
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _locationController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final day = picked.day.toString().padLeft(2, '0');
    final month = months[picked.month - 1];
    _startDateController.text = '$day $month ${picked.year}';
  }

  Future<void> _fetchLiveLocation() async {
    if (ref.read(_householdWorkUiProvider).fetchingLocation) return;
    final strings = ref.read(appStringsProvider);
    ref.read(_householdWorkUiProvider.notifier).setFetchingLocation(true);
    try {
      final gps = await LocationNativeService.requestLocation();
      if (!mounted) return;
      if (gps.granted && gps.latitude != null && gps.longitude != null) {
        final geo = await LocationNativeService.reverseGeocode(
          gps.latitude!,
          gps.longitude!,
        );
        if (!mounted) return;
        final resolved = (geo != null && geo.fullAddress.isNotEmpty)
            ? geo.fullAddress
            : '${gps.latitude!.toStringAsFixed(5)}, ${gps.longitude!.toStringAsFixed(5)}';
        _locationController.text = resolved;
      } else if (gps.status == 'location_disabled') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              strings.isUrdu
                  ? 'موبائل کا GPS / Location بند ہے۔ برائے مہربانی آن کریں۔'
                  : 'Device GPS is disabled. Please enable it in device settings.',
            ),
            backgroundColor: Colors.orange.shade800,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              strings.isUrdu
                  ? 'لوکیشن کی اجازت نہیں دی گئی۔'
                  : 'Location permission was denied.',
            ),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) {
        ref.read(_householdWorkUiProvider.notifier).setFetchingLocation(false);
      }
    }
  }

  Future<void> _submitHiringRequest() async {
    final strings = ref.read(appStringsProvider);
    final uid = ref.read(firebaseUserProvider).value?.uid;
    if (uid == null || uid.isEmpty) {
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

    final location = _locationController.text.trim();
    final budgetText = _budgetController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final budget = int.tryParse(budgetText) ?? 0;

    if (location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'برائے مہربانی اپنا علاقہ یا پتہ درج کریں۔'
                : 'Please enter your area or address.',
          ),
        ),
      );
      return;
    }

    if (budget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'برائے مہربانی ماہانہ بجٹ درج کریں۔'
                : 'Please enter a valid monthly budget.',
          ),
        ),
      );
      return;
    }

    ref.read(_householdWorkUiProvider.notifier).setSubmitting(true);
    try {
      final routeArgs = ModalRoute.of(context)?.settings.arguments;
      String categoryName = 'Household';
      String categoryId = 'household';
      if (routeArgs is String && routeArgs.trim().isNotEmpty) {
        categoryName = routeArgs.trim();
        categoryId = categoryName.toLowerCase().replaceAll(' ', '_');
      } else if (routeArgs is Map) {
        categoryName =
            (routeArgs['category'] ?? routeArgs['categoryName'] ?? 'Household')
                .toString()
                .trim();
        categoryId = (routeArgs['categoryId'] ??
                categoryName.toLowerCase().replaceAll(' ', '_'))
            .toString()
            .trim();
      }

      final db = FirebaseFirestore.instance;
      // Block a second active request (newRequest or inProgress) for the same category.
      final activeSnap = await db
          .collection('hiringRequests')
          .where('clientId', isEqualTo: uid)
          .where('status', whereIn: ['newRequest', 'inProgress']).get();
      final duplicate = activeSnap.docs.any((d) {
        final data = d.data();
        final cId = (data['categoryId'] ?? '').toString().toLowerCase();
        final cName = (data['categoryName'] ?? '').toString().toLowerCase();
        return cId == categoryId.toLowerCase() ||
            cName == categoryName.toLowerCase();
      });
      if (duplicate) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              strings.isUrdu
                  ? 'اس زمرے کے لیے آپ کی ایک درخواست پہلے سے فعال ہے۔'
                  : 'You already have an active request for $categoryName.',
            ),
            backgroundColor: Colors.orange.shade800,
          ),
        );
        return;
      }

      final userProfile = ref.read(currentUserProfileProvider).value;
      final defaultAddr = ref.read(defaultAddressProvider);
      final clientName = (userProfile?.name ?? '').trim();
      final area = (defaultAddr?.area ?? '').trim().isNotEmpty
          ? defaultAddr!.area.trim()
          : location;
      final city = (defaultAddr?.city ?? userProfile?.city ?? '').trim();
      final approxLocation = [area, city].where((s) => s.isNotEmpty).join(', ');
      final numberService = ref.read(numberServiceProvider);
      final statsService = ref.read(statsServiceProvider);
      final docRef = db.collection('hiringRequests').doc();
      final hourKey = DateTime.now().hour.toString().padLeft(2, '0');

      await db.runTransaction((tx) async {
        final hrNumber =
            await numberService.nextInTransaction(tx, 'hiring', 'HR');
        tx.set(docRef, {
          'number': hrNumber,
          'clientId': uid,
          'clientName': clientName,
          'clientNameLower': clientName.toLowerCase(),
          'clientPhone': userProfile?.phone ?? '',
          'categoryId': categoryId,
          'categoryName': categoryName,
          'duration': ref.read(_householdWorkUiProvider).fullTime ? 'fullTime' : 'partTime',
          'durationType': ref.read(_householdWorkUiProvider).fullTime ? 'full_time' : 'part_time',
          'startDate': _startDateController.text.trim().isNotEmpty
              ? _startDateController.text.trim()
              : strings.asSoonAsPossible,
          'startDateLabel': _startDateController.text.trim().isNotEmpty
              ? _startDateController.text.trim()
              : strings.asSoonAsPossible,
          'area': area,
          'location': approxLocation.isNotEmpty ? approxLocation : location,
          'city': city,
          'budgetMin': budget,
          'budgetMax': budget,
          'monthlyBudget': budget,
          'declinedWorkerIds': const <String>[],
          'status': 'newRequest',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        statsService.addToTransaction(
          tx,
          statsService.buildIncrementMap(
            hiringNew: 1,
            hiringHourKey: hourKey,
          ),
        );
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'آپ کی درخواست کامیابی کے ساتھ جمع ہو گئی ہے!'
                : 'Your request has been submitted successfully!',
          ),
          backgroundColor: AppColors.green,
        ),
      );
      Navigator.maybePop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit request: $e')),
        );
      }
    } finally {
      if (mounted) {
        ref.read(_householdWorkUiProvider.notifier).setSubmitting(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 19),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          strings.householdWork,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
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
                      hPad, 20, hPad, 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.findHouseholdHelp,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          strings.householdHelpSubtitle,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textGrey,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 25),

                        _Label(strings.workDuration),
                        _DurationToggle(
                          fullTime: ref.watch(_householdWorkUiProvider).fullTime,
                          fullTimeLabel: strings.fullTime,
                          partTimeLabel: strings.partTime,
                          onChanged: (value) {
                            ref
                                .read(_householdWorkUiProvider.notifier)
                                .setFullTime(value);
                          },
                        ),

                        const SizedBox(height: 22),

                        _Label(strings.startDate),
                        _CustomField(
                          controller: _startDateController,
                          hint: strings.asSoonAsPossible,
                          icon: Icons.calendar_today_outlined,
                          readOnly: true,
                          onTap: _pickStartDate,
                          onIconTap: _pickStartDate,
                        ),

                        const SizedBox(height: 20),

                        _Label(strings.yourLocation),
                        _CustomField(
                          controller: _locationController,
                          hint: strings.enterAreaOrAddress,
                          icon: Icons.location_on_outlined,
                          onIconTap: _fetchLiveLocation,
                          isLoading: ref.watch(_householdWorkUiProvider).fetchingLocation,
                        ),

                        const SizedBox(height: 20),

                        _Label(strings.monthlyBudgetPkr),
                        _CustomField(
                          controller: _budgetController,
                          hint: strings.monthlyBudgetHint,
                          icon: Icons.attach_money_rounded,
                          keyboardType: TextInputType.number,
                        ),

                        const SizedBox(height: 25),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.splashBackground,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.verified_user_outlined,
                                color: Colors.white,
                                size: 23,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  strings.householdGuaranteeNotice,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.fromLTRB(
                    hPad, 10, hPad, 16,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: Responsive.buttonHeight(context),
                    child: ElevatedButton(
                      onPressed: ref.watch(_householdWorkUiProvider).submitting
                          ? null
                          : _submitHiringRequest,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: ref.watch(_householdWorkUiProvider).submitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              strings.submitRequest,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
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

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.navy,
        ),
      ),
    );
  }
}

class _CustomField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final VoidCallback? onIconTap;
  final bool isLoading;

  const _CustomField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.readOnly = false,
    this.onTap,
    this.onIconTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Responsive.inputHeight(context),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        onTap: onTap,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: AppColors.textGrey,
            fontSize: 13,
          ),
          suffixIcon: isLoading
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : (onIconTap != null
                  ? IconButton(
                      icon: Icon(
                        icon,
                        color: AppColors.navy,
                        size: 20,
                      ),
                      onPressed: onIconTap,
                    )
                  : Icon(
                      icon,
                      color: AppColors.navy,
                      size: 20,
                    )),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: AppColors.border,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: AppColors.border,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: AppColors.navy,
              width: 1.3,
            ),
          ),
        ),
      ),
    );
  }
}

class _DurationToggle extends StatelessWidget {
  final bool fullTime;
  final String fullTimeLabel;
  final String partTimeLabel;
  final ValueChanged<bool> onChanged;

  const _DurationToggle({
    required this.fullTime,
    required this.fullTimeLabel,
    required this.partTimeLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ToggleItem(
              label: fullTimeLabel,
              selected: fullTime,
              onTap: () => onChanged(true),
            ),
          ),
          Expanded(
            child: _ToggleItem(
              label: partTimeLabel,
              selected: !fullTime,
              onTap: () => onChanged(false),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToggleItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textGrey,
          ),
        ),
      ),
    );
  }
}
