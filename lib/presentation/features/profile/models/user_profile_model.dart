import 'package:flutter/material.dart';

class UserProfileModel {
  // ===== Doctor profile fields =====
  final int id;
  final int? userId;
  final int? healthcareProfessionalsId;
  final String? qualification;
  final int? specializationId;
  final int? experienceYears;
  final String? registrationNumber;
  final String? registrationCouncil;
  final double? consultationFee;
  final String? profilePhoto;
  final String? about;
  final double? rating;
  final int? totalReviews;
  final bool? isActive;
  final bool? isVerified;

  // ===== Nested user =====
  final DoctorUserModel? user;

  UserProfileModel({
    required this.id,
    this.userId,
    this.healthcareProfessionalsId,
    this.qualification,
    this.specializationId,
    this.experienceYears,
    this.registrationNumber,
    this.registrationCouncil,
    this.consultationFee,
    this.profilePhoto,
    this.about,
    this.rating,
    this.totalReviews,
    this.isActive,
    this.isVerified,
    this.user,
  });

// ================= CLINIC COMPLETION LOGIC =================
  bool get isClinicCompleted {
    return (qualification != null && qualification!.trim().isNotEmpty) &&
        (experienceYears != null && experienceYears! > 0) &&
        (registrationNumber != null && registrationNumber!.trim().isNotEmpty) &&
        (registrationCouncil != null &&
            registrationCouncil!.trim().isNotEmpty) &&
        (consultationFee != null && consultationFee! > 0) &&
        (about != null && about!.trim().isNotEmpty);
  }

// ================= PROFILE PROGRESS LOGIC =================
  int get profileProgress {
    int progress = 60;
    debugPrint("🔎 isVerified: $isVerified");
    debugPrint("🔎 isClinicCompleted: $isClinicCompleted");

    if (isVerified == true) {
      progress += 30;
    }

    if (isClinicCompleted) {
      progress += 10;
    }

    return progress.clamp(0, 100);
  }

  /// Dummy fallback (safe for UI preview)
  factory UserProfileModel.empty() {
    return UserProfileModel(
      id: 0,
      qualification: "MBBS",
      experienceYears: 5,
      consultationFee: 500,
      rating: 4.5,
      totalReviews: 100,
      isActive: true,
      isVerified: true,
      user: DoctorUserModel.empty(),
    );
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      userId: json['userId'],
      healthcareProfessionalsId: json['healthcareProfessionalsId'],
      qualification: json['qualification'],
      specializationId: json['specializationId'],
      experienceYears: json['experienceYears'] != null
          ? int.tryParse(json['experienceYears'].toString())
          : null,
      registrationNumber: json['registrationNumber'],
      registrationCouncil: json['registrationCouncil'],
      consultationFee: (json['consultationFee'] as num?)?.toDouble(),
      profilePhoto: json['profilePhoto'],
      about: json['about'],
      rating: (json['rating'] as num?)?.toDouble(),
      totalReviews: json['totalReviews'],
      isActive: json['isActive'],
      isVerified: json['isVerified'],
      user:
          json['user'] != null ? DoctorUserModel.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = {
      "id": id,
      "userId": userId,
      "healthcareProfessionalsId": healthcareProfessionalsId,
      "qualification": qualification,
      "specializationId": specializationId,
      "experienceYears": experienceYears,
      "registrationNumber": registrationNumber,
      "registrationCouncil": registrationCouncil,
      "consultationFee": consultationFee,
      "profilePhoto": profilePhoto,
      "about": about,
      "user": user?.toJson(),
    };

    /// 🚨 Prevents DB wipe on PATCH
    map.removeWhere((key, value) => value == null || value == "");

    return map;
  }

  UserProfileModel copyWith({
    int? id,
    int? userId,
    int? healthcareProfessionalsId,
    String? qualification,
    int? specializationId,
    int? experienceYears,
    String? registrationNumber,
    String? registrationCouncil,
    double? consultationFee,
    String? profilePhoto,
    String? about,
    double? rating,
    int? totalReviews,
    bool? isActive,
    bool? isVerified,
    DoctorUserModel? user,
  }) {
    return UserProfileModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      healthcareProfessionalsId:
          healthcareProfessionalsId ?? this.healthcareProfessionalsId,
      qualification: qualification ?? this.qualification,
      specializationId: specializationId ?? this.specializationId,
      experienceYears: experienceYears ?? this.experienceYears,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      registrationCouncil: registrationCouncil ?? this.registrationCouncil,
      consultationFee: consultationFee ?? this.consultationFee,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      about: about ?? this.about,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      isActive: isActive ?? this.isActive,
      isVerified: isVerified ?? this.isVerified,
      user: user ?? this.user,
    );
  }
}

class DoctorUserModel {
  final int id;
  final String? email;
  final String? firstName;
  final String? lastName;
  final String? gender;
  final String? age;
  final String? dob;
  final String? mobile;
  final String? address;

  // ✅ FIXED: now integers (nullable)
  final int? city;
  final int? state;
  final int? country;

  final String? profilePictureBase64;
  final bool? isActive;

  DoctorUserModel({
    required this.id,
    this.email,
    this.firstName,
    this.lastName,
    this.gender,
    this.age,
    this.dob,
    this.mobile,
    this.address,
    this.city,
    this.state,
    this.country,
    this.profilePictureBase64,
    this.isActive,
  });

  String? get profilePhoto => profilePictureBase64;

  factory DoctorUserModel.empty() {
    return DoctorUserModel(
      id: 0,
      firstName: "Doctor",
      lastName: "Name",
      gender: "female",
      age: "30",
      isActive: true,
    );
  }

  DoctorUserModel copyWith({
    int? id,
    String? email,
    String? firstName,
    String? lastName,
    String? gender,
    String? age,
    String? dob,
    String? mobile,
    String? address,
    int? city,
    int? state,
    int? country,
    String? profilePictureBase64,
    bool? isActive,
  }) {
    return DoctorUserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      dob: dob ?? this.dob,
      mobile: mobile ?? this.mobile,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      profilePictureBase64: profilePictureBase64 ?? this.profilePictureBase64,
      isActive: isActive ?? this.isActive,
    );
  }

  factory DoctorUserModel.fromJson(Map<String, dynamic> json) {
    return DoctorUserModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      gender: json['gender'],
      age: json['age']?.toString(),
      dob: json['dob'],
      mobile: json['mobile'],
      address: json['address'],

      // ✅ SAFE INT PARSING
      city: json['city'] is int
          ? json['city']
          : int.tryParse(json['city']?.toString() ?? ''),

      state: json['state'] is int
          ? json['state']
          : int.tryParse(json['state']?.toString() ?? ''),

      country: json['country'] is int
          ? json['country']
          : int.tryParse(json['country']?.toString() ?? ''),

      profilePictureBase64: json['profilePictureBase64'],
      isActive: json['isActive'],
    );
  }

  Map<String, dynamic> toJson() {
    final map = {
      "id": id,
      "email": email,
      "firstName": firstName,
      "lastName": lastName,
      "gender": gender,
      "age": age,
      "dob": dob,
      "mobile": mobile,
      "address": address,

      // ✅ Now sends integers
      "city": city,
      "state": state,
      "country": country,

      "profilePictureBase64": profilePictureBase64,
    };

    map.removeWhere((key, value) => value == null || value == "");

    return map;
  }
}
