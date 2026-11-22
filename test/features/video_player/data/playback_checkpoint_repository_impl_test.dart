import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:course_app/features/video_player/domain/entities/playback_checkpoint.dart';
import 'package:course_app/features/video_player/domain/repositories/playback_checkpoint_repository.dart';
import 'package:course_app/features/video_player/data/datasources/playback_checkpoint_local_data_source.dart';
import 'package:course_app/features/video_player/data/repositories/playback_checkpoint_repository_impl.dart';

class MockPlaybackCheckpointLocalDataSource extends Mock
    implements PlaybackCheckpointLocalDataSource {}

void main() {
  late MockPlaybackCheckpointLocalDataSource mockDataSource;
  late PlaybackCheckpointRepository repository;

  final sampleCheckpoint = PlaybackCheckpoint(
    lessonId: 'l1',
    positionSeconds: 125, // 02:05
    totalDurationSeconds: 600, // 10:00
    updatedAt: DateTime(2026, 11, 22),
  );

  setUp(() {
    mockDataSource = MockPlaybackCheckpointLocalDataSource();
    repository = PlaybackCheckpointRepositoryImpl(
      localDataSource: mockDataSource,
    );
  });

  group('PlaybackCheckpoint Entity Unit Tests', () {
    test('hasValidCheckpoint returns true for valid mid-video progress', () {
      expect(sampleCheckpoint.hasValidCheckpoint, isTrue);
      expect(sampleCheckpoint.formattedPosition, '02:05');
      expect(sampleCheckpoint.formattedTotalDuration, '10:00');
    });

    test('hasValidCheckpoint returns false when position < 5s', () {
      final cp = PlaybackCheckpoint(
        lessonId: 'l1',
        positionSeconds: 3,
        totalDurationSeconds: 600,
        updatedAt: DateTime.now(),
      );
      expect(cp.hasValidCheckpoint, isFalse);
    });

    test('hasValidCheckpoint returns false when near the end (>= 95% or < 10s remaining)', () {
      final nearEnd = PlaybackCheckpoint(
        lessonId: 'l1',
        positionSeconds: 592, // 8s remaining out of 600
        totalDurationSeconds: 600,
        updatedAt: DateTime.now(),
      );
      expect(nearEnd.hasValidCheckpoint, isFalse);

      final over95 = PlaybackCheckpoint(
        lessonId: 'l1',
        positionSeconds: 96,
        totalDurationSeconds: 100,
        updatedAt: DateTime.now(),
      );
      expect(over95.hasValidCheckpoint, isFalse);
    });

    test('toJson and fromJson serialize properly', () {
      final json = sampleCheckpoint.toJson();
      final fromJson = PlaybackCheckpoint.fromJson(json);
      expect(fromJson, sampleCheckpoint);
      expect(fromJson.lessonId, 'l1');
      expect(fromJson.positionSeconds, 125);
    });
  });

  group('PlaybackCheckpointRepositoryImpl Tests', () {
    test('getCheckpoint returns checkpoint from data source', () async {
      when(() => mockDataSource.getCheckpoint('l1'))
          .thenAnswer((_) async => sampleCheckpoint);

      final result = await repository.getCheckpoint('l1');

      expect(result, sampleCheckpoint);
      verify(() => mockDataSource.getCheckpoint('l1')).called(1);
    });

    test('saveCheckpoint delegates to data source', () async {
      when(() => mockDataSource.saveCheckpoint(sampleCheckpoint))
          .thenAnswer((_) async {});

      await repository.saveCheckpoint(sampleCheckpoint);

      verify(() => mockDataSource.saveCheckpoint(sampleCheckpoint)).called(1);
    });

    test('clearCheckpoint delegates to data source', () async {
      when(() => mockDataSource.removeCheckpoint('l1'))
          .thenAnswer((_) async {});

      await repository.clearCheckpoint('l1');

      verify(() => mockDataSource.removeCheckpoint('l1')).called(1);
    });
  });
}
