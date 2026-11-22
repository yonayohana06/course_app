import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:course_app/features/video_player/domain/entities/playback_checkpoint.dart';
import 'package:course_app/features/video_player/domain/repositories/playback_checkpoint_repository.dart';
import 'package:course_app/features/video_player/data/repositories/playback_checkpoint_repository_impl.dart';
import 'package:course_app/features/video_player/presentation/controllers/playback_checkpoint_controller.dart';

class MockPlaybackCheckpointRepository extends Mock
    implements PlaybackCheckpointRepository {}

class PlaybackCheckpointFake extends Fake implements PlaybackCheckpoint {}

void main() {
  late MockPlaybackCheckpointRepository mockRepository;

  final sampleCheckpoint = PlaybackCheckpoint(
    lessonId: 'lesson-101',
    positionSeconds: 240,
    totalDurationSeconds: 600,
    updatedAt: DateTime(2026, 11, 22),
  );

  setUpAll(() {
    registerFallbackValue(PlaybackCheckpointFake());
  });

  setUp(() {
    mockRepository = MockPlaybackCheckpointRepository();
    when(() => mockRepository.getAllCheckpoints())
        .thenAnswer((_) async => {'lesson-101': sampleCheckpoint});
  });

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [
        playbackCheckpointRepositoryProvider.overrideWithValue(mockRepository),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('PlaybackCheckpointController Tests', () {
    test('initializes and loads checkpoints into map', () async {
      final container = createContainer();

      final controller = container.read(
        playbackCheckpointControllerProvider.notifier,
      );
      await controller.loadAll();

      final updated = container.read(playbackCheckpointControllerProvider);
      expect(updated['lesson-101'], sampleCheckpoint);
      verify(() => mockRepository.getAllCheckpoints())
          .called(greaterThanOrEqualTo(1));
    });

    test('saveCheckpoint persists to repository and updates state', () async {
      when(() => mockRepository.saveCheckpoint(any())).thenAnswer((_) async {});

      final container = createContainer();
      final controller = container.read(
        playbackCheckpointControllerProvider.notifier,
      );

      await controller.saveCheckpoint(
        lessonId: 'lesson-102',
        positionSeconds: 150,
        totalDurationSeconds: 500,
      );

      final state = container.read(playbackCheckpointControllerProvider);
      expect(state['lesson-102']?.positionSeconds, 150);
      expect(state['lesson-102']?.totalDurationSeconds, 500);
      verify(() => mockRepository.saveCheckpoint(any())).called(1);
    });

    test(
      'clearCheckpoint removes checkpoint from repository and state',
      () async {
        when(() => mockRepository.clearCheckpoint('lesson-101'))
            .thenAnswer((_) async {});

        final container = createContainer();
        final controller = container.read(
          playbackCheckpointControllerProvider.notifier,
        );
        await controller.loadAll();

        await controller.clearCheckpoint('lesson-101');

        final state = container.read(playbackCheckpointControllerProvider);
        expect(state['lesson-101'], isNull);
        verify(() => mockRepository.clearCheckpoint('lesson-101')).called(1);
      },
    );

    test(
      'lessonCheckpointProvider family returns specific checkpoint',
      () async {
        final container = createContainer();
        final controller = container.read(
          playbackCheckpointControllerProvider.notifier,
        );
        await controller.loadAll();

        final cp = container.read(lessonCheckpointProvider('lesson-101'));
        expect(cp, sampleCheckpoint);

        final unknown = container.read(lessonCheckpointProvider('lesson-999'));
        expect(unknown, isNull);
      },
    );
  });
}
