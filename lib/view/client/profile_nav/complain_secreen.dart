import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/profile_nav_provider/profile_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/model/profile_nav/camplain.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/profile_nav_widget/complaint.dart';

class ComplaintScreen extends ConsumerStatefulWidget {
  const ComplaintScreen({super.key});

  @override
  ConsumerState<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends ConsumerState<ComplaintScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  File? _evidencePhoto;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _submitComplaint() {
    final strings = ref.read(appStringsProvider);
    final description = _descriptionController.text.trim();

    if (description.isEmpty) {
      _showMessage(
        strings.isUrdu
            ? 'برائے مہربانی شکایت کی تفصیل درج کریں۔'
            : 'Please enter your complaint details.',
      );
      return;
    }

    final complaint = ref.read(complaintProvider);

    // Demo submission data
    debugPrint('Booking: ${complaint.selectedBooking}');
    debugPrint('Issue: ${complaintIssues[complaint.selectedIssue].title}');
    debugPrint('Description: $description');

    _showMessage(
      strings.isUrdu
          ? 'آپ کی شکایت کامیابی کے ساتھ درج کر دی گئی ہے۔'
          : 'Your complaint has been submitted successfully.',
    );

    _descriptionController.clear();
    ref.read(complaintProvider.notifier).resetForm();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(complaintProvider);
    final bookings = ref.watch(complaintBookingsProvider);
    final issues = ref.watch(complaintIssuesProvider);
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.splashBackground,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          strings.complaints,
          style: TextStyle(
            fontSize: Responsive.fontSize(context, 18),
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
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
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      Responsive.horizontalPadding(context),
                      12,
                      Responsive.horizontalPadding(context),
                      16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Booking Dropdown
                        ComplaintLabel(strings.complainBookingPrompt),
                        const SizedBox(height: 12),

                        DropdownButtonFormField<String>(
                          value: formState.selectedBooking,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: AppColors.navy,
                          ),
                          decoration: const InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          items: bookings.map((booking) {
                            final bookingLabel = strings.isUrdu
                                ? (booking.urduTitle ?? booking.title)
                                : booking.title;
                            return DropdownMenuItem<String>(
                              value: booking.title,
                              child: Text(
                                bookingLabel,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              ref
                                  .read(complaintProvider.notifier)
                                  .selectBooking(value);
                            }
                          },
                        ),

                        SizedBox(height: Responsive.hp(context, 2.5)),

                        // Issue Type
                        ComplaintLabel(strings.issueType),
                        const SizedBox(height: 10),

                        for (int i = 0; i < issues.length; i++)
                          ComplaintIssueTile(
                            title: strings.isUrdu
                                ? (issues[i].urduTitle ?? issues[i].title)
                                : issues[i].title,
                            selected: formState.selectedIssue == i,
                            onTap: () {
                              ref
                                  .read(complaintProvider.notifier)
                                  .selectIssue(i);
                            },
                          ),

                        SizedBox(height: Responsive.hp(context, 2)),

                        // Description
                        ComplaintLabel(strings.description),
                        const SizedBox(height: 10),

                        TextField(
                          controller: _descriptionController,
                          minLines: 4,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: strings.describeIssueHint,
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),

                        SizedBox(height: Responsive.hp(context, 2)),

                        // Evidence
                        ComplaintLabel(strings.evidencePhoto),
                        const SizedBox(height: 10),

                        ComplaintUploadBox(
                          imageFile: _evidencePhoto,
                          onTap: () async {
                            final file =
                                await ImagePickerHelper.pickImageWithDialog(
                                    context);
                            if (file != null) {
                              setState(() => _evidencePhoto = file);
                            }
                          },
                          onRemove: () {
                            setState(() => _evidencePhoto = null);
                          },
                        ),

                        SizedBox(height: Responsive.hp(context, 2)),
                      ],
                    ),
                  ),
                ),

                // Submit Button
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    Responsive.horizontalPadding(context),
                    8,
                    Responsive.horizontalPadding(context),
                    16,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: Responsive.buttonHeight(context),
                    child: ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all(
                          AppColors.navy,
                        ),
                      ),
                      onPressed: _submitComplaint,
                      child: Text(
                        strings.submitComplaint,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: Responsive.fontSize(context, 16),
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
