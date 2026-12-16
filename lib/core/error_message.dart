import 'package:dio/dio.dart';

/// Turns any error into a short message a normal user can understand.
String friendlyError(Object error) {
  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The request timed out. Please try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Check your network and try again.';
      case DioExceptionType.badResponse:
        return 'The weather service had a problem '
            '(code ${error.response?.statusCode}).';
      default:
        return 'Something went wrong while contacting the server.';
    }
  }
  return 'Something went wrong. Please try again.';
}
