class UserErrorMessages {
  UserErrorMessages._();

  static const String incorrectPassword =
      "Incorrect password. Please try again.";

  static const String invalidCredentials =
      "Invalid login details. Please check and try again.";

  static const String emailAlreadyRegistered =
      "This email is already registered. Please log in instead.";

  static const String userNotFound = "No account found with this email.";

  static const String invalidEmail = "Please enter a valid email address.";

  static const String weakPassword =
      "Password is too weak. Please use a stronger password.";
  static const String validationError =
      "Please check your input and try again.";

  //  Authorization Errors
  static const String unauthorized =
      "You are not authorized to perform this action.";

  static const String forbidden = "You don’t have permission to access this.";

  //  Network / Server Errors (5xx)
  static const String serverError = "Server error. Please try again later.";

  static const String serviceUnavailable =
      "Service is temporarily unavailable. Please try again later.";

  static const String requestTimeout =
      "Request timed out. Please check your internet connection.";

  static const String noInternet =
      "No internet connection. Please check your network.";
  static const String tooManyRequests =
      "Too many attempts. Please try again later.";
  static const String sessionExpired =
      "Your session has expired. Please log in again.";
  static const String accountInactive =
      "Your account is inactive. Please contact support.";
  static const String invalidOtp = "Invalid otp .Please try again.";
  static const String otpSendFailed = "Failed to send OTP. Please try again.";
  static const String cancel = "The request was cancelled";
  static const String badCertificate =
      "Cannot verify the server's security certificate. The connection is not secure.";
  static const String unknown = "Unknow error occcured . Please try again.";

  //  Fallback
  static const String somethingWentWrong =
      "Something went wrong. Please try again.";
}
