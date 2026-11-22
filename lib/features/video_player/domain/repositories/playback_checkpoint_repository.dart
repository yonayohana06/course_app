import '../entities/playback_checkpoint.dart';

abstract class PlaybackCheckpointRepository {
  Future<PlaybackCheckpoint?> getCheckpoint(String lessonId);
  Future<void> saveCheckpoint(PlaybackCheckpoint checkpoint);
  Future<void> clearCheckpoint(String lessonId);
  Future<Map<String, PlaybackCheckpoint>> getAllCheckpoints();
}
