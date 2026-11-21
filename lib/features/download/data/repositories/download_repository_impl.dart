import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/error/error_handler.dart';
import '../../../../core/utils/storage_directory_provider.dart';
import '../../../course/domain/entities/lesson.dart';
import '../../domain/entities/download_item.dart';
import '../../domain/repositories/download_repository.dart';
import '../datasources/download_local_data_source.dart';
import '../datasources/download_network_data_source.dart';

final downloadLocalDataSourceProvider = Provider<DownloadLocalDataSource>((ref) {
  final helper = ref.watch(storageDirectoryHelperProvider);
  return JsonFileDownloadLocalDataSource(storageHelper: helper);
});

final downloadNetworkDataSourceProvider = Provider<DownloadNetworkDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return DioDownloadNetworkDataSource(dio: dio);
});

final downloadRepositoryProvider = Provider<DownloadRepository>((ref) {
  final local = ref.watch(downloadLocalDataSourceProvider);
  final network = ref.watch(downloadNetworkDataSourceProvider);
  final helper = ref.watch(storageDirectoryHelperProvider);
  return DownloadRepositoryImpl(
    localDataSource: local,
    networkDataSource: network,
    storageHelper: helper,
  );
});

class DownloadRepositoryImpl implements DownloadRepository {
  final DownloadLocalDataSource localDataSource;
  final DownloadNetworkDataSource networkDataSource;
  final StorageDirectoryHelper storageHelper;

  final Map<String, CancelToken> _cancelTokens = {};
  final StreamController<DownloadItem> _streamController =
      StreamController<DownloadItem>.broadcast();

  DownloadRepositoryImpl({
    required this.localDataSource,
    required this.networkDataSource,
    required this.storageHelper,
  });

  @override
  Future<List<DownloadItem>> getAllDownloads() async {
    return localDataSource.getAllDownloadItems();
  }

  @override
  Future<DownloadItem?> getDownload(String lessonId) async {
    return localDataSource.getDownloadItem(lessonId);
  }

  @override
  Stream<DownloadItem> watchDownload(String lessonId) {
    return _streamController.stream.where((item) => item.lessonId == lessonId);
  }

  @override
  Future<void> startDownload(Lesson lesson) async {
    // If already downloading with an active token, prevent duplicate requests
    if (_cancelTokens.containsKey(lesson.id)) {
      return;
    }

    final dirPath = await storageHelper.getDownloadDirectoryPath();
    final savePath = '$dirPath/${lesson.id}.mp4';
    final cancelToken = CancelToken();
    _cancelTokens[lesson.id] = cancelToken;

    var currentItem = DownloadItem(
      lessonId: lesson.id,
      courseId: lesson.courseId,
      title: lesson.title,
      videoUrl: lesson.videoUrl,
      localPath: savePath,
      status: DownloadStatus.downloading,
      progress: 0.0,
      totalBytes: 0,
      receivedBytes: 0,
    );

    _emitUpdate(currentItem);

    try {
      final sanitizedUrl = Uri.encodeFull(lesson.videoUrl.trim());
      await networkDataSource.downloadFile(
        url: sanitizedUrl,
        savePath: savePath,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          final progress = total > 0 ? (received / total).clamp(0.0, 1.0) : 0.0;
          currentItem = currentItem.copyWith(
            status: DownloadStatus.downloading,
            progress: progress,
            receivedBytes: received,
            totalBytes: total,
          );
          _emitUpdate(currentItem);
        },
      );

      currentItem = currentItem.copyWith(
        status: DownloadStatus.completed,
        progress: 1.0,
        localPath: savePath,
      );
      await localDataSource.saveDownloadItem(currentItem);
      _emitUpdate(currentItem);
    } catch (e) {
      if (cancelToken.isCancelled) {
        currentItem = currentItem.copyWith(
          status: DownloadStatus.notDownloaded,
          progress: 0.0,
          localPath: null,
          errorMessage: null,
        );
      } else {
        final failure = ErrorHandler.handle(e);
        currentItem = currentItem.copyWith(
          status: DownloadStatus.failed,
          errorMessage: failure.message,
        );
        await localDataSource.saveDownloadItem(currentItem);
      }
      await localDataSource.deleteFile(savePath);
      _emitUpdate(currentItem);
    } finally {
      _cancelTokens.remove(lesson.id);
    }
  }

  @override
  Future<void> cancelDownload(String lessonId) async {
    final token = _cancelTokens[lessonId];
    if (token != null && !token.isCancelled) {
      token.cancel('Download dibatalkan oleh pengguna.');
    }
    _cancelTokens.remove(lessonId);

    final item = await localDataSource.getDownloadItem(lessonId);
    if (item != null && item.localPath != null) {
      await localDataSource.deleteFile(item.localPath!);
    }
    await localDataSource.removeDownloadItem(lessonId);

    _emitUpdate(DownloadItem(
      lessonId: lessonId,
      courseId: item?.courseId ?? '',
      title: item?.title ?? '',
      videoUrl: item?.videoUrl ?? '',
      status: DownloadStatus.notDownloaded,
    ));
  }

  @override
  Future<void> deleteDownloadedVideo(String lessonId) async {
    final item = await localDataSource.getDownloadItem(lessonId);
    if (item?.localPath != null) {
      await localDataSource.deleteFile(item!.localPath!);
    }
    await localDataSource.removeDownloadItem(lessonId);

    _emitUpdate(DownloadItem(
      lessonId: lessonId,
      courseId: item?.courseId ?? '',
      title: item?.title ?? '',
      videoUrl: item?.videoUrl ?? '',
      status: DownloadStatus.notDownloaded,
    ));
  }

  void _emitUpdate(DownloadItem item) {
    if (!_streamController.isClosed) {
      _streamController.add(item);
    }
  }
}
