class BusinessVerificationDocument {
  final String id;
  final String title;
  final String? urduTitle;
  final String description;
  final String? urduDescription;

  const BusinessVerificationDocument({
    required this.id,
    required this.title,
    this.urduTitle,
    required this.description,
    this.urduDescription,
  });
}

class BusinessVerificationData {
  static const documents = [
    BusinessVerificationDocument(
      id: 'ntn',
      title: 'NTN Certificate',
      urduTitle: 'این ٹی این سرٹیفکیٹ',
      description: '9-digit National Tax Number',
      urduDescription: '۹ ہندسوں کا قومی ٹیکس نمبر',
    ),
    BusinessVerificationDocument(
      id: 'registration',
      title: 'Business Registration Document',
      urduTitle: 'بزنس رجسٹریشن دستاویز',
      description: 'SECP Incorporation Document',
      urduDescription: 'ایس ای سی پی رجسٹریشن دستاویز',
    ),
    BusinessVerificationDocument(
      id: 'address',
      title: 'Office Address Proof',
      urduTitle: 'دفتر کے پتے کا ثبوت',
      description: 'Utility Bill or Rent Agreement',
      urduDescription: 'یوٹیلٹی بل یا کرایہ نامہ',
    ),
    BusinessVerificationDocument(
      id: 'cnic',
      title: 'Contact Person CNIC',
      urduTitle: 'فوکل پرسن کا شناختی کارڈ',
      description: 'CNIC of Contact Person',
      urduDescription: 'رابطہ کار کا قومی شناختی کارڈ',
    ),
  ];
}