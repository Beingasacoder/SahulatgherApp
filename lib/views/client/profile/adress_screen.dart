import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/address_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/firebase/address_model.dart' as fb;
import 'package:sahulatgher/models/profile/adress_profile.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/views/widgets/profile_nav_widget/adress_edit.dart';

class MyAddressesScreen extends ConsumerWidget {
  const MyAddressesScreen({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    fb.AddressModel addr,
    int totalAddresses,
  ) async {
    final strings = ref.read(appStringsProvider);
    if (totalAddresses <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'آخری پتہ حذف نہیں کیا جا سکتا'
                : 'Last address cannot be deleted',
          ),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.isUrdu ? 'پتہ حذف کریں؟' : 'Delete Address?'),
        content: Text(
          strings.isUrdu
              ? 'کیا آپ واقعی "${addr.label}" حذف کرنا چاہتے ہیں؟'
              : 'Are you sure you want to delete "${addr.label}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(strings.isUrdu ? 'نہیں' : 'Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              strings.isUrdu ? 'حذف کریں' : 'Delete',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final user = ref.read(firebaseUserProvider).value;
    if (user == null) return;
    await ref.read(addressServiceProvider).deleteAddress(user.uid, addr.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'پتہ کامیابی سے حذف کر دیا گیا ہے'
                : 'Address deleted successfully',
          ),
        ),
      );
    }
  }

  AddressModel _toCardModel(fb.AddressModel addr) {
    final color = addr.type == 'office'
        ? AppColors.orange
        : (addr.type == 'other' ? AppColors.navy : AppColors.green);
    return AddressModel(
      title: addr.label,
      urduTitle: addr.label,
      address: addr.fullAddress,
      urduAddress: addr.fullAddress,
      iconColor: color,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addressesAsync = ref.watch(clientAddressesProvider);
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
            child: addressesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: Text(
                  strings.isUrdu ? 'پتے لوڈ نہیں ہو سکے' : 'Failed to load addresses',
                  style: const TextStyle(color: AppColors.textGrey),
                ),
              ),
              data: (addresses) => Column(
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
                              final addr = addresses[index];
                              return AddressCard(
                                item: _toCardModel(addr),
                                isSelected: addr.isDefault,
                                onTap: () async {
                                  final user = ref.read(firebaseUserProvider).value;
                                  if (user == null || addr.isDefault) return;
                                  await ref
                                      .read(addressServiceProvider)
                                      .setDefaultAddress(user.uid, addr.id);
                                },
                                onEdit: () {
                                  Navigator.of(context, rootNavigator: true)
                                      .pushNamed(
                                    AppRoutes.addAddress,
                                    arguments: addr,
                                  );
                                },
                                onDelete: () => _confirmDelete(
                                  context,
                                  ref,
                                  addr,
                                  addresses.length,
                                ),
                              );
                            },
                          ),
                  ),
                  if (addresses.length < 5)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        Responsive.horizontalPadding(context),
                        Responsive.hp(context, 1),
                        Responsive.horizontalPadding(context),
                        Responsive.hp(context, 2),
                      ),
                      child: AddAddressButton(
                        onPressed: () {
                          Navigator.of(context, rootNavigator: true).pushNamed(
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
      ),
    );
  }
}
