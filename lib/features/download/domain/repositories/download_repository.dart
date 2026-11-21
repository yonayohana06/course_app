import '../../../course/domain/entities/lesson.dart';
import '../entities/download_item.dart';

abstract class DownloadRepository {
  Future<List<DownloadItem>> getAllDownloads();
  Future<DownloadItem?> getDownload(String lessonId);
  Stream<DownloadItem> watchDownload(String lessonId);
  Future<void> startDownload(Lesson lesson);
  Future<void> cancelDownload(String lessonId);
  Future<void> deleteDownloadedVideo(String lessonId);
}
