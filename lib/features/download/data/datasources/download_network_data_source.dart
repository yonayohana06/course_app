import 'package:dio/dio.dart';

abstract class DownloadNetworkDataSource {
  Future<void> downloadFile({
    required String url,
    required String savePath,
    required void Function(int received, int total) onReceiveProgress,
    CancelToken? cancelToken,
  });
}

class DioDownloadNetworkDataSource implements DownloadNetworkDataSource {
  final Dio dio;

  DioDownloadNetworkDataSource({Dio? dio}) : dio = dio ?? Dio();

  @override
  Future<void> downloadFile({
    required String url,
    required String savePath,
    required void Function(int received, int total) onReceiveProgress,
    CancelToken? cancelToken,
  }) async {
    await dio.download(
      url,
      savePath,
      onReceiveProgress: onReceiveProgress,
      cancelToken: cancelToken,
      deleteOnError: true,
    );
  }
}
