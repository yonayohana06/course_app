import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/storage_directory_provider.dart';
import '../../domain/entities/playback_checkpoint.dart';
import '../../domain/repositories/playback_checkpoint_repository.dart';
import '../datasources/playback_checkpoint_local_data_source.dart';

final playbackCheckpointLocalDataSourceProvider =
    Provider<PlaybackCheckpointLocalDataSource>((ref) {
      final storageHelper = ref.watch(storageDirectoryHelperProvider);
      return JsonPlaybackCheckpointLocalDataSource(
        storageHelper: storageHelper,
      );
    });

final playbackCheckpointRepositoryProvider =
    Provider<PlaybackCheckpointRepository>((ref) {
      final local = ref.watch(playbackCheckpointLocalDataSourceProvider);
      return PlaybackCheckpointRepositoryImpl(localDataSource: local);
    });

class PlaybackCheckpointRepositoryImpl implements PlaybackCheckpointRepository {
  final PlaybackCheckpointLocalDataSource localDataSource;

  PlaybackCheckpointRepositoryImpl({required this.localDataSource});

  @override
  Future<PlaybackCheckpoint?> getCheckpoint(String lessonId) async {
    return localDataSource.getCheckpoint(lessonId);
  }

  @override
  Future<void> saveCheckpoint(PlaybackCheckpoint checkpoint) async {
    await localDataSource.saveCheckpoint(checkpoint);
  }

  @override
  Future<void> clearCheckpoint(String lessonId) async {
    await localDataSource.removeCheckpoint(lessonId);
  }

  @override
  Future<Map<String, PlaybackCheckpoint>> getAllCheckpoints() async {
    return localDataSource.getAllCheckpoints();
  }
}
