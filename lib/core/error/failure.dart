/// Base Failure representation for Clean Architecture.
///
/// In Clean Architecture, Domain and Presentation layers should never depend on
/// third-party network exceptions like [DioException] or [SocketException].
/// Instead, all errors are mapped into domain-friendly [Failure] subclasses.
abstract class Failure implements Exception {
  final String message;
  final int? statusCode;

  const Failure(this.message, {this.statusCode});

  @override
  String toString() => message;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Failure &&
        other.message == message &&
        other.statusCode == statusCode;
  }

  @override
  int get hashCode => Object.hash(message, statusCode);
}

/// Thrown when there is an issue with the remote server (e.g. HTTP 500, 502, 503).
class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.statusCode});
}

/// Thrown when device connectivity fails, connection times out, or host is unreachable.
class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Koneksi internet bermasalah atau terputus. Silakan periksa jaringan Anda.',
    int? statusCode,
  ]) : super(statusCode: statusCode);
}

/// Thrown when request is unauthorized or forbidden (HTTP 401, 403).
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    super.message = 'Sesi Anda telah berakhir atau Anda tidak memiliki akses. Silakan masuk kembali.',
    int? statusCode = 401,
  ]) : super(statusCode: statusCode);
}

/// Thrown when the requested resource is not found (HTTP 404).
class NotFoundFailure extends Failure {
  const NotFoundFailure([
    super.message = 'Data atau sumber daya yang diminta tidak ditemukan.',
    int? statusCode = 404,
  ]) : super(statusCode: statusCode);
}

/// Thrown when client sends bad data or validation fails (HTTP 400, 422).
class BadRequestFailure extends Failure {
  const BadRequestFailure(super.message, {super.statusCode = 400});
}

/// Thrown when a request was explicitly cancelled.
class RequestCancelledFailure extends Failure {
  const RequestCancelledFailure([
    super.message = 'Permintaan dibatalkan.',
  ]);
}

/// Fallback failure for unexpected or unhandled exceptions.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure([
    super.message = 'Terjadi kendala tak terduga. Silakan coba beberapa saat lagi.',
    int? statusCode,
  ]) : super(statusCode: statusCode);
}
