import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/booking_nav_provider/bid_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/booking_nav_widget/all_bids.dart';

class AllBidsScreen extends ConsumerWidget {
  const AllBidsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bids = ref.watch(allBidsProvider);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    void updateBid(int index, String status) {
      ref.read(allBidsProvider.notifier).updateBidStatus(index, status);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isUrdu ? 'بولی $status ہو گئی' : 'Bid $status'),
          duration: const Duration(seconds: 2),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: true,
        title: Text(
          isUrdu ? 'گھر کی مکمل وائرنگ' : 'Complete house wiring',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_horiz)),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Column(
              children: [
                AllBidsHeading(count: bids.length),

                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.horizontalPadding(context),
                    ),
                    itemCount: bids.length,
                    itemBuilder: (context, index) {
                      final bid = bids[index];

                      return AllBidCard(
                        bid: bid,
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.clientReview);
                        },
                        onAccept: () => updateBid(index, isUrdu ? 'منظور' : 'Accepted'),
                        onReject: () => updateBid(index, isUrdu ? 'مسترد' : 'Rejected'),
                        onMessage: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(isUrdu ? '${bid.name} کو میسج کریں' : 'Message ${bid.name}'),
                              duration: const Duration(seconds: 2),
                            ),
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
      ),
    );
  }
}
