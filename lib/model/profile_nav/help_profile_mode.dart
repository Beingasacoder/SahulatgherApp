class HelpSupportModel {
  final String title;
  final String? urduTitle;

  const HelpSupportModel({
    required this.title,
    this.urduTitle,
  });
}

const List<HelpSupportModel> supportOptions = [
  HelpSupportModel(
    title: 'Booked worker did not arrive',
    urduTitle: 'بک کیا گیا ورکر نہیں آیا',
  ),
  HelpSupportModel(
    title: 'Payment issue',
    urduTitle: 'ادائیگی کا مسئلہ',
  ),
  HelpSupportModel(
    title: 'Complaint about worker',
    urduTitle: 'ورکر کے بارے میں شکایت',
  ),
  HelpSupportModel(
    title: 'Difficulty using the app',
    urduTitle: 'ایپ استعمال کرنے میں مشکل',
  ),
];