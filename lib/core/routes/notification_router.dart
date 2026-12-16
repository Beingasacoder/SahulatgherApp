import 'package:flutter/material.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';

class NotificationRouter {
  /// Routes a client notification tap to the right tab and screen.
  static void route({
    required BuildContext rootContext,
    required String type,
    String? refId,
    required ValueChanged<int> switchTab,
  }) {
    switch (type) {
      case 'bookingStatus':
      case 'bookingConfirmed':
      case 'disputeUpdate':
        switchTab(1); // Bookings tab
        if (refId != null && refId.isNotEmpty) {
          Navigator.of(rootContext, rootNavigator: true).pushNamed(
            AppRoutes.clientBookTracking,
            arguments: refId,
          );
        }
        break;
      case 'newBid':
      case 'new_bid':
      case 'bid':
        switchTab(0);
        Navigator.of(rootContext, rootNavigator: true).pushNamed(
          AppRoutes.clientJobDetail,
          arguments: refId,
        );
        break;
      case 'paymentDue':
      case 'invoiceDue':
        switchTab(3);
        Navigator.of(rootContext, rootNavigator: true).pushNamed(
          AppRoutes.clientPaymentHistory,
        );
        break;
      case 'paymentVerified':
        switchTab(3);
        Navigator.of(rootContext, rootNavigator: true).pushNamed(
          AppRoutes.clientPaymentHistory,
        );
        break;
      case 'refundProcessed':
        switchTab(3);
        Navigator.of(rootContext, rootNavigator: true).pushNamed(
          AppRoutes.clientPaymentHistory,
        );
        break;
      case 'employmentEnded':
      case 'bookingCancelled':
        switchTab(1);
        Navigator.of(rootContext, rootNavigator: true).pushNamed(
          AppRoutes.clientBusinessBookings,
        );
        break;
      case 'hiringAssigned':
        switchTab(1);
        Navigator.of(rootContext, rootNavigator: true).pushNamed(
          AppRoutes.clientWorkerAssigned,
          arguments: refId,
        );
        break;
      case 'newMessage':
        switchTab(2); // Chat tab
        if (refId != null && refId.isNotEmpty) {
          Navigator.of(rootContext, rootNavigator: true).pushNamed(
            AppRoutes.clientChat,
            arguments: refId,
          );
        }
        break;
      case 'reviewReminder':
        switchTab(1);
        Navigator.of(rootContext, rootNavigator: true).pushNamed(
          AppRoutes.clientReview,
          arguments: refId,
        );
        break;
      default:
        switchTab(0);
        break;
    }
  }

  /// Routes a business notification tap to the right tab and screen.
  static void routeBusiness({
    required BuildContext rootContext,
    required String type,
    String? refId,
    required ValueChanged<int> switchTab,
    required void Function(int tab, String route, {Object? args}) openInTab,
  }) {
    switch (type) {
      case 'newApplication':
        switchTab(2); // Jobs tab
        if (refId != null && refId.isNotEmpty) {
          Navigator.of(rootContext, rootNavigator: true).pushNamed(
            AppRoutes.businessJobDetails,
            arguments: refId,
          );
        }
        break;
      case 'staffAttendance':
        Navigator.of(rootContext, rootNavigator: true).pushNamed(
          AppRoutes.businessStaffContracts,
          arguments: {'initialTab': 0},
        );
        break;
      case 'hired':
        switchTab(1); // Staff tab
        break;
      case 'contractRenewal':
        Navigator.of(rootContext, rootNavigator: true).pushNamed(
          AppRoutes.businessStaffContracts,
          arguments: {'initialTab': 1},
        );
        break;
      case 'invoiceOverdue':
      case 'paymentVerified':
        openInTab(3, AppRoutes.businessInvoice, args: refId);
        break;
      case 'newMessage':
        if (refId != null && refId.isNotEmpty) {
          Navigator.of(rootContext, rootNavigator: true).pushNamed(
            AppRoutes.businessChat,
            arguments: refId,
          );
        }
        break;
      case 'verificationApproved':
      case 'verificationRejected':
        Navigator.of(rootContext, rootNavigator: true).pushNamed(
          AppRoutes.businessVerification,
        );
        break;
      default:
        switchTab(0);
        break;
    }
  }
}
