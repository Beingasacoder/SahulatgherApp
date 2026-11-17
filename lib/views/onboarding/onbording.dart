import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sahulatgher/viewmodels/home/provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/onbording_model.dart';
import 'package:sahulatgher/theme/app_color.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();

  bool get _isLast =>
      ref.read(onboardingProvider) == onboardingItems.length - 1;

  void _finish() {
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.phoneLogin,
    );
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentPage = ref.watch(onboardingProvider);
    final strings = ref.watch(appStringsProvider);

    String getTitle(int index) {
      switch (index) {
        case 0:
          return strings.onbordingTitle1;
        case 1:
          return strings.onbordingTitle2;
        case 2:
          return strings.onbordingTitle3;
        default:
          return onboardingItems[index].title;
      }
    }

    String getDesc(int index) {
      switch (index) {
        case 0:
          return strings.onbordingDesc1;
        case 1:
          return strings.onbordingDesc2;
        case 2:
          return strings.onbordingDesc3;
        default:
          return onboardingItems[index].description;
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: Responsive.width(context)),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.horizontalPadding(context),
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (currentPage == onboardingItems.length - 1)
                        Text(
                          strings.appName,
                          style: const TextStyle(
                            color: AppColors.orange,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      TextButton(
                        onPressed: _finish,
                        child: Text(
                          strings.skip,
                          style: const TextStyle(color: AppColors.orange),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: onboardingItems.length,
                    onPageChanged: (index) {
                      ref.read(onboardingProvider.notifier).updatePage(index);
                    },
                    itemBuilder: (context, index) {
                      final item = onboardingItems[index];

                      return LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            padding: EdgeInsets.symmetric(
                              horizontal: Responsive.horizontalPadding(context),
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: IntrinsicHeight(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const SizedBox(height: 16),
                                    SizedBox(
                                      height: 270,
                                      width: double.infinity,
                                      child: item.image.endsWith('.svg')
                                          ? SvgPicture.asset(
                                              item.image,
                                              fit: BoxFit.contain,
                                            )
                                          : ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(22),
                                              child: Image.asset(
                                                item.image,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                    ),
                                    const SizedBox(height: 32),
                                    Text(
                                      getTitle(index),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize:
                                            Responsive.fontSize(context, 22),
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.navy,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      getDesc(index),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        height: 1.5,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    onboardingItems.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: currentPage == index ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: currentPage == index
                            ? (currentPage == onboardingItems.length - 1
                                ? AppColors.green
                                : AppColors.orange)
                            : const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    Responsive.horizontalPadding(context),
                    0,
                    Responsive.horizontalPadding(context),
                    20,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: Responsive.buttonHeight(context),
                    child: ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        currentPage == onboardingItems.length - 1
                            ? strings.getStarted
                            : strings.continueText,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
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
