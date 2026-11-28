import 'package:dio/dio.dart';

class AppException implements Exception {
  final String message;
  final String? code;
  final int? statusCode;
  final dynamic details;

  AppException({
    required this.message,
    this.code,
    this.statusCode,
    this.details,
  });

  bool get isSuspended => code == 'ACCOUNT_SUSPENDED';
  bool get isPending => code == 'ACCOUNT_PENDING';
  bool get isUnauthenticated =>
      statusCode == 401 ||
      code == 'UNAUTHENTICATED' ||
      code == 'INVALID_TOKEN' ||
      code == 'INVALID_REFRESH_TOKEN';
  bool get isDuplicateVote => code == 'DUPLICATE_VOTE';
  bool get isDuplicateSignature => code == 'DUPLICATE_SIGNATURE';
  bool get isPollClosed => code == 'POLL_CLOSED' || code == 'POLL_EXPIRED';
  bool get isPetitionClosed => code == 'PETITION_CLOSED' || code == 'PETITION_EXPIRED';
  bool get isResultsHidden => code == 'RESULTS_HIDDEN' || code == 'RESULTS_REQUIRE_PARTICIPATION';
  bool get isParticipantsHidden => code == 'PARTICIPANTS_HIDDEN';

  factory AppException.fromDioError(DioException dioError) {
    switch (dioError.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AppException(
          message: 'Connection timed out. Please check your internet connection.',
          code: 'TIMEOUT',
        );
      case DioExceptionType.connectionError:
        return AppException(
          message: 'Unable to connect to server. Please check your connection.',
          code: 'CONNECTION_ERROR',
        );
      case DioExceptionType.badResponse:
        final responseData = dioError.response?.data;
        if (responseData is Map<String, dynamic>) {
          final message = responseData['message'] as String? ?? 'An unexpected error occurred.';
          final errorMap = responseData['error'] as Map<String, dynamic>?;
          final code = errorMap?['code'] as String?;
          final details = errorMap?['details'];
          return AppException(
            message: message,
            code: code,
            statusCode: dioError.response?.statusCode,
            details: details,
          );
        }
        return AppException(
          message: 'Server error (${dioError.response?.statusCode}).',
          statusCode: dioError.response?.statusCode,
          code: 'SERVER_ERROR',
        );
      case DioExceptionType.cancel:
        return AppException(
          message: 'Request was cancelled.',
          code: 'CANCELLED',
        );
      default:
        return AppException(
          message: 'An unexpected network error occurred.',
          code: 'UNKNOWN',
        );
    }
  }

  @override
  String toString() => 'AppException(code: $code, statusCode: $statusCode, message: $message)';
}
