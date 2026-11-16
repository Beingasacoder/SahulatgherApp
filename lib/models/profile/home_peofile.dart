import 'package:flutter/material.dart';

enum ProfileMenuAction {
  editProfile,
  addresses,
  payments,
  notifications,
  support,
  about,
  language,
}

class ProfileMenuModel {
  final IconData icon;
  final String title;
  final String subtitle;
  final ProfileMenuAction action;

  const ProfileMenuModel({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.action,
  });
}

const List<ProfileMenuModel> profileMenuItems = [
  ProfileMenuModel(
    icon: Icons.person_outline,
    title: 'Edit Profile',
    subtitle: 'Change your name and profile photo',
    action: ProfileMenuAction.editProfile,
  ),
  ProfileMenuModel(
    icon: Icons.location_on_outlined,
    title: 'My Addresses',
    subtitle: 'Save your home and office addresses',
    action: ProfileMenuAction.addresses,
  ),
  ProfileMenuModel(
    icon: Icons.account_balance_wallet_outlined,
    title: 'Payment Methods',
    subtitle: 'EasyPaisa, JazzCash, or Cards',
    action: ProfileMenuAction.payments,
  ),
  ProfileMenuModel(
    icon: Icons.notifications_none,
    title: 'Notifications',
    subtitle: 'Manage alerts and updates',
    action: ProfileMenuAction.notifications,
  ),
  ProfileMenuModel(
    icon: Icons.language,
    title: 'Language',
    subtitle: 'Choose Urdu or English',
    action: ProfileMenuAction.language,
  ),
  ProfileMenuModel(
    icon: Icons.support_agent,
    title: 'Help & Support',
    subtitle: 'Contact our support team',
    action: ProfileMenuAction.support,
  ),
  ProfileMenuModel(
    icon: Icons.info_outline,
    title: 'About SahulatGhar',
    subtitle: 'App version and policies',
    action: ProfileMenuAction.about,
  ),
];
