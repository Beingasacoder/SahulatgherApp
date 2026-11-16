import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/eletrition.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/electrition_card.dart';
import 'package:sahulatgher/views/widgets/electrition_filter.dart';

class ElectricianScreen extends ConsumerWidget {
  const ElectricianScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        title: Text(
          strings.electricians,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_horiz)),
        ],
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.contentMaxWidth(context),
          ),
          child: Column(
            children: [
              const SizedBox(height: 16),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: hPad),
                child: Row(
                  children: [
                    ElectricianFilterChip(
                      title: strings.nearMe,
                      icon: Icons.location_on_outlined,
                    ),
                    const SizedBox(width: 8),
                    ElectricianFilterChip(
                      title: strings.rating4Plus,
                      icon: Icons.star_outline,
                    ),
                    const SizedBox(width: 8),
                    ElectricianFilterChip(
                      title: strings.availableToday,
                      icon: Icons.access_time,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                child: Row(
                  children: [
                    Text(
                      strings.availableProfessionals,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${electricians.length} ${strings.found}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 20),
                  itemCount: electricians.length,
                  itemBuilder: (context, index) {
                    return ElectricianCard(
                      person: electricians[index],
                      onTap: () {
                        Navigator.of(context, rootNavigator: true).pushNamed(
                          AppRoutes.clientWorkerDetail,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
