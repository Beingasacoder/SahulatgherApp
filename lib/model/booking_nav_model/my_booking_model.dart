class MyBookingModel {
  final String title;
  final String urduTitle;
  final String name;
  final String initial;
  final String date;
  final String urduDate;
  final String time;
  final String location;
  final String urduLocation;
  final String status;
  final String urduStatus;

  const MyBookingModel({
    required this.title,
    required this.urduTitle,
    required this.name,
    required this.initial,
    required this.date,
    required this.urduDate,
    required this.time,
    required this.location,
    required this.urduLocation,
    required this.status,
    required this.urduStatus,
  });
}

const List<MyBookingModel> demoBookings = [
  MyBookingModel(
    title: 'Complete House Wiring',
    urduTitle: 'گھر کی مکمل وائرنگ',
    name: 'Muhammad Asif',
    initial: 'MA',
    date: 'Tomorrow, 5 Sep',
    urduDate: 'کل، 5 ستمبر',
    time: '10:00 AM',
    location: 'DHA Phase 5, Lahore',
    urduLocation: 'ڈی ایچ اے فیز 5، لاہور',
    status: 'Pending',
    urduStatus: 'زیر التواء',
  ),
  MyBookingModel(
    title: 'AC Service & Gas Refill',
    urduTitle: 'اے سی سروس اور گیس فلنگ',
    name: 'Zafar Iqbal',
    initial: 'ZI',
    date: '7 Sep',
    urduDate: '7 ستمبر',
    time: '2:00 PM',
    location: 'Gulberg, Lahore',
    urduLocation: 'گلبرگ، لاہور',
    status: 'Pending',
    urduStatus: 'زیر التواء',
  ),
  MyBookingModel(
    title: 'Plumbing Leakage Fix',
    urduTitle: 'پلمبنگ لیکیج مرمت',
    name: 'Saqib Khan',
    initial: 'SK',
    date: '8 Sep',
    urduDate: '8 ستمبر',
    time: '11:30 AM',
    location: 'Johar Town, Lahore',
    urduLocation: 'جوہر ٹاؤن، لاہور',
    status: 'Pending',
    urduStatus: 'زیر التواء',
  ),
  MyBookingModel(
    title: 'Kitchen Tile Replacement',
    urduTitle: 'کچن ٹائلز کی تبدیلی',
    name: 'Ahmed Ali',
    initial: 'AA',
    date: '9 Sep',
    urduDate: '9 ستمبر',
    time: '9:00 AM',
    location: 'Model Town, Lahore',
    urduLocation: 'ماڈل ٹاؤن، لاہور',
    status: 'Pending',
    urduStatus: 'زیر التواء',
  ),
  MyBookingModel(
    title: 'Ceiling Fan Installation',
    urduTitle: 'چھت کے پنکھے کی فٹنگ',
    name: 'Imran Sheikh',
    initial: 'IS',
    date: '10 Sep',
    urduDate: '10 ستمبر',
    time: '12:00 PM',
    location: 'Cantt, Lahore',
    urduLocation: 'کینٹ، لاہور',
    status: 'Ongoing',
    urduStatus: 'جاری',
  ),
];
