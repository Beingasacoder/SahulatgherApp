import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/worker/onboarding/bottom_nav/bottom_model.dart';

final workerNavItemsProvider = Provider<List<WorkerNavModel>>((ref) {
  return const [
    WorkerNavModel(
      svgPath: 'assets/icons/nav/Tab-Jobs.svg',
      fallbackIcon: Icons.handyman_outlined,
    ),
    WorkerNavModel(
      svgPath: 'assets/icons/nav/Tab-My Bids.svg',
      fallbackIcon: Icons.assignment_outlined,
    ),
    WorkerNavModel(
      svgPath: 'assets/icons/nav/Tab-Chat.svg',
      fallbackIcon: Icons.chat_bubble_outline_rounded,
    ),
    WorkerNavModel(
      svgPath: 'assets/icons/nav/Tab-Profile.svg',
      fallbackIcon: Icons.person_outline_rounded,
    ),
  ];
});

// Backward compatibility alias
final workerNavProviderList = workerNavItemsProvider;
