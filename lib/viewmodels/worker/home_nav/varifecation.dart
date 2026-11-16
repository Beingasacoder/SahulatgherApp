import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/worker/onboarding/worker_certifecate_upload.dart';
import 'package:sahulatgher/models/worker/onboarding/worker_verification.dart';
import 'package:sahulatgher/theme/app_color.dart';

class WorkerVerificationNotifier
    extends Notifier<List<WorkerVerificationDocument>> {
  @override
  List<WorkerVerificationDocument> build() {
    return const [
      WorkerVerificationDocument(
        id: '1',
        title: 'CNIC Front',
        urduTitle: 'شناختی کارڈ (سامنے والا حصہ)',
        date: '12 Jul 2024',
        urduDate: '12 جولائی 2024',
        status: VerificationStatus.pending,
      ),
      WorkerVerificationDocument(
        id: '2',
        title: 'CNIC Back',
        urduTitle: 'شناختی کارڈ (پیچھے والا حصہ)',
        date: '12 Jul 2024',
        urduDate: '12 جولائی 2024',
        status: VerificationStatus.pending,
      ),
      WorkerVerificationDocument(
        id: '3',
        title: 'Police Character Certificate',
        urduTitle: 'پولیس کیریکٹر سرٹیفکیٹ',
        date: '15 Jul 2024',
        urduDate: '15 جولائی 2024',
        status: VerificationStatus.underReview,
      ),
      WorkerVerificationDocument(
        id: '4',
        title: 'Selfie / Liveness',
        urduTitle: 'سیلفی / تصدیقی تصویر',
        date: '12 Jul 2024',
        urduDate: '12 جولائی 2024',
        status: VerificationStatus.pending,
      ),
      WorkerVerificationDocument(
        id: '5',
        title: 'Skill Certificate',
        urduTitle: 'ہنر مندی کا سرٹیفکیٹ',
        date: 'Awaiting upload',
        urduDate: 'اپلوڈ کا انتظار',
        status: VerificationStatus.uploadRequired,
      ),
    ];
  }

  void updateDocumentStatus(
    String id,
    VerificationStatus status, {
    String? date,
  }) {
    state = [
      for (final document in state)
        if (document.id == id)
          document.copyWith(status: status, date: date)
        else
          document,
    ];
  }
}

final workerVerificationProvider =
    NotifierProvider<
      WorkerVerificationNotifier,
      List<WorkerVerificationDocument>
    >(WorkerVerificationNotifier.new);

//

class WorkerCertificateNotifier extends Notifier<List<WorkerCertificateModel>> {
  @override
  List<WorkerCertificateModel> build() {
    return const [
      WorkerCertificateModel(
        id: '1',
        title: 'Electrician License',
        subtitle: 'Verified',
        icon: Icons.article_outlined,
        iconColor: AppColors.green,
        isVerified: true,
      ),
      WorkerCertificateModel(
        id: '2',
        title: 'Experience Letter',
        subtitle: 'No file selected',
        icon: Icons.description_outlined,
        iconColor: AppColors.navy,
        canUpload: true,
      ),
      WorkerCertificateModel(
        id: '3',
        title: 'Training Certificate',
        subtitle: 'No file selected',
        icon: Icons.workspace_premium_outlined,
        iconColor: AppColors.navy,
        canUpload: true,
      ),
    ];
  }
}

final workerCertificateProvider =
    NotifierProvider<
      WorkerCertificateNotifier,
      List<WorkerCertificateModel>
    >(WorkerCertificateNotifier.new);
