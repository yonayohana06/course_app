import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/playback_checkpoint.dart';
import '../../data/repositories/playback_checkpoint_repository_impl.dart';

class PlaybackCheckpointController
    extends Notifier<Map<String, PlaybackCheckpoint>> {
  @override
  Map<String, PlaybackCheckpoint> build() {
    loadAll();
    return {};
  }

  Future<void> loadAll() async {
    final repository = ref.read(playbackCheckpointRepositoryProvider);
    final checkpoints = await repository.getAllCheckpoints();
    state = checkpoints;
  }

  Future<void> saveCheckpoint({
    required String lessonId,
    required int positionSeconds,
    required int totalDurationSeconds,
  }) async {
    final checkpoint = PlaybackCheckpoint(
      lessonId: lessonId,
      positionSeconds: positionSeconds,
      totalDurationSeconds: totalDurationSeconds,
      updatedAt: DateTime.now(),
    );

    final repository = ref.read(playbackCheckpointRepositoryProvider);
    await repository.saveCheckpoint(checkpoint);
    state = {...state, lessonId: checkpoint};
  }

  Future<void> clearCheckpoint(String lessonId) async {
    final repository = ref.read(playbackCheckpointRepositoryProvider);
    await repository.clearCheckpoint(lessonId);
    final updated = Map<String, PlaybackCheckpoint>.from(state);
    updated.remove(lessonId);
    state = updated;
  }
}

final playbackCheckpointControllerProvider =
    NotifierProvider<
      PlaybackCheckpointController,
      Map<String, PlaybackCheckpoint>
    >(PlaybackCheckpointController.new);

final lessonCheckpointProvider = Provider.family<PlaybackCheckpoint?, String>((
  ref,
  lessonId,
) {
  final allCheckpoints = ref.watch(playbackCheckpointControllerProvider);
  return allCheckpoints[lessonId];
});
