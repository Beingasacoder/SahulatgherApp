import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/viewmodels/home/provider.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/post_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart';
import 'package:sahulatgher/views/widgets/post_widget.dart';

class JobPostScreen extends ConsumerStatefulWidget {
  const JobPostScreen({super.key});

  @override
  ConsumerState<JobPostScreen> createState() => _JobPostScreenState();
}

class _JobPostScreenState extends ConsumerState<JobPostScreen> {
  File? _photo1;
  File? _photo2;

  @override
  Widget build(BuildContext context) {
    final job = ref.watch(jobPostProvider);
    final notifier = ref.read(jobPostProvider.notifier);
    final strings = ref.watch(appStringsProvider);

    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          strings.postJob,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_horiz, color: Colors.white),
          ),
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
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category Dropdown
                        const JobSectionTitle(title: 'Service Category'),

                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: job.category,
                              isExpanded: true,
                              items: jobCategories
                                  .map(
                                    (category) => DropdownMenuItem(
                                      value: category,
                                      child: Text(category),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  notifier.selectCategory(value);
                                }
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Title
                        const JobSectionTitle(title: 'Job Title'),

                        TextField(
                          onChanged: notifier.updateTitle,
                          decoration: const InputDecoration(
                            hintText: 'e.g. Need home electrical wiring repair',
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Description
                        const JobSectionTitle(
                          title: 'Job Description',
                        ),

                        TextField(
                          onChanged: notifier.updateDescription,
                          minLines: 5,
                          maxLines: 5,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            hintText: 'Describe the work you need...',
                            alignLabelWithHint: true,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Photos
                        const JobSectionTitle(
                          title: 'Photos (Optional)',
                          muted: true,
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: JobPhotoBox(
                                imageFile: _photo1,
                                onTap: () async {
                                  final file = await ImagePickerHelper.pickImageWithDialog(context);
                                  if (file != null) {
                                    setState(() => _photo1 = file);
                                  }
                                },
                                onRemove: () {
                                  setState(() => _photo1 = null);
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: JobPhotoBox(
                                imageFile: _photo2,
                                onTap: () async {
                                  final file = await ImagePickerHelper.pickImageWithDialog(context);
                                  if (file != null) {
                                    setState(() => _photo2 = file);
                                  }
                                },
                                onRemove: () {
                                  setState(() => _photo2 = null);
                                },
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                // Fixed Submit Button
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    hPad,
                    10,
                    hPad,
                    10,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(
                        color: AppColors.border,
                      ),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      height: Responsive.buttonHeight(context),
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final jobData = ref.read(jobPostProvider);
                          final bookingVM =
                              ref.read(bookingViewModelProvider.notifier);
                          final clientProfile = ref.read(currentUserProfileProvider).value;
                          final clientName = (clientProfile?.name != null && clientProfile!.name!.trim().isNotEmpty)
                              ? clientProfile.name!.trim()
                              : 'Client';
                          await bookingVM.createBooking(
                            service: jobData.category.isNotEmpty
                                ? jobData.category
                                : 'General Service',
                            address: 'Lahore, Pakistan',
                            date: DateTime.now().toString().split(' ')[0],
                            time: 'Standard Time',
                            clientName: clientName,
                            notes: jobData.title.isNotEmpty
                                ? '${jobData.title}: ${jobData.description}'
                                : 'Job posted from app',
                          );

                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Job posted successfully!'),
                              backgroundColor: AppColors.green,
                            ),
                          );
                          Navigator.of(context, rootNavigator: true).pushNamed(
                            AppRoutes.clientBookingSuccess,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Post Job',
                          style: TextStyle(
                            fontSize: Responsive.fontSize(context, 15),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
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
