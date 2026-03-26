class User {
  final int? userId;
  final String userName;
  final String userEmail;
  final String? userPhone;
  final String? userPassword; // Only used for registration, never stored
  final String role; // 'user' or 'admin'
  final String? profilePhoto;
  final int? cityId;
  final bool? isVerified;
  final String? createdAt;

  User({
    this.userId,
    required this.userName,
    required this.userEmail,
    this.userPhone,
    this.userPassword,
    required this.role, // Default will be 'user'
    this.profilePhoto,
    this.cityId,
    this.isVerified,
    this.createdAt,
  });

  // From JSON (from API response)
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['user_id'],
      userName: json['user_name'] ?? '',
      userEmail: json['user_email'] ?? '',
      userPhone: json['user_phone'],
      role: json['role'] ?? 'user',
      profilePhoto: json['profile_photo'],
      cityId: json['city_id'],
      isVerified: json['is_verified'],
      createdAt: json['created_at'],
    );
  }

  // To JSON (for API requests)
  Map<String, dynamic> toJson() {
    return {
      'user_name': userName,
      'user_email': userEmail,
      'user_phone': userPhone,
      'user_password': userPassword,
      'role': role,
      'city_id': cityId,
    };
  }

  // For registration request
  Map<String, dynamic> toRegistrationJson() {
    return {
      'user_name': userName,
      'user_email': userEmail,
      'user_phone': userPhone,
      'user_password': userPassword,
      'user_password_confirmation': userPassword, // Laravel requires confirmation
      'role': role,
      'city_id': cityId,
    };
  }

  // Copy with method
  User copyWith({
    int? userId,
    String? userName,
    String? userEmail,
    String? userPhone,
    String? role,
    String? profilePhoto,
    int? cityId,
    bool? isVerified,
    String? createdAt,
  }) {
    return User(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userPhone: userPhone ?? this.userPhone,
      role: role ?? this.role,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      cityId: cityId ?? this.cityId,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}