class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
  });
}

class UserHealthcareMappingModel {
  final int id;
  final int userId;
  final int healthcareId;
  final int? clinicId;
  final bool isActive;
  final String createdOn;

  // Nested models from backend joins
  final UsersModel? user; // Patient user data
  final ClinicModel? clinic; // Clinic data
  final HealthCareProfessionalProfileModel?
      profile; // Healthcare professional profile

  UserHealthcareMappingModel({
    required this.id,
    required this.userId,
    required this.healthcareId,
    this.clinicId,
    required this.isActive,
    required this.createdOn,
    this.user,
    this.clinic,
    this.profile,
  });

  factory UserHealthcareMappingModel.fromJson(Map<String, dynamic> json) {
    return UserHealthcareMappingModel(
      id: json['id'] ?? 0,
      userId: json['userId'] ?? 0,
      healthcareId: json['healthcareId'] ?? 0,
      clinicId: json['clinicId'],
      isActive: json['isActive'] ?? true,
      createdOn: json['createdOn'] ?? DateTime.now().toIso8601String(),
      user: json['user'] != null ? UsersModel.fromJson(json['user']) : null,
      clinic:
          json['clinic'] != null ? ClinicModel.fromJson(json['clinic']) : null,
      profile: json['profile'] != null
          ? HealthCareProfessionalProfileModel.fromJson(json['profile'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'healthcareId': healthcareId,
      'clinicId': clinicId,
      'isActive': isActive,
      'createdOn': createdOn,
      if (user != null) 'user': user!.toJson(),
      if (clinic != null) 'clinic': clinic!.toJson(),
      if (profile != null) 'profile': profile!.toJson(),
    };
  }
}

/// User model - represents patient user data
/// Matches C# backend: UsersModel (NOT UserModel)
class UsersModel {
  final int id;
  final String? email;
  final String? firstName;
  final String? lastName;
  final String? mobile;
  final String? gender;

  UsersModel({
    required this.id,
    this.email,
    this.firstName,
    this.lastName,
    this.mobile,
    this.gender,
  });

  factory UsersModel.fromJson(Map<String, dynamic> json) {
    return UsersModel(
      id: json['id'] ?? 0,
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      mobile: json['mobile'],
      gender: json['gender'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'mobile': mobile,
      'gender': gender,
    };
  }

  /// Helper getter for full name
  String get fullName => '${firstName ?? ''} ${lastName ?? ''}'.trim();
}

/// Clinic model - represents clinic data
/// Matches C# backend: ClinicModel
class ClinicModel {
  final int id;
  final String? clinicName;
  final String? city;
  final String? state;
  final String? phone;

  ClinicModel({
    required this.id,
    this.clinicName,
    this.city,
    this.state,
    this.phone,
  });

  factory ClinicModel.fromJson(Map<String, dynamic> json) {
    return ClinicModel(
      id: json['id'] ?? 0,
      clinicName: json['clinicName'],
      city: json['city'],
      state: json['state'],
      phone: json['phone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clinicName': clinicName,
      'city': city,
      'state': state,
      'phone': phone,
    };
  }
}

class HealthCareProfessionalProfileModel {
  final int id;
  final String? qualification;
  final int? experienceYears;
  final int? healthcareProfessionalsId;
  final int? userId;
  final double? consultationFee;
  final double? rating;
  final int? totalReviews;
  final bool isActive;

  // New fields from API
  final String? profilePhoto;
  final String? about;
  final bool? isVerified;

  HealthCareProfessionalProfileModel({
    required this.id,
    this.qualification,
    this.experienceYears,
    this.healthcareProfessionalsId,
    this.userId,
    this.consultationFee,
    this.rating,
    this.totalReviews,
    required this.isActive,
    this.profilePhoto,
    this.about,
    this.isVerified,
  });

  factory HealthCareProfessionalProfileModel.fromJson(
      Map<String, dynamic> json) {
    return HealthCareProfessionalProfileModel(
      id: json['id'] ?? 0,
      qualification: json['qualification'],
      experienceYears: json['experienceYears'],
      healthcareProfessionalsId: json['healthcareProfessionalsId'],
      userId: json['userId'],
      consultationFee: (json['consultationFee'] as num?)?.toDouble(),
      rating: (json['rating'] as num?)?.toDouble(),
      totalReviews: json['totalReviews'],
      isActive: json['isActive'] ?? true,
      profilePhoto: json['profilePhoto'],
      about: json['about'],
      isVerified: json['isVerified'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'qualification': qualification,
      'experienceYears': experienceYears,
      'healthcareProfessionalsId': healthcareProfessionalsId,
      'userId': userId,
      'consultationFee': consultationFee,
      'rating': rating,
      'totalReviews': totalReviews,
      'isActive': isActive,
      'profilePhoto': profilePhoto,
      'about': about,
      'isVerified': isVerified,
    };
  }
}
