import 'user_error_messages.dart';

class ErrorHandler {
  ErrorHandler._();

  static String getMessage({
    required int statusCode,
    String? apiErrorCode,
  }) {
    switch (statusCode) {
      // -------- 4xx --------
      case 400:
        return _handleBadRequest(apiErrorCode);

      case 401:
        return UserErrorMessages.sessionExpired;

      case 403:
        return UserErrorMessages.forbidden;

      case 404:
        return UserErrorMessages.userNotFound;

      case 405:
      case 406:
      case 415:
        return UserErrorMessages.validationError;

      case 408:
        return UserErrorMessages.requestTimeout;

      case 409:
        return UserErrorMessages.emailAlreadyRegistered;

      case 410:
        return UserErrorMessages.sessionExpired;

      case 422:
        return UserErrorMessages.invalidCredentials;

      case 429:
        return UserErrorMessages.tooManyRequests;

      // -------- 5xx --------
      case 500:
      case 501:
      case 502:
      case 503:
      case 504:
        return UserErrorMessages.serverError;

      default:
        if (statusCode >= 400 && statusCode < 500) {
          return UserErrorMessages.validationError;
        }

        if (statusCode >= 500) {
          return UserErrorMessages.serverError;
        }

        return UserErrorMessages.somethingWentWrong;
    }
  }

  static String _handleBadRequest(String? apiErrorCode) {
    if (apiErrorCode == null || apiErrorCode.isEmpty) {
      return UserErrorMessages.validationError;
    }

    final error = apiErrorCode.toLowerCase();

    if (error.contains("otp") || error.contains("expired")) {
      return UserErrorMessages.invalidOtp;
    }

    if (error.contains("password")) {
      return UserErrorMessages.incorrectPassword;
    }

    if (error.contains("email")) {
      return UserErrorMessages.invalidEmail;
    }

    return UserErrorMessages.validationError;
  }
}
