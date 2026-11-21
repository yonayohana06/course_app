import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../course/domain/entities/lesson.dart';
import '../../domain/entities/download_item.dart';
import '../../data/repositories/download_repository_impl.dart';

class DownloadListController extends Notifier<Map<String, DownloadItem>> {
  final Map<String, StreamSubscription<DownloadItem>> _subscriptions = {};

  @override
  Map<String, DownloadItem> build() {
    ref.onDispose(() {
      for (final sub in _subscriptions.values) {
        sub.cancel();
      }
      _subscriptions.clear();
    });

    _loadExistingDownloads();
    return {};
  }

  Future<void> _loadExistingDownloads() async {
    final repository = ref.read(downloadRepositoryProvider);
    final items = await repository.getAllDownloads();
    final map = <String, DownloadItem>{};
    for (final item in items) {
      map[item.lessonId] = item;
    }
    state = map;
  }

  Future<void> startDownload(Lesson lesson) async {
    final repository = ref.read(downloadRepositoryProvider);

    if (!_subscriptions.containsKey(lesson.id)) {
      _subscriptions[lesson.id] =
          repository.watchDownload(lesson.id).listen((updated) {
        state = {
          ...state,
          updated.lessonId: updated,
        };
      });
    }

    await repository.startDownload(lesson);
  }

  Future<void> cancelDownload(String lessonId) async {
    final repository = ref.read(downloadRepositoryProvider);
    await repository.cancelDownload(lessonId);
    final updated = Map<String, DownloadItem>.from(state);
    updated.remove(lessonId);
    state = updated;
  }

  Future<void> deleteDownload(String lessonId) async {
    final repository = ref.read(downloadRepositoryProvider);
    await repository.deleteDownloadedVideo(lessonId);
    final updated = Map<String, DownloadItem>.from(state);
    updated.remove(lessonId);
    state = updated;
  }
}

final downloadListControllerProvider =
    NotifierProvider<DownloadListController, Map<String, DownloadItem>>(
  DownloadListController.new,
);

final lessonDownloadStateProvider =
    Provider.family<DownloadItem?, String>((ref, lessonId) {
  final allDownloads = ref.watch(downloadListControllerProvider);
  return allDownloads[lessonId];
});

final completedDownloadsProvider = Provider<List<DownloadItem>>((ref) {
  final allDownloads = ref.watch(downloadListControllerProvider);
  return allDownloads.values
      .where((item) => item.status == DownloadStatus.completed)
      .toList();
});

final activeDownloadsProvider = Provider<List<DownloadItem>>((ref) {
  final allDownloads = ref.watch(downloadListControllerProvider);
  return allDownloads.values
      .where((item) => item.status == DownloadStatus.downloading)
      .toList();
});

final totalDownloadedBytesProvider = Provider<int>((ref) {
  final completed = ref.watch(completedDownloadsProvider);
  return completed.fold<int>(0, (sum, item) => sum + item.totalBytes);
});

String formatFileSize(int bytes) {
  if (bytes <= 0) return '0 B';
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }
  if (bytes < 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
}
