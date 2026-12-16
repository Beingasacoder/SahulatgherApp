class BusinessRegistrationModel {
  final String companyName;
  final String contactPerson;
  final String phoneNumber;
  final String businessType;
  final String ntnNumber;
  final String city;

  static const List<String> allowedBusinessTypes = [
    'Construction',
    'Cleaning',
    'Hotel or Restaurant',
    'Factory',
    'Office',
    'Other',
  ];

  const BusinessRegistrationModel({
    this.companyName = '',
    this.contactPerson = '',
    this.phoneNumber = '',
    this.businessType = 'Construction',
    this.ntnNumber = '',
    this.city = 'Lahore',
  });

  BusinessRegistrationModel copyWith({
    String? companyName,
    String? contactPerson,
    String? phoneNumber,
    String? businessType,
    String? ntnNumber,
    String? city,
  }) {
    return BusinessRegistrationModel(
      companyName: companyName ?? this.companyName,
      contactPerson: contactPerson ?? this.contactPerson,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      businessType: businessType ?? this.businessType,
      ntnNumber: ntnNumber ?? this.ntnNumber,
      city: city ?? this.city,
    );
  }
}
