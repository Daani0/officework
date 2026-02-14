import 'package:jwt_decoder/jwt_decoder.dart';

class LoginRequest {
  final String email;
  final String password;

  LoginRequest({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'Email': email,
        'Password': password,
      };
}

class RegisterRequest {
  final String fullName;
  final String email;
  final String phone;
  final String password;
  final String? profilePictureBase64;
  final int? specializationId;
  final int? stateId;
  final int? countryId;

  RegisterRequest({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
    this.profilePictureBase64,
    this.specializationId,
    this.stateId,
    this.countryId,
  });

  Map<String, dynamic> toJson() => {
        'FirstName': fullName,
        'Email': email,
        'Mobile': phone,
        'Password': password,
        if (profilePictureBase64 != null)
          'ProfilePictureBase64': profilePictureBase64,
        'LoginProvider': 'Email',
        if (specializationId != null) 'SpecializationId': specializationId,
        if (stateId != null) 'State': stateId,
        if (countryId != null) 'Country': countryId,
      };
}

class RegisterResponse {
  final int id;
  final String email;
  final String firstName;
  final String mobile;
  final DateTime createOn;
  final bool isActive;
  final int userRoleType;
  final String? password;
  final String? loginProvider;
  final String? profilePictureBase64;
  final String? lastName;
  final String? address;
  final String? city;
  final int? state;
  final int? country;
  final String? pincode;
  final String? timeZone;
  final String? gender;
  final int? age;
  final DateTime? dob;
  final DateTime? createdAt;
  final DateTime? modifiedDate;
  final String? createdBy;
  final String? modifiedBy;
  final int specializationId;

  RegisterResponse({
    required this.id,
    required this.email,
    required this.firstName,
    required this.mobile,
    required this.createOn,
    required this.isActive,
    required this.userRoleType,
    this.password,
    this.loginProvider,
    this.profilePictureBase64,
    this.lastName,
    this.address,
    this.city,
    this.state,
    this.country,
    this.pincode,
    this.timeZone,
    this.gender,
    this.age,
    this.dob,
    this.createdAt,
    this.modifiedDate,
    this.createdBy,
    this.modifiedBy,
    this.specializationId = 0,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return RegisterResponse(
      id: data['id'] ?? data['Id'] ?? 0,
      email: data['email'] ?? data['Email'] ?? '',
      firstName: data['firstName'] ?? data['FirstName'] ?? '',
      mobile: data['mobile'] ?? data['Mobile'] ?? '',
      createOn: data['createOn'] != null
          ? DateTime.parse(data['createOn'])
          : (data['CreateOn'] != null
              ? DateTime.parse(data['CreateOn'])
              : DateTime.now()),
      isActive: data['isActive'] ?? data['IsActive'] ?? false,
      userRoleType: data['userRoleType'] ?? data['UserRoleType'] ?? 3,
      password: data['password'] ?? data['Password'],
      loginProvider: data['loginProvider'] ?? data['LoginProvider'],
      profilePictureBase64:
          data['profilePictureBase64'] ?? data['ProfilePictureBase64'],
      lastName: data['lastName'] ?? data['LastName'],
      address: data['address'] ?? data['Address'],
      city: data['city'] ?? data['City'],
      state: data['state'] ?? data['State'],
      country: data['country'] ?? data['Country'],
      pincode: data['pincode'] ?? data['Pincode'],
      timeZone: data['timeZone'] ?? data['TimeZone'],
      gender: data['gender'] ?? data['Gender'],
      age: data['age'] ?? data['Age'],
      dob: data['dob'] != null ? DateTime.tryParse(data['dob']) : null,
      createdAt: data['createdAt'] != null
          ? DateTime.tryParse(data['createdAt'])
          : null,
      modifiedDate: data['modifiedDate'] != null
          ? DateTime.tryParse(data['modifiedDate'])
          : null,
      createdBy: data['createdBy'] ?? data['CreatedBy'],
      modifiedBy: data['modifiedBy'] ?? data['ModifiedBy'],
      specializationId:
          data['specializationId'] ?? data['SpecializationId'] ?? 0,
    );
  }
}

class LoginResponse {
  final String token;

  LoginResponse({required this.token});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final token = json['jwt'];

    if (token is String && token.isNotEmpty) {
      return LoginResponse(token: token);
    }

    throw Exception("Invalid login response format");
  }
}

class UserData {
  final int id;
  final String fullName;
  final String email;
  final String phone;
  final String? profileImage;
  final int? specializationId;
  final int? stateId;
  final int? countryId;
  final int? healthcareProfileId; // ✅ Added this field

  UserData({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.profileImage,
    this.specializationId,
    this.stateId,
    this.countryId,
    this.healthcareProfileId, // ✅ Added this field
  });

  factory UserData.fromRegisterResponse(RegisterResponse response) {
    return UserData(
      id: response.id,
      fullName: response.firstName,
      email: response.email,
      phone: response.mobile,
      profileImage: response.profilePictureBase64,
      specializationId: response.specializationId,
      stateId: response.state,
      countryId: response.country,
      healthcareProfileId: null, // Will be populated after login
    );
  }

  factory UserData.fromJwt(String token) {
    final decoded = JwtDecoder.decode(token);

    // ✅ Extract healthcareProfileId from JWT
    int? healthcareProfileId;
    final rawHealthcareId = decoded['HealthcareProfileId'] ??
        decoded['healthcareProfileId'] ??
        decoded['HealthCareProfessionalProfileId'] ??
        decoded['healthCareProfessionalProfileId'];

    if (rawHealthcareId != null) {
      healthcareProfileId = rawHealthcareId is int
          ? rawHealthcareId
          : int.tryParse(rawHealthcareId.toString());
    }

    return UserData(
      id: decoded['id'] ??
          decoded['Id'] ??
          decoded['userId'] ??
          decoded['UserId'] ??
          0,
      fullName: decoded['fullName'] ??
          decoded['FullName'] ??
          decoded['firstName'] ??
          decoded['FirstName'] ??
          decoded['name'] ??
          '',
      email: decoded['email'] ?? decoded['Email'] ?? '',
      phone: decoded['phone'] ??
          decoded['Phone'] ??
          decoded['mobile'] ??
          decoded['Mobile'] ??
          '',
      profileImage: decoded['profileImage'] ??
          decoded['ProfileImage'] ??
          decoded['profilePictureBase64'] ??
          decoded['ProfilePictureBase64'],
      healthcareProfileId: healthcareProfileId, // ✅ Add to constructor
    );
  }

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'] ?? 0,
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      profileImage: json['profileImage'],
      specializationId: json['specializationId'],
      stateId: json['stateId'],
      countryId: json['countryId'],
      healthcareProfileId: json['healthcareProfileId'], // ✅ Add here
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'profileImage': profileImage,
        'specializationId': specializationId,
        'stateId': stateId,
        'countryId': countryId,
        'healthcareProfileId': healthcareProfileId, // ✅ Add here
      };
}

class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final bool isInitialized;
  final UserData? user;
  final String? token;
  final String? errorMessage;
  final bool registrationSuccess;

  AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.isInitialized = false,
    this.user,
    this.token,
    this.errorMessage,
    this.registrationSuccess = false,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    bool? isInitialized,
    UserData? user,
    String? token,
    String? errorMessage,
    bool? registrationSuccess,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
      user: user ?? this.user,
      token: token ?? this.token,
      errorMessage: errorMessage,
      registrationSuccess: registrationSuccess ?? this.registrationSuccess,
    );
  }
}
