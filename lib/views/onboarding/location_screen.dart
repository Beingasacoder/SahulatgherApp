import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/location_native_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/core/utils/role_navigation_helper.dart';
import 'package:sahulatgher/theme/app_color.dart';

class _LocationRequestingNotifier extends AutoDisposeNotifier<bool> {
  @override
  bool build() => false;

  void setRequesting(bool value) => state = value;
}

final _locationRequestingProvider =
    NotifierProvider.autoDispose<_LocationRequestingNotifier, bool>(
  _LocationRequestingNotifier.new,
);

class LocationPermissionScreen extends ConsumerStatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  ConsumerState<LocationPermissionScreen> createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState
    extends ConsumerState<LocationPermissionScreen> {
  Future<void> _onAllowLocation(AppStrings strings) async {
    if (ref.read(_locationRequestingProvider)) return;
    ref.read(_locationRequestingProvider.notifier).setRequesting(true);

    try {
      final res = await LocationNativeService.requestLocation();
      final user = FirebaseAuth.instance.currentUser;

      if (res.granted && res.latitude != null && res.longitude != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('location_completed', true);
        if (user != null) {
          await prefs.setBool('location_completed_${user.uid}', true);
        }

        if (!mounted) return;
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.addAddress,
          arguments: {
            'fromOnboarding': true,
            'lat': res.latitude!,
            'lng': res.longitude!,
          },
        );
        return;
      }

      if (mounted && res.status == 'location_disabled') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              strings.isUrdu
                  ? 'موبائل کا GPS / Location بند ہے۔ برائے مہربانی آن کریں یا نقشے سے منتخب کریں۔'
                  : 'Device GPS is disabled. Please enable it or pick your location on the map.',
            ),
            backgroundColor: Colors.orange.shade800,
          ),
        );
      }

      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.addAddress,
        arguments: const {'fromOnboarding': true},
      );
    } finally {
      if (mounted) {
        ref.read(_locationRequestingProvider.notifier).setRequesting(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final padding = Responsive.horizontalPadding(context);
    final outerSize = Responsive.wp(context, 55).clamp(160.0, 200.0);
    final textTheme = Theme.of(context).textTheme;
    final strings = ref.watch(appStringsProvider);
    final isRequesting = ref.watch(_locationRequestingProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  Text(
                    strings.appName,
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),

                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            Container(
                              width: outerSize,
                              height: outerSize,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFFEFF5FF),
                              ),
                              alignment: Alignment.center,
                              child: Container(
                                width: outerSize * 0.70,
                                height: outerSize * 0.70,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFFDDEBFF),
                                ),
                                alignment: Alignment.center,
                                child: Container(
                                  width: outerSize * 0.45,
                                  height: outerSize * 0.45,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.orange,
                                  ),
                                  child: const Icon(
                                    Icons.location_on_outlined,
                                    size: 38,
                                    color: AppColors.navy,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 35),

                            Text(
                              strings.allowLocationTitle,
                              textAlign: TextAlign.center,
                              style: textTheme.headlineMedium?.copyWith(
                                fontSize: Responsive.fontSize(context, 22),
                                fontWeight: FontWeight.bold,
                                color: AppColors.navy,
                              ),
                            ),

                            const SizedBox(height: 12),

                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Text(
                                strings.allowLocationSubtitle,
                                textAlign: TextAlign.center,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: Responsive.fontSize(context, 14),
                                  height: 1.5,
                                  color: AppColors.textGrey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(
                    width: double.infinity,
                    height: Responsive.buttonHeight(context),
                    child: ElevatedButton(
                      onPressed:
                          isRequesting ? null : () => _onAllowLocation(strings),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.orange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isRequesting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              strings.allowLocationButton,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Center(
                    child: TextButton(
                      onPressed: () {
                        RoleNavigationHelper.navigateToExistingRoleOrSelection(
                          context,
                          ref,
                        );
                      },
                      child: Text(
                        strings.maybeLater,
                        style: const TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),

                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        strings.locationDisclaimer,
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
