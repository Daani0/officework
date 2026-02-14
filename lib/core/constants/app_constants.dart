class ApiConstants {
  // Base URL
  static const String baseUrl = "https://devbookehealthapi.com/api";
  // static const String baseUrl = "http://192.168.1.9:5151/api";
  static const String clientId =
      '393738541430-s35p72ardh8srlbmojk7v3ciimitut44.apps.googleusercontent.com';
  // Auth Endpoints
  static const String login = '/MHealthcareAuth/login';
  static const String register = '/MHealthcareAuth/register';
  static const String googleLogin = '/MHealthcareAuth/googlelogin';
  static const String sendOtp = '/MOtp/send';
  static const String verifyOtp = '/MOtp/verify';
  static const String requestPasswordOtp =
      '/MHealthCarePasswordRecovery/request-otp';
  static const String confirmPasswordOtp =
      '/MHealthCarePasswordRecovery/confirm-otp';
  static const String passwordRecovery =
      '/MHealthCarePasswordRecovery/change-password';
  static const String logout = '/MHealthcareAuth/logout';
  static const String healthcareProSchedule = '/MHealthcareProSchedule';
  // Timeout durations
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // Headers
  static const String contentType = 'application/json';
  static const String accept = 'application/json';

  // ================= PROFILE =================

  /// Fetch logged-in user's profile data
  static const String getHealthcareProfile = '/MHealthCareProfessionalProfile';
  static const String getProfile = '/MHealthCareAuth';
  static const String updatehealthcareProfile =
      '/MHealthCareProfessionalProfile/update';

  /// Update profile details (Update Profile button)
  static const String updateProfile = '/MHealthCareAuth/update';

  /// Update profile picture
  static const String updateProfileImage =
      '/MHealthcareProfile/update-profile-image';
  //  edit Details
  static const String editDetails = '/MHealthcareProfile/edit';
}
