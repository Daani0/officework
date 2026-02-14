import 'package:dio/dio.dart';
import '../errors/error_handler.dart';
import '../errors/user_error_messages.dart';

class ExceptionHandler {
  ExceptionHandler._();

  static String handle(Object error) {
    if (error is DioException) {
      switch (error.type) {
        // 🔹 Timeout
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return UserErrorMessages.requestTimeout;

        // 🔹 No internet
        case DioExceptionType.connectionError:
          return UserErrorMessages.noInternet;

        // 🔹 Server responded with error (400, 401, 500 etc)
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode ?? 0;
          final rawData = error.response?.data;

          String? apiErrorCode;

          if (rawData is Map<String, dynamic>) {
            apiErrorCode =
                rawData['code']?.toString() ?? rawData['message']?.toString();
          } else if (rawData is String) {
            apiErrorCode = rawData.trim();
          } else if (rawData != null) {
            apiErrorCode = rawData.toString().trim();
          }

          // 🔥 FORCE HANDLE OTP BEFORE STATUS SWITCH
          if (apiErrorCode != null) {
            final lower = apiErrorCode.toLowerCase();

            if (lower.contains("otp") || lower.contains("expired")) {
              return UserErrorMessages.invalidOtp;
            }
          }

          return ErrorHandler.getMessage(
            statusCode: statusCode,
            apiErrorCode: apiErrorCode,
          );

        // 🔹 Cancelled
        case DioExceptionType.cancel:
          return UserErrorMessages.cancel;

        case DioExceptionType.badCertificate:
          return UserErrorMessages.badCertificate;

        case DioExceptionType.unknown:
          if (error.message?.contains('SocketException') == true) {
            return UserErrorMessages.noInternet;
          }
          return UserErrorMessages.unknown;

        default:
          return UserErrorMessages.somethingWentWrong;
      }
    }

    return UserErrorMessages.somethingWentWrong;
  }
}
