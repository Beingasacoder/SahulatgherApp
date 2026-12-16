import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/models/business/dashbord.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/business/business_badges_provider.dart';
import 'package:sahulatgher/viewmodels/business/business_nav_provider.dart';
import 'package:sahulatgher/views/business/jobs_post/meri_posts_sheet.dart';

class BusinessDashboardHeader extends ConsumerWidget {
  final String companyName;
  final String businessName;
  final int activeStaff;
  final int openPosts;
  final String monthlySpend;
  final bool isVerifiedApproved;

  const BusinessDashboardHeader({
    super.key,
    required this.companyName,
    required this.businessName,
    required this.activeStaff,
    required this.openPosts,
    required this.monthlySpend,
    this.isVerifiedApproved = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final bellBadge = ref.watch(businessBellBadgeProvider);

    return Container(
      width: double.infinity,
      color: AppColors.splashBackground,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SahulatGhar Business',
                        style: TextStyle(
                          color: AppColors.orange,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              companyName,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (isVerifiedApproved) ...[
                            const SizedBox(width: 5),
                            const Icon(
                              Icons.verified,
                              color: AppColors.green,
                              size: 15,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () {
                          Navigator.pushNamed(
                              context, AppRoutes.businessAlerts);
                        },
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          color: Colors.white,
                          size: 21,
                        ),
                      ),
                    ),
                    if (bellBadge > 0)
                      Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDC2626),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$bellBadge',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      ref.read(businessShellNavProvider).select(1);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: _HeaderStatCard(
                      title: strings.activeStaff,
                      value: '$activeStaff',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () => showMeriPostsSheet(context),
                    borderRadius: BorderRadius.circular(8),
                    child: _HeaderStatCard(
                      title: strings.openPosts,
                      value: '$openPosts',
                      valueColor: AppColors.orange,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _HeaderStatCard(
                    title: strings.monthlySpend,
                    value: monthlySpend,
                    valueColor: AppColors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderStatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color? valueColor;

  const _HeaderStatCard({
    required this.title,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF304D68),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              maxLines: 1,
              style: const TextStyle(color: Color(0xFFD1DCE6), fontSize: 11.5),
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                color: valueColor ?? Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BusinessStaffChartCard extends ConsumerWidget {
  final List<StaffChartItem> data;
  final int attendancePresent;
  final int attendanceMarked;
  final List<BusinessSpendItem> spendItems;
  final int totalSpendAmount;

  const BusinessStaffChartCard({
    super.key,
    required this.data,
    this.attendancePresent = 0,
    this.attendanceMarked = 0,
    this.spendItems = const [],
    this.totalSpendAmount = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final formattedTotal = totalSpendAmount
        .toString()
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                strings.staffOverview,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              InkWell(
                onTap: () {
                  ref.read(businessShellNavProvider).select(1);
                },
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        strings.isUrdu ? 'سب دیکھیں' : 'See All',
                        style: const TextStyle(
                          color: AppColors.green,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 3),
                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 11,
                        color: AppColors.green,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            strings.staffHeadcount,
            style: const TextStyle(color: AppColors.navy, fontSize: 11.5),
          ),
          const SizedBox(height: 7),
          SizedBox(
            height: 132,
            width: double.infinity,
            child: CustomPaint(painter: StaffLineChartPainter(data)),
          ),
          const SizedBox(height: 7),
          Text(
            strings.attendanceThisMonth,
            style: const TextStyle(color: AppColors.navy, fontSize: 11.5),
          ),
          const SizedBox(height: 10),
          BusinessAttendanceGauge(
            present: attendancePresent,
            marked: attendanceMarked,
          ),
          const SizedBox(height: 13),
          Text(
            strings.spendByCategory,
            style: const TextStyle(color: AppColors.navy, fontSize: 11.5),
          ),
          const SizedBox(height: 8),
          BusinessSpendingBars(items: spendItems),
          const SizedBox(height: 16),
          Text(
            strings.isUrdu
                ? 'کل ماہانہ خرچ: $formattedTotal روپے'
                : 'Total Spend: Rs $formattedTotal',
            style: const TextStyle(
              color: AppColors.green,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class StaffLineChartPainter extends CustomPainter {
  final List<StaffChartItem> data;

  StaffLineChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    const left = 24.0;
    const right = 7.0;
    const top = 8.0;
    const bottom = 23.0;

    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;

    final gridPaint = Paint()
      ..color = const Color(0xFFE9EDF1)
      ..strokeWidth = 0.8;

    final textStyle = const TextStyle(color: Color(0xFF788494), fontSize: 8.5);

    for (int i = 0; i <= 3; i++) {
      final y = top + chartHeight * i / 3;

      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );

      final value = (15 - i * 5).toString();
      _drawText(canvas, value, Offset(0, y - 5), textStyle);
    }

    final points = <Offset>[];

    for (int i = 0; i < data.length; i++) {
      final x = data.length == 1
          ? left + chartWidth / 2
          : left + chartWidth * i / (data.length - 1);

      final y = top + chartHeight * (15 - data[i].value) / 15;

      points.add(Offset(x, y));
    }

    final linePaint = Paint()
      ..color = AppColors.green
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    if (points.length > 1) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);

      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }

      canvas.drawPath(path, linePaint);
    }

    for (int i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 2.2, Paint()..color = AppColors.green);

      _drawText(
        canvas,
        '${data[i].value}',
        Offset(points[i].dx - 4, points[i].dy - 14),
        const TextStyle(color: AppColors.green, fontSize: 8.5),
      );

      _drawText(
        canvas,
        data[i].month,
        Offset(points[i].dx - 9, size.height - 15),
        textStyle,
      );
    }
  }

  void _drawText(Canvas canvas, String text, Offset offset, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant StaffLineChartPainter oldDelegate) {
    return oldDelegate.data != data;
  }
}

class BusinessAttendanceGauge extends ConsumerWidget {
  final int present;
  final int marked;

  const BusinessAttendanceGauge({
    super.key,
    this.present = 0,
    this.marked = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pct =
        marked <= 0 ? 0 : ((present * 100) / marked).round().clamp(0, 100);
    final absentPct = marked <= 0 ? 0 : (100 - pct);

    return Row(
      children: [
        SizedBox(
          width: 112,
          height: 62,
          child: CustomPaint(
            painter: AttendanceGaugePainter(ratio: pct / 100),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 17),
                child: Text(
                  '$pct%',
                  style: const TextStyle(
                    color: AppColors.green,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$present / $marked - $absentPct% absent',
                style:
                    const TextStyle(color: Color(0xFF7B8794), fontSize: 10.5),
              ),
              const SizedBox(height: 4),
              Text(
                marked == 0
                    ? 'No attendance marked this month'
                    : '$pct% Present',
                style:
                    const TextStyle(color: Color(0xFF7B8794), fontSize: 10.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AttendanceGaugePainter extends CustomPainter {
  final double ratio;
  AttendanceGaugePainter({this.ratio = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 10.0;

    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      (size.height * 2) - stroke,
    );

    final backgroundPaint = Paint()
      ..color = const Color(0xFFE5E7EB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    final valuePaint = Paint()
      ..color = AppColors.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    canvas.drawArc(rect, math.pi, math.pi, false, backgroundPaint);

    canvas.drawArc(
        rect, math.pi, math.pi * ratio.clamp(0.0, 1.0), false, valuePaint);
  }

  @override
  bool shouldRepaint(covariant AttendanceGaugePainter oldDelegate) =>
      oldDelegate.ratio != ratio;
}

class BusinessSpendingBars extends ConsumerWidget {
  final List<BusinessSpendItem> items;

  const BusinessSpendingBars({super.key, this.items = const []});

  final List<Color> colors = const [
    Color(0xFF16365C),
    Color(0xFFE8803A),
    Color(0xFF1E7A45),
    Color(0xFF4386B9),
    Color(0xFF9B68B5),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (items.isEmpty) {
      return const Text(
        'No category spend this month yet',
        style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
      );
    }

    final maxVal = items.fold<double>(1, (m, e) => e.value > m ? e.value : m);

    return Column(
      children: List.generate(items.length, (index) {
        final item = items[index];
        final color = colors[index % colors.length];

        return Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Row(
            children: [
              SizedBox(
                width: 72,
                child: Text(
                  item.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF7B8794),
                    fontSize: 9.5,
                  ),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: (item.value / maxVal).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: const Color(0xFFF0F1F3),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 44,
                child: Text(
                  item.amount,
                  textAlign: TextAlign.right,
                  style: const TextStyle(color: AppColors.navy, fontSize: 9.5),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class BusinessQuickActions extends ConsumerWidget {
  final VoidCallback onAddStaff;
  final VoidCallback onCreatePost;

  const BusinessQuickActions({
    super.key,
    required this.onAddStaff,
    required this.onCreatePost,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.quickActions,
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickActionButton(
                title: strings.addStaff,
                icon: Icons.person_add_alt_1_rounded,
                background: Colors.white,
                foreground: AppColors.orange,
                borderColor: AppColors.orange,
                onTap: onAddStaff,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _QuickActionButton(
                title: strings.createPost,
                icon: Icons.add_rounded,
                background: AppColors.green,
                foreground: Colors.white,
                borderColor: AppColors.green,
                onTap: onCreatePost,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color background;
  final Color foreground;
  final Color borderColor;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.title,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 17),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            maxLines: 1,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          side: BorderSide(color: borderColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
