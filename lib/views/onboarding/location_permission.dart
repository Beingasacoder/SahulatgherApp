import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/geohash_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';

class AddAddressScreen extends ConsumerStatefulWidget {
  const AddAddressScreen({super.key});

  @override
  ConsumerState<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends ConsumerState<AddAddressScreen> {
  static const LatLng _initialCenter = LatLng(31.4697, 74.2728);

  final _addressController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _phoneController = TextEditingController();

  static const List<String> _types = [
    'Home',
    'Office',
    'Other',
  ];

  String _selectedType = 'Home';

  @override
  void dispose() {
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
                            center: _initialCenter,
                          ),
                          const SizedBox(height: 24),
                          _buildLabel(strings.fullAddress),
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
                              final isSelected = _selectedType == type;
                              final typeLabel = strings.isUrdu
                                  ? (type == 'Home'
                                      ? strings.home
                                      : type == 'Office'
                                          ? strings.office
                                          : strings.other)
                                  : type;

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedType = type;
                                  });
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
                        onPressed: () async {
                          final user = FirebaseAuth.instance.currentUser;
                          if (user != null) {
                            try {
                              final addr = _addressController.text.trim();
                              final landmark = _landmarkController.text.trim();
                              final coords = GeohashHelper.getCityCoordinates(addr, landmark);
                              await ref
                                  .read(workerServiceProvider)
                                  .updateWorkerLocation(
                                    uid: user.uid,
                                    lat: coords['lat']!,
                                    lng: coords['lng']!,
                                    workArea: addr.isNotEmpty ? addr : 'Lahore',
                                    city: addr.isNotEmpty ? addr : 'Lahore',
                                  );
                            } catch (_) {}
                          }
                          if (!context.mounted) return;
                          Navigator.pushReplacementNamed(
                            context,
                            AppRoutes.roleSelection,
                          );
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

  const _MapBox({
    required this.height,
    required this.center,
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
              options: MapOptions(
                initialCenter: center,
                initialZoom: 14.5,
                minZoom: 5,
                maxZoom: 18,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'sahulatgher',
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
              right: 6,
              bottom: 4,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  color: Colors.white70,
                  child: const Text(
                    '© OpenStreetMap',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.black87,
                    ),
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
