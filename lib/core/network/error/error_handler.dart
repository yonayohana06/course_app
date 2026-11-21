import 'dart:io';

import 'package:dio/dio.dart';

import '../../error/failure.dart';

/// Centralized helper to map raw exceptions (primarily [DioException]) into domain [Failure] objects.
class ErrorHandler {
  const ErrorHandler._();

  /// Converts any thrown object into an appropriate [Failure].
  static Failure handle(Object error) {
    if (error is Failure) {
      return error;
    }

    if (error is DioException) {
      return _handleDioException(error);
    }

    if (error is SocketException) {
      return const NetworkFailure();
    }

    if (error is FormatException) {
      return const ServerFailure('Format respon data dari server tidak valid.');
    }

    return UnexpectedFailure(error.toString());
  }

  static Failure _handleDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure(
          'Waktu koneksi habis. Silakan periksa jaringan internet Anda.',
        );

      case DioExceptionType.connectionError:
        return const NetworkFailure(
          'Gagal terhubung ke server. Pastikan perangkat Anda terhubung ke internet.',
        );

      case DioExceptionType.badCertificate:
        return const NetworkFailure(
          'Sertifikat keamanan SSL server tidak valid.',
        );

      case DioExceptionType.cancel:
        return const RequestCancelledFailure();

      case DioExceptionType.badResponse:
        return _handleBadResponse(error);

      case DioExceptionType.unknown:
      default:
        if (error.error is SocketException) {
          return const NetworkFailure();
        }
        return UnexpectedFailure(
          error.message ?? 'Terjadi kesalahan jaringan yang tidak terduga.',
        );
    }
  }

  static Failure _handleBadResponse(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final dynamic data = response?.data;

    String extractedMessage = '';
    if (data is Map<String, dynamic>) {
      extractedMessage = data['message']?.toString() ??
          data['error']?.toString() ??
          data['detail']?.toString() ??
          '';
    } else if (data is String && data.isNotEmpty) {
      extractedMessage = data;
    }

    switch (statusCode) {
      case 400:
      case 422:
        return BadRequestFailure(
          extractedMessage.isNotEmpty
              ? extractedMessage
              : 'Permintaan data tidak valid atau parameter kurang tepat.',
          statusCode: statusCode ?? 400,
        );

      case 401:
      case 403:
        return UnauthorizedFailure(
          extractedMessage.isNotEmpty
              ? extractedMessage
              : 'Sesi Anda telah kedaluwarsa atau akses ditolak. Silakan login kembali.',
          statusCode ?? 401,
        );

      case 404:
        return NotFoundFailure(
          extractedMessage.isNotEmpty
              ? extractedMessage
              : 'Data atau sumber daya yang diminta tidak ditemukan.',
          statusCode ?? 404,
        );

      case 500:
      case 502:
      case 503:
      case 504:
        return ServerFailure(
          extractedMessage.isNotEmpty
              ? extractedMessage
              : 'Terjadi kendala pada server penyedia layanan ($statusCode). Silakan coba lagi nanti.',
          statusCode: statusCode,
        );

      default:
        return ServerFailure(
          extractedMessage.isNotEmpty
              ? extractedMessage
              : 'Terjadi kegagalan komunikasi dengan server ($statusCode).',
          statusCode: statusCode,
        );
    }
  }
}
