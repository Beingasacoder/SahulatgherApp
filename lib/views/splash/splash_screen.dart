import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sahulatgher/viewmodels/home/provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/core/services/firestore_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progressController;
  late final Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2700),
    );
    _progressAnimation = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    );
    _progressController.forward();
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);

    ref.listen(splashprovider, (previous, next) {
      next.whenData((_) async {
        if (!context.mounted) return;

        // 1. Direct synchronous check for persisted Firebase user
        User? user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          try {
            user = await FirebaseAuth.instance
                .authStateChanges()
                .first
                .timeout(
                  const Duration(milliseconds: 1500),
                  onTimeout: () => null,
                );
          } catch (_) {}
        }

        if (!context.mounted) return;

        if (user != null) {
          // 2. User is logged in! Fetch their saved role from Firestore
          String? role;
          try {
            role = await FirestoreService().getUserRole(user.uid).timeout(
              const Duration(seconds: 3),
              onTimeout: () => null,
            );
          } catch (e) {
            debugPrint('Error fetching role: $e');
          }

          if (!context.mounted) return;

          if (role == 'client') {
            final userDoc = await FirestoreService().getUser(user.uid);
            final hasProfile = userDoc != null &&
                (userDoc['name'] as String?)?.trim().isNotEmpty == true;
            if (!context.mounted) return;
            if (hasProfile) {
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.clientMainShell,
              );
            } else {
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.clientEditProfile,
              );
            }
          } else if (role == 'worker') {
            final workerDoc = await WorkerService().getWorker(user.uid);
            final hasProfile =
                workerDoc != null && workerDoc.name.trim().isNotEmpty;
            if (!context.mounted) return;
            if (hasProfile) {
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.workerMainShell,
              );
            } else {
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.workerStep1,
              );
            }
          } else if (role == 'business') {
            final businessDoc = await BusinessService().getBusiness(user.uid);
            final hasBusiness = businessDoc != null &&
                (businessDoc['companyName'] as String?)?.trim().isNotEmpty ==
                    true;
            if (!context.mounted) return;
            if (hasBusiness) {
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.businessMainShell,
              );
            } else {
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.businessRegistration,
              );
            }
          } else {
            // User is authenticated but hasn't picked a role yet
            Navigator.pushReplacementNamed(context, AppRoutes.roleSelection);
          }
        } else {
          // 3. Not logged in — show language selection / onboarding
          Navigator.pushReplacementNamed(context, AppRoutes.language);
        }
      });
    });

    final width = Responsive.width(context);

    return Scaffold(
      backgroundColor: AppColors.splashBackground,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.08),
            child: Column(
              children: [
                const Spacer(),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      'assets/images/auth_icons/Frame.svg',
                      width: width * 0.13,
                      height: width * 0.13,
                    ),
                    SizedBox(width: width * 0.025),
                    Flexible(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(
                              text: 'Sahulat',
                              style: TextStyle(color: Colors.white),
                            ),
                            TextSpan(
                              text: 'Ghar',
                              style: TextStyle(color: AppColors.orange),
                            ),
                          ],
                        ),
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 32),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: Responsive.height(context) * 0.025),

                Text(
                  'Connecting Homes, Businesses &\nWorkers Across Pakistan',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.tagline,
                    fontSize: Responsive.fontSize(context, 15),
                    height: 1.5,
                  ),
                ),

                const Spacer(),

                Directionality(
                  textDirection: TextDirection.ltr,
                  child: SizedBox(
                    width: 140,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: AnimatedBuilder(
                        animation: _progressAnimation,
                        builder: (context, child) {
                          return LinearProgressIndicator(
                            value: _progressAnimation.value,
                            minHeight: 4,
                            backgroundColor: AppColors.splashTrack,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.orange,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                SizedBox(height: Responsive.height(context) * 0.02),

                Text(
                  strings.loadingSahulat,
                  style: TextStyle(
                    color: AppColors.background,
                    fontSize: Responsive.fontSize(context, 13),
                  ),
                ),

                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
