import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/core/utils/suspension_helper.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/views/widgets/common/network_photo_gallery.dart';
import 'package:sahulatgher/views/worker/dashbord/profile/profile_edit.dart';
import 'package:sahulatgher/viewmodels/worker/verification/verification_provider.dart';

class WorkerMeraProfileScreen extends ConsumerWidget {
  const WorkerMeraProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final worker = ref.watch(currentWorkerProfileProvider).value;
    final userProfile = ref.watch(currentUserProfileProvider).value;

    final profileName = userProfile?.name?.trim();
    final workerProfileName = worker?.name.trim();

    final workerName =
        (workerProfileName != null && workerProfileName.isNotEmpty)
            ? workerProfileName
            : (profileName != null && profileName.isNotEmpty
                ? profileName
                : (isUrdu ? 'کاریگر' : 'Worker'));

    final workerProf = worker?.profession.trim();
    final workerProfession = (workerProf != null && workerProf.isNotEmpty)
        ? workerProf
        : (isUrdu ? 'کاریگر' : 'Worker');

    final professionSubtitle = workerProfession;

    final experienceYears = worker?.experienceYears ?? 0;

    final visitFee = (worker != null && worker.visitFee > 0)
        ? worker.visitFee.toInt()
        : (worker != null && worker.dailyRate > 0
            ? worker.dailyRate.toInt()
            : 0);

    final profileCity = userProfile?.city?.trim();
    final workerCity = worker?.city.trim();
    final city = (workerCity != null && workerCity.isNotEmpty)
        ? workerCity
        : (profileCity != null && profileCity.isNotEmpty
            ? profileCity
            : (isUrdu ? 'شہر دستیاب نہیں' : 'City not set'));

    final workerBio = worker?.bio?.trim();
    final bio = (workerBio != null && workerBio.isNotEmpty)
        ? workerBio
        : (isUrdu ? 'ابھی کوئی تعارف شامل نہیں' : 'No bio added yet');

    final workerSkills = worker?.skills;
    final skills = (workerSkills != null && workerSkills.isNotEmpty)
        ? workerSkills
        : (worker?.categoryIds ?? const <String>[]);

    final workerPic = worker?.profilePicUrl?.trim();
    final userPic = userProfile?.photoUrl?.trim();
    final profilePic = (workerPic != null && workerPic.isNotEmpty)
        ? workerPic
        : (userPic != null && userPic.isNotEmpty ? userPic : null);
    final hasProfilePic = profilePic != null && profilePic.isNotEmpty;

    final verifState = ref.watch(workerVerificationStateProvider).value;
    final verificationStatus =
        verifState?.status ?? worker?.verificationStatus ?? 'unverified';
    final isSuspended = isAccountSuspended(
      userStatus: userProfile?.status,
      workerStatus: worker?.status,
    );
    final isVerified = !isSuspended &&
        (verifState?.isApproved == true ||
            worker?.isVerified == true ||
            verificationStatus.toLowerCase() == 'verified' ||
            verificationStatus.toLowerCase() == 'approved');
    final isPending = !isSuspended &&
        !isVerified &&
        (verifState?.isSubmittedOrInReview == true ||
            verificationStatus.toLowerCase() == 'submitted' ||
            verificationStatus.toLowerCase() == 'inreview' ||
            verificationStatus.toLowerCase() == 'pending' ||
            verificationStatus.toLowerCase() == 'under_review');
    final isRejected = !isSuspended &&
        !isVerified &&
        !isPending &&
        (verificationStatus.toLowerCase() == 'rejected');

    final Color badgeColor = isSuspended
        ? const Color(0xFFB91C1C)
        : (isVerified
            ? const Color(0xFF15803D)
            : (isPending
                ? const Color(0xFFD97706)
                : (isRejected
                    ? const Color(0xFFDC2626)
                    : const Color(0xFF64748B))));

    final String badgeText = isSuspended
        ? (isUrdu ? 'مستقل طور پر معطل' : 'Permanently Suspended')
        : (isVerified
            ? (isUrdu ? 'تصدیق شدہ' : 'Verified')
            : (isPending
                ? (isUrdu ? 'زیر جائزہ' : 'Under Review')
                : (isRejected
                    ? (isUrdu
                        ? 'مسترد شدہ (دوبارہ بھیجیں)'
                        : 'Rejected (Re-upload)')
                    : (isUrdu ? 'غیر تصدیق شدہ' : 'Not Verified'))));

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            // Top Dark Navy Header matching Screenshot 1
            Container(
              width: double.infinity,
              color: AppColors.splashBackground,
              padding: EdgeInsets.only(
                top: MediaQuery.paddingOf(context).top + 10,
                bottom: 22,
              ),
              child: Column(
                children: [
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(width: 40),
                        Text(
                          isUrdu ? 'میرا پروفائل' : 'My Profile',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.workerSettings,
                            );
                          },
                          splashRadius: 22,
                          icon: const Icon(
                            Icons.settings_outlined,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Avatar with circular border & tap to edit
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.workerProfileEdit,
                      );
                    },
                    child: Stack(
                      children: [
                        Container(
                          width: 86,
                          height: 86,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            color: const Color(0xFF28486A),
                            image: hasProfilePic
                                ? DecorationImage(
                                    image: NetworkImage(profilePic),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: !hasProfilePic
                              ? Center(
                                  child: Text(
                                    workerName.trim().isNotEmpty
                                        ? workerName.trim()[0].toUpperCase()
                                        : 'W',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 34,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.green,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.edit_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Worker Name
                  Text(
                    workerName,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Profession Subtitle
                  Text(
                    professionSubtitle,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: Color(0xFF94A3B8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Clickable Verification Badge
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: isSuspended
                          ? null
                          : () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.workerVerification,
                              );
                            },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x22000000),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isVerified
                                  ? Icons.verified_rounded
                                  : (isPending
                                      ? Icons.hourglass_top_rounded
                                      : Icons.shield_outlined),
                              color: Colors.white,
                              size: 15,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              badgeText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 18,
                    ),
                    children: [
                      // 3 Stat Cards Row
                      Row(
                        children: [
                          Expanded(
                            child: _buildProfileStatCard(
                              label: isUrdu ? 'تجربہ' : 'Experience',
                              value:
                                  '$experienceYears ${isUrdu ? 'سال' : 'Year'}',
                              valueColor: AppColors.navy,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildProfileStatCard(
                              label:
                                  isUrdu ? 'ریٹ (وزٹ فیس)' : 'Rate (Visit Fee)',
                              value: 'Rs $visitFee',
                              valueColor: const Color(0xFFEA580C),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildProfileStatCard(
                              label: isUrdu ? 'شہر' : 'City',
                              value: city,
                              valueColor: AppColors.navy,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Mera Taaruf Section
                      Text(
                        isUrdu ? 'میرا تعارف' : 'About me ',
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 8),

                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Text(
                          bio,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: Color(0xFF334155),
                            height: 1.45,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Maharat (Skills) Section
                      Text(
                        isUrdu ? 'مہارت (Skills)' : ' Skills',
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 10),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: skills.map((skill) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: const Color(0xFFBFDBFE)),
                            ),
                            child: Text(
                              skill,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1D4ED8),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 24),

                      // Work Portfolio Section
                      Text(
                        isUrdu ? 'کام کا پورٹ فولیو' : 'Work Portfolio',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Builder(
                        builder: (context) {
                          final portfolioUrls = (worker?.portfolio ?? const [])
                              .map((item) =>
                                  (item['url'] ?? item['imageUrl'] ?? '')
                                      .toString()
                                      .trim())
                              .where((u) => u.isNotEmpty)
                              .toList();
                          if (portfolioUrls.isEmpty) {
                            return Text(
                              isUrdu
                                  ? 'ابھی کوئی پورٹ فولیو تصویر شامل نہیں کی گئی۔'
                                  : 'No portfolio photos added yet.',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textGrey,
                              ),
                            );
                          }
                          return NetworkPhotoGallery(
                            urls: portfolioUrls,
                            itemSize: 88,
                          );
                        },
                      ),

                      const SizedBox(height: 28),

                      // Profile Tabdeel Karein (Edit Profile) Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const WorkerProfileEditScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.splashBackground,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            isUrdu ? 'پروفائل تبدیل کریں' : 'Edit Profile',
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Skill Certification Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.workerVerification,
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: Color(0xFF1D4ED8),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(
                            Icons.verified_outlined,
                            color: Color(0xFF1D4ED8),
                            size: 20,
                          ),
                          label: Text(
                            isUrdu
                                ? 'مہارت اور اسناد اپلوڈ کریں'
                                : 'Skill & CNIC Certification',
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1D4ED8),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileStatCard({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
