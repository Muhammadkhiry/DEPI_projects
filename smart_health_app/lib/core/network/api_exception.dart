import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException('The server took too long to respond.');
      case DioExceptionType.connectionError:
        return const ApiException(
          "Can't reach the server. Check your connection (and CORS if you are on web).",
        );
      case DioExceptionType.badResponse:
        return ApiException._fromResponse(e.response);
      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return const ApiException('Something went wrong. Please try again.');
    }
  }

  factory ApiException._fromResponse(Response? res) {
    final status = res?.statusCode;
    final data = res?.data;

    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) {
          return ApiException(first.first.toString(), statusCode: status);
        }
      }
      final message = data['message'];
      if (message is String && message.isNotEmpty) {
        return ApiException(message, statusCode: status);
      }
    }

    switch (status) {
      case 401:
        return ApiException('Please log in again.', statusCode: status);
      case 403:
        return ApiException(
          'You are not allowed to do this.',
          statusCode: status,
        );
      case 404:
        return ApiException('Not found.', statusCode: status);
      default:
        return ApiException(
          'Server error ($status). Please try again.',
          statusCode: status,
        );
    }
  }

  @override
  String toString() => message;
}
