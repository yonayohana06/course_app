import 'package:flutter_test/flutter_test.dart';
import 'package:course_app/features/download/domain/entities/download_item.dart';

void main() {
  group('DownloadItem Entity', () {
    test('instantiates with default values and supports copyWith', () {
      const item = DownloadItem(
        lessonId: 'l1',
        courseId: 'c1',
        title: 'Materi 1',
        videoUrl: 'https://example.com/v1.mp4',
      );

      expect(item.status, DownloadStatus.notDownloaded);
      expect(item.progress, 0.0);
      expect(item.isCompleted, isFalse);
      expect(item.isDownloading, isFalse);
      expect(item.progressPercentage, 0);

      final updated = item.copyWith(
        status: DownloadStatus.completed,
        progress: 1.0,
        localPath: '/storage/v1.mp4',
      );

      expect(updated.status, DownloadStatus.completed);
      expect(updated.progress, 1.0);
      expect(updated.isCompleted, isTrue);
      expect(updated.localPath, '/storage/v1.mp4');
      expect(updated.progressPercentage, 100);
    });

    test('serializes and deserializes correctly via toJson and fromJson', () {
      const original = DownloadItem(
        lessonId: 'l2',
        courseId: 'c1',
        courseTitle: 'Kursus Flutter',
        title: 'Materi 2',
        videoUrl: 'https://example.com/v2.mp4',
        localPath: '/storage/v2.mp4',
        status: DownloadStatus.completed,
        progress: 1.0,
        totalBytes: 10240,
        receivedBytes: 10240,
      );

      final jsonMap = original.toJson();
      final reconstructed = DownloadItem.fromJson(jsonMap);

      expect(reconstructed.lessonId, original.lessonId);
      expect(reconstructed.courseId, original.courseId);
      expect(reconstructed.title, original.title);
      expect(reconstructed.videoUrl, original.videoUrl);
      expect(reconstructed.localPath, original.localPath);
      expect(reconstructed.status, DownloadStatus.completed);
      expect(reconstructed.progress, 1.0);
      expect(reconstructed.totalBytes, 10240);
      expect(reconstructed.receivedBytes, 10240);
      expect(reconstructed, equals(original));
    });
  });
}
