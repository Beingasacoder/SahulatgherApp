class BusinessVerificationDocument {
  final String id; // secp | addressProof | contactCnic | ntnCertificate
  final String title;
  final String? urduTitle;
  final String description;
  final String? urduDescription;
  final bool isRequired;

  const BusinessVerificationDocument({
    required this.id,
    required this.title,
    this.urduTitle,
    required this.description,
    this.urduDescription,
    this.isRequired = true,
  });
}

class BusinessVerificationData {
  static const documents = [
    BusinessVerificationDocument(
      id: 'ntnCertificate',
      title: 'NTN Certificate',
      urduTitle: 'این ٹی این سرٹیفکیٹ',
      description: '9-digit National Tax Number (Optional)',
      urduDescription: '۹ ہندسوں کا قومی ٹیکس نمبر (اختیاری)',
      isRequired: false,
    ),
    BusinessVerificationDocument(
      id: 'secp',
      title: 'Business Registration Document',
      urduTitle: 'بزنس رجسٹریشن دستاویز',
      description: 'SECP Incorporation Document',
      urduDescription: 'ایس ای سی پی رجسٹریشن دستاویز',
      isRequired: true,
    ),
    BusinessVerificationDocument(
      id: 'addressProof',
      title: 'Office Address Proof',
      urduTitle: 'دفتر کے پتے کا ثبوت',
      description: 'Utility Bill or Rent Agreement',
      urduDescription: 'یوٹیلٹی بل یا کرایہ نامہ',
      isRequired: true,
    ),
    BusinessVerificationDocument(
      id: 'contactCnic',
      title: 'Contact Person CNIC',
      urduTitle: 'فوکل پرسن کا شناختی کارڈ',
      description: 'CNIC of Contact Person',
      urduDescription: 'رابطہ کار کا قومی شناختی کارڈ',
      isRequired: true,
    ),
  ];
}
