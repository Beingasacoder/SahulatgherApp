import 'package:flutter/material.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';

class SupportOptionTile extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const SupportOptionTile({
    super.key,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final w = Responsive.width(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: w * 0.02, bottom: w * 0.02),
          child: Text(
            title,
            style: TextStyle(
              fontSize: Responsive.fontSize(context, 15),
              fontWeight: FontWeight.w500,
              color: AppColors.navy,
            ),
          ),
        ),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            height: (w * 0.095).clamp(34.0, 48.0),
            padding: EdgeInsets.symmetric(horizontal: w * 0.03),
            alignment: Alignment.centerRight,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(
              Icons.chevron_right,
              size: Responsive.fontSize(context, 22),
              color: AppColors.textGrey,
            ),
          ),
        ),
      ],
    );
  }
}

class SupportActionButton extends StatelessWidget {
  final String title;
  final VoidCallback onPressed;

  const SupportActionButton({
    super.key,
    required this.title,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: Responsive.hp(context, 6.8).clamp(48.0, 60.0),
      child: ElevatedButton(
        style: ButtonStyle(
          backgroundColor: MaterialStateProperty.all(AppColors.background),
          shape: MaterialStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          title,
          style: TextStyle(
            fontSize: Responsive.fontSize(context, 16),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
