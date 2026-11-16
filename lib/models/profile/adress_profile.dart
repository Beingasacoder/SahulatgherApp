import 'package:flutter/material.dart';
import 'package:sahulatgher/theme/app_color.dart';

class AddressModel {
  final String title;
  final String address;
  final String? urduTitle;
  final String? urduAddress;
  final Color iconColor;

  const AddressModel({
    required this.title,
    required this.address,
    this.urduTitle,
    this.urduAddress,
    required this.iconColor,
  });
}

const List<AddressModel> demoAddresses = [
  AddressModel(
    title: 'Home',
    urduTitle: 'گھر',
    address: 'House 45-B, Sector Z, DHA Phase 5, Lahore',
    urduAddress: 'مکان 45-B، سیکٹر Z، ڈی ایچ اے فیز 5، لاہور',
    iconColor: AppColors.orange,
  ),
  AddressModel(
    title: 'Office',
    urduTitle: 'دفتر',
    address: 'Arfa Software Technology Park, Ferozepur Road, Lahore',
    urduAddress: 'ارفع سافٹ ویئر ٹیکنالوجی پارک، فیروز پور روڈ، لاہور',
    iconColor: AppColors.navy,
  ),
];
