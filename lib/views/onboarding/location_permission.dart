import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/address_service.dart';
import 'package:sahulatgher/core/services/location_native_service.dart';
import 'package:sahulatgher/core/utils/geohash_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/core/utils/role_navigation_helper.dart';
import 'package:sahulatgher/models/firebase/address_model.dart';
import 'package:sahulatgher/theme/app_color.dart';

class _AddAddressUiState {
  static const LatLng initialCenter = LatLng(31.4697, 74.2728);

  final LatLng selectedCenter;
  final bool hasMovedMap;
  final String selectedType;
  final String detectedCity;
  final bool isSaving;
  final bool isGeocoding;

  const _AddAddressUiState({
    this.selectedCenter = initialCenter,
    this.hasMovedMap = false,
    this.selectedType = 'Home',
    this.detectedCity = '',
    this.isSaving = false,
    this.isGeocoding = false,
  });

  _AddAddressUiState copyWith({
    LatLng? selectedCenter,
    bool? hasMovedMap,
    String? selectedType,
    String? detectedCity,
    bool? isSaving,
    bool? isGeocoding,
  }) {
    return _AddAddressUiState(
      selectedCenter: selectedCenter ?? this.selectedCenter,
      hasMovedMap: hasMovedMap ?? this.hasMovedMap,
      selectedType: selectedType ?? this.selectedType,
      detectedCity: detectedCity ?? this.detectedCity,
      isSaving: isSaving ?? this.isSaving,
      isGeocoding: isGeocoding ?? this.isGeocoding,
    );
  }
}

class _AddAddressNotifier extends AutoDisposeNotifier<_AddAddressUiState> {
  @override
  _AddAddressUiState build() => const _AddAddressUiState();

  void setCenter(LatLng center, {bool moved = true}) =>
      state = state.copyWith(selectedCenter: center, hasMovedMap: moved);
  void setType(String type) => state = state.copyWith(selectedType: type);
  void setDetectedCity(String city) =>
      state = state.copyWith(detectedCity: city);
  void setSaving(bool value) => state = state.copyWith(isSaving: value);
  void setGeocoding(bool value) => state = state.copyWith(isGeocoding: value);
}

final _addAddressStateProvider =
    NotifierProvider.autoDispose<_AddAddressNotifier, _AddAddressUiState>(
  _AddAddressNotifier.new,
);

class AddAddressScreen extends ConsumerStatefulWidget {
  final AddressModel? existingAddress;

  const AddAddressScreen({super.key, this.existingAddress});

  @override
  ConsumerState<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends ConsumerState<AddAddressScreen> {
  final MapController _mapController = MapController();

  final _addressController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _phoneController = TextEditingController();

  static const List<String> _types = [
    'Home',
    'Office',
    'Other',
  ];

  bool _initialized = false;
  Timer? _geocodeDebounce;
  int _geocodeSeq = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      final existing =
          widget.existingAddress ?? (args is AddressModel ? args : null);
      if (existing != null) {
        _addressController.text = existing.line;
        _landmarkController.text = existing.area;
        _phoneController.text = existing.city;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final notifier = ref.read(_addAddressStateProvider.notifier);
          if (existing.lat != 0 && existing.lng != 0) {
            notifier.setCenter(LatLng(existing.lat, existing.lng));
          }
          final t = existing.type.toLowerCase();
          notifier.setType(
              t == 'office' ? 'Office' : (t == 'other' ? 'Other' : 'Home'));
        });
      } else if (args is Map && args['lat'] is num && args['lng'] is num) {
        final lat = (args['lat'] as num).toDouble();
        final lng = (args['lng'] as num).toDouble();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          ref.read(_addAddressStateProvider.notifier).setCenter(LatLng(lat, lng));
          _populateAddressFromCoords(lat, lng, overwrite: true);
        });
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _fetchLiveGps(overwrite: true);
        });
      }
    }
  }

  Future<void> _populateAddressFromCoords(
    double lat,
    double lng, {
    bool overwrite = false,
  }) async {
    final seq = ++_geocodeSeq;
    if (mounted) {
      ref.read(_addAddressStateProvider.notifier).setGeocoding(true);
    }
    try {
      final geo = await LocationNativeService.reverseGeocode(lat, lng);
      if (!mounted || seq != _geocodeSeq || geo == null) return;
      if ((overwrite || _addressController.text.trim().isEmpty) &&
          geo.fullAddress.isNotEmpty) {
        _addressController.text = geo.fullAddress;
      }
      if ((overwrite || _landmarkController.text.trim().isEmpty) &&
          geo.area.isNotEmpty) {
        _landmarkController.text = geo.area;
      }
      if (geo.city.isNotEmpty) {
        ref.read(_addAddressStateProvider.notifier).setDetectedCity(geo.city);
      }
    } finally {
      if (mounted && seq == _geocodeSeq) {
        ref.read(_addAddressStateProvider.notifier).setGeocoding(false);
      }
    }
  }

  Future<void> _fetchLiveGps({bool overwrite = false}) async {
    final res = await LocationNativeService.requestLocation();
    if (!mounted) return;
    if (res.granted && res.latitude != null && res.longitude != null) {
      final live = LatLng(res.latitude!, res.longitude!);
      ref.read(_addAddressStateProvider.notifier).setCenter(live);
      try {
        _mapController.move(live, 15.0);
      } catch (_) {}
      await _populateAddressFromCoords(
        res.latitude!,
        res.longitude!,
        overwrite: overwrite,
      );
    }
  }

  @override
  void dispose() {
    _geocodeDebounce?.cancel();
    _addressController.dispose();
    _landmarkController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final padding = Responsive.horizontalPadding(context);
    final mapHeight = Responsive.wp(context, 55).clamp(160.0, 260.0);
    final uiState = ref.watch(_addAddressStateProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.splashBackground,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        centerTitle: true,
        title: Text(
          strings.addNewAddress,
          style: TextStyle(
            fontSize: Responsive.fontSize(context, 18),
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Responsive.contentMaxWidth(context),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.symmetric(horizontal: padding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          _MapBox(
                            height: mapHeight,
                            center: uiState.selectedCenter,
                            mapController: _mapController,
                            onTapPoint: (pos) {
                              ref
                                  .read(_addAddressStateProvider.notifier)
                                  .setCenter(pos);
                              _geocodeDebounce?.cancel();
                              _populateAddressFromCoords(
                                pos.latitude,
                                pos.longitude,
                                overwrite: true,
                              );
                            },
                            onPositionChanged: (pos) {
                              ref
                                  .read(_addAddressStateProvider.notifier)
                                  .setCenter(pos);
                              _geocodeDebounce?.cancel();
                              _geocodeDebounce = Timer(
                                const Duration(milliseconds: 500),
                                () => _populateAddressFromCoords(
                                  pos.latitude,
                                  pos.longitude,
                                  overwrite: true,
                                ),
                              );
                            },
                            onRecenterTap: () => _fetchLiveGps(overwrite: true),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildLabel(strings.fullAddress),
                              if (uiState.isGeocoding)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const SizedBox(
                                        width: 12,
                                        height: 12,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        strings.isUrdu
                                            ? 'پتہ تلاش کیا جا رہا ہے...'
                                            : 'Fetching address...',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textGrey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          _buildTextField(
                            controller: _addressController,
                            hint: strings.enterFullAddressHint,
                            icon: Icons.location_on_outlined,
                            nextAction: TextInputAction.next,
                          ),
                          const SizedBox(height: 22),
                          _buildLabel(strings.addressType),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            children: _types.map((type) {
                              final isSelected = uiState.selectedType == type;
                              final typeLabel = strings.isUrdu
                                  ? (type == 'Home'
                                      ? strings.home
                                      : type == 'Office'
                                          ? strings.office
                                          : strings.other)
                                  : type;

                              return GestureDetector(
                                onTap: () {
                                  ref
                                      .read(_addAddressStateProvider.notifier)
                                      .setType(type);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 22,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.green
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.green
                                          : AppColors.border,
                                    ),
                                  ),
                                  child: Text(
                                    typeLabel,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.navy,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 22),
                          _buildLabel(strings.nearbyLandmark),
                          _buildTextField(
                            controller: _landmarkController,
                            hint: strings.enterLandmarkHint,
                            icon: Icons.search,
                            nextAction: TextInputAction.next,
                          ),
                          const SizedBox(height: 22),
                          _buildLabel(strings.phoneNumber),
                          _buildTextField(
                            controller: _phoneController,
                            hint: strings.enterPhoneHint,
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            nextAction: TextInputAction.done,
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      padding,
                      10,
                      padding,
                      16,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: Responsive.buttonHeight(context),
                      child: ElevatedButton(
                        onPressed: uiState.isSaving
                            ? null
                            : () async {
                                final line = _addressController.text.trim();
                                final area = _landmarkController.text.trim();
                                final cityInput = _phoneController.text.trim();
                                if (line.isEmpty || cityInput.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        strings.isUrdu
                                            ? 'برائے مہربانی مکمل پتہ اور فون نمبر درج کریں۔'
                                            : 'Please fill in Full Address and Phone Number.',
                                      ),
                                      backgroundColor: Colors.red.shade700,
                                    ),
                                  );
                                  return;
                                }

                                ref
                                    .read(_addAddressStateProvider.notifier)
                                    .setSaving(true);
                                try {
                                  final user =
                                      FirebaseAuth.instance.currentUser;
                                  final args = ModalRoute.of(context)
                                      ?.settings
                                      .arguments;
                                  final existing = widget.existingAddress ??
                                      (args is AddressModel ? args : null);
                                  final isFromOnboarding = args is Map &&
                                      args['fromOnboarding'] == true;
                                  final isFromProfile = !isFromOnboarding &&
                                      (existing != null ||
                                          Navigator.canPop(context));

                                  if (user != null) {
                                    final currentUi =
                                        ref.read(_addAddressStateProvider);
                                    final city = cityInput.isNotEmpty &&
                                            !cityInput.startsWith('+')
                                        ? cityInput
                                        : (currentUi.detectedCity.isNotEmpty
                                            ? currentUi.detectedCity
                                            : 'Lahore');
                                    final coords =
                                        GeohashHelper.getCityCoordinates(city,
                                            area.isNotEmpty ? area : line);
                                    final lat = currentUi.hasMovedMap
                                        ? currentUi.selectedCenter.latitude
                                        : coords['lat']!;
                                    final lng = currentUi.hasMovedMap
                                        ? currentUi.selectedCenter.longitude
                                        : coords['lng']!;
                                    final geohash =
                                        GeohashHelper.encode(lat, lng);

                                    await ref
                                        .read(addressServiceProvider)
                                        .saveAddress(
                                          uid: user.uid,
                                          addressId: existing?.id,
                                          type: currentUi.selectedType
                                              .toLowerCase(),
                                          label: currentUi.selectedType,
                                          line: line,
                                          area: area.isNotEmpty ? area : city,
                                          city: city,
                                          lat: lat,
                                          lng: lng,
                                          geohash: geohash,
                                        );
                                    try {
                                      final prefs =
                                          await SharedPreferences.getInstance();
                                      await prefs.setBool(
                                          'location_completed', true);
                                      await prefs.setBool(
                                          'location_completed_${user.uid}',
                                          true);
                                    } catch (_) {}
                                    if (isFromProfile) {
                                      if (!context.mounted) return;
                                      Navigator.pop(context);
                                      return;
                                    }
                                  }

                                  if (!context.mounted) return;
                                  await RoleNavigationHelper
                                      .navigateToExistingRoleOrSelection(
                                    context,
                                    ref,
                                  );
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Error: $e')),
                                    );
                                  }
                                } finally {
                                  if (mounted) {
                                    ref
                                        .read(_addAddressStateProvider.notifier)
                                        .setSaving(false);
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.orange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          strings.saveAddress,
                          style: const TextStyle(
                            fontSize: 16,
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
      ),
    );
  }

  Widget _buildLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.navy,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction nextAction = TextInputAction.next,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: nextAction,
      style: const TextStyle(
        fontSize: 14,
        color: AppColors.navy,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: AppColors.textGrey,
          fontSize: 14,
        ),
        prefixIcon: Icon(
          icon,
          color: AppColors.textGrey,
          size: 20,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.green,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

class _MapBox extends StatelessWidget {
  final double height;
  final LatLng center;
  final MapController mapController;
  final ValueChanged<LatLng> onTapPoint;
  final ValueChanged<LatLng> onPositionChanged;
  final VoidCallback onRecenterTap;

  const _MapBox({
    required this.height,
    required this.center,
    required this.mapController,
    required this.onTapPoint,
    required this.onPositionChanged,
    required this.onRecenterTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: Stack(
          alignment: Alignment.center,
          children: [
            FlutterMap(
              mapController: mapController,
              options: MapOptions(
                initialCenter: center,
                initialZoom: 14.5,
                onTap: (_, point) {
                  mapController.move(point, 15.0);
                  onTapPoint(point);
                },
                onPositionChanged: (camera, hasGesture) {
                  if (hasGesture) {
                    onPositionChanged(camera.center);
                  }
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.sahulatgher',
                ),
              ],
            ),
            const IgnorePointer(
              child: Icon(
                Icons.location_pin,
                size: 42,
                color: AppColors.orange,
              ),
            ),
            Positioned(
              right: 10,
              bottom: 10,
              child: FloatingActionButton.small(
                heroTag: 'addr_gps_btn',
                backgroundColor: Colors.white,
                foregroundColor: AppColors.navy,
                onPressed: onRecenterTap,
                child: const Icon(Icons.my_location, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
