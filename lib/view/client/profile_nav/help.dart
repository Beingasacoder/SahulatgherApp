import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/profile_nav_provider/profile_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/profile_nav_widget/help_widget.dart';

class HelpSupportScreen extends ConsumerWidget {
  const HelpSupportScreen({super.key});

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final options = ref.watch(helpSupportProvider);
    final strings = ref.watch(appStringsProvider);
    
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.splashBackground,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        centerTitle: true,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),

        title: Text(
          strings.helpAndSupport,
          style: TextStyle(
            fontSize: Responsive.fontSize(context, 19),
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),

        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz),
            onPressed: () {},
          ),
        ],
      ),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),

            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: Responsive.horizontalPadding(context),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: Responsive.hp(context, 2)),

                  Text(
                    strings.chooseSupportOption,
                    style: TextStyle(
                      fontSize: Responsive.fontSize(context, 19),
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                      color: AppColors.navy,
                    ),
                  ),

                  SizedBox(height: Responsive.hp(context, 2)),

                  // Support Options
                  for (final option in options) ...[
                    SupportOptionTile(
                      title: strings.isUrdu
                          ? (option.urduTitle ?? option.title)
                          : option.title,
                      onTap: () {
                        final chosenTitle = strings.isUrdu
                            ? (option.urduTitle ?? option.title)
                            : option.title;
                        _showMessage(
                          context,
                          strings.isUrdu
                              ? 'منتخب کردہ: $chosenTitle'
                              : 'Selected: $chosenTitle',
                        );
                      },
                    ),
                    SizedBox(height: Responsive.hp(context, 2.4)),
                  ],

                  SizedBox(height: Responsive.hp(context, 0.5)),

                  Center(
                    child: Text(
                      strings.orContactDirectly,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: Responsive.fontSize(context, 14),
                        color: AppColors.textGrey,
                      ),
                    ),
                  ),

                  SizedBox(height: Responsive.hp(context, 1.5)),

                  // WhatsApp Button
                  SupportActionButton(
                    title: strings.messageOnWhatsApp,
                    onPressed: () {
                      _showMessage(
                        context,
                        strings.isUrdu
                            ? 'واٹس ایپ کی سہولت جلد دستیاب ہوگی۔'
                            : 'WhatsApp integration is not available yet.',
                      );
                    },
                  ),

                  SizedBox(height: Responsive.hp(context, 1.5)),

                  // Call Button
                  SupportActionButton(
                    title: strings.callUs,
                    onPressed: () {
                      _showMessage(
                        context,
                        strings.isUrdu
                            ? 'کالنگ کی سہولت جلد دستیاب ہوگی۔'
                            : 'Calling feature is not available yet.',
                      );
                    },
                  ),

                  SizedBox(height: Responsive.hp(context, 3)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}