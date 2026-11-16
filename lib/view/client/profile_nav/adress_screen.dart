import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/profile_nav_provider/profile_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/profile_nav_widget/adress_edit.dart';

class MyAddressesScreen extends ConsumerWidget {
  const MyAddressesScreen({super.key});

  void _deleteAddress(
    BuildContext context,
    WidgetRef ref,
    int index,
    int totalAddresses,
  ) {
    ref.read(addressProvider.notifier).deleteAddress(index);

    ref
        .read(selectedAddressProvider.notifier)
        .adjustAfterDelete(index, totalAddresses - 1);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ref.read(appStringsProvider).isUrdu
              ? 'پتہ کامیابی سے حذف کر دیا گیا ہے'
              : 'Address deleted successfully',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addresses = ref.watch(addressProvider);
    final selectedIndex = ref.watch(selectedAddressProvider);
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.navy,
        centerTitle: true,
        title: Text(
          strings.myAddresses,
          style: TextStyle(
            fontSize: Responsive.fontSize(context, 18),
            fontWeight: FontWeight.w600,
            color: AppColors.navy,
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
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
                Expanded(
                  child: addresses.isEmpty
                      ? Center(
                          child: Text(
                            strings.noAddressesYet,
                            style: const TextStyle(color: AppColors.textGrey),
                          ),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                            Responsive.horizontalPadding(context),
                            Responsive.hp(context, 1.5),
                            Responsive.horizontalPadding(context),
                            Responsive.hp(context, 1.5),
                          ),
                          itemCount: addresses.length,
                          separatorBuilder: (_, __) =>
                              SizedBox(height: Responsive.hp(context, 1.6)),
                          itemBuilder: (context, index) {
                            return AddressCard(
                              item: addresses[index],
                              isSelected: selectedIndex == index,
                              onTap: () {
                                ref
                                    .read(selectedAddressProvider.notifier)
                                    .selectAddress(index);
                              },
                              onEdit: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      strings.isUrdu
                                          ? 'پتہ ایڈٹ کرنے کی سہولت جلد فعال ہوگی۔'
                                          : 'Edit address functionality is not connected yet.',
                                    ),
                                  ),
                                );
                              },
                              onDelete: () {
                                _deleteAddress(
                                  context,
                                  ref,
                                  index,
                                  addresses.length,
                                );
                              },
                            );
                          },
                        ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    Responsive.horizontalPadding(context),
                    Responsive.hp(context, 1),
                    Responsive.horizontalPadding(context),
                    Responsive.hp(context, 2),
                  ),
                  child: AddAddressButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.addAddress,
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
