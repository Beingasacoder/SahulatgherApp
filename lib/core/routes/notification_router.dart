import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/models/firebase/notification_model.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/dashbord_provider.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_nav_provider.dart';

class NotificationRouter {
  NotificationRouter._();

  static void open(
    BuildContext context,
    WidgetRef ref,
    NotificationModel notification,
  ) {
    final nav = ref.read(workerNavProvider);

    switch (notification.type) {
      case 'newJobNearby':
        nav.openInTab(
          0,
          AppRoutes.workerJobDetails,
          args: notification.payload,
        );
        break;

      case 'bidAccepted':
        // Select My Bids tab with Accepted filter (index 1)
        ref.read(workerBidsProvider.notifier).changeFilter(1);
        nav.select(1);
        break;

      case 'bidRejected':
        // Select My Bids tab with Rejected filter (index 2)
        ref.read(workerBidsProvider.notifier).changeFilter(2);
        nav.select(1);
        break;

      case 'bookingRequested':
        // Open Active Jobs inside Tab 0
        nav.openInTab(
          0,
          AppRoutes.workerActiveJobs,
          args: notification.payload,
        );
        break;

      case 'paymentReceived':
        // Open Earnings Dashboard inside Tab 0
        nav.openInTab(0, AppRoutes.workerEarnings);
        break;

      case 'newMessage':
        // Push full screen Chat Thread (rootNavigator)
        pushFull(
          context,
          AppRoutes.workerChat,
          args: notification.payload,
        );
        break;

      case 'verificationApproved':
      case 'verificationRejected':
        // Open Verification Status inside Tab 3 (Profile tab)
        nav.openInTab(3, AppRoutes.workerVerification);
        break;

      default:
        nav.select(0);
        break;
    }
  }
}
