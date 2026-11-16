class ComplaintModel {
  final String title;
  final String? urduTitle;

  const ComplaintModel({required this.title, this.urduTitle});
}

const List<ComplaintModel> complaintBookings = [
  ComplaintModel(
    title: 'Maid Service (Fatima Bibi) - Oct 24',
    urduTitle: 'ملازمہ سروس (فاطمہ بی بی) - 24 اکتوبر',
  ),
  ComplaintModel(
    title: 'Electrician (Muhammad Ali) - Oct 20',
    urduTitle: 'الیکٹریشن (محمد علی) - 20 اکتوبر',
  ),
  ComplaintModel(
    title: 'Plumber (Usman Khan) - Oct 12',
    urduTitle: 'پلمبر (عثمان خان) - 12 اکتوبر',
  ),
];

const List<ComplaintModel> complaintIssues = [
  ComplaintModel(title: 'Late Arrival', urduTitle: 'دیر سے آمد'),
  ComplaintModel(title: 'Poor Quality', urduTitle: 'غیر معیاری کام'),
  ComplaintModel(title: 'Overcharging', urduTitle: 'اضافی چارجز'),
  ComplaintModel(title: 'Misconduct', urduTitle: 'نامناسب رویہ'),
];
