class TruecallerProfile {
  const TruecallerProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    this.email,
    this.picture,
    this.countryCode,
    this.phoneVerified,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String? email;
  final String? picture;
  final String? countryCode;
  final bool? phoneVerified;

  String get fullName {
    final parts = [firstName, lastName].where((part) => part.isNotEmpty);
    return parts.join(' ');
  }

  factory TruecallerProfile.fromJson(Map<String, dynamic> json) {
    return TruecallerProfile(
      id: json['sub'] as String? ?? json['id'] as String? ?? '',
      firstName: json['given_name'] as String? ?? json['firstName'] as String? ?? '',
      lastName: json['family_name'] as String? ?? json['lastName'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? json['phoneNumber'] as String? ?? '',
      email: json['email'] as String?,
      picture: json['picture'] as String?,
      countryCode: json['phone_number_country_code'] as String? ?? json['countryCode'] as String?,
      phoneVerified: json['phone_number_verified'] as bool? ?? json['phoneVerified'] as bool?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'phoneNumber': phoneNumber,
        if (email != null) 'email': email,
        if (picture != null) 'picture': picture,
        if (countryCode != null) 'countryCode': countryCode,
        if (phoneVerified != null) 'phoneVerified': phoneVerified,
      };
}
