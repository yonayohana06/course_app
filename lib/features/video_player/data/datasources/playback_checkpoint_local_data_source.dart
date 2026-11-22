import 'dart:convert';
import 'dart:io';

import '../../../../core/utils/storage_directory_provider.dart';
import '../../domain/entities/playback_checkpoint.dart';

abstract class PlaybackCheckpointLocalDataSource {
  Future<PlaybackCheckpoint?> getCheckpoint(String lessonId);
  Future<void> saveCheckpoint(PlaybackCheckpoint checkpoint);
  Future<void> removeCheckpoint(String lessonId);
  Future<Map<String, PlaybackCheckpoint>> getAllCheckpoints();
}

class JsonPlaybackCheckpointLocalDataSource
    implements PlaybackCheckpointLocalDataSource {
  final StorageDirectoryHelper storageHelper;
  Map<String, PlaybackCheckpoint>? _cache;

  JsonPlaybackCheckpointLocalDataSource({required this.storageHelper});

  Future<File> _getFile() async {
    final dirPath = await storageHelper.getDownloadDirectoryPath();
    final file = File('$dirPath/video_checkpoints.json');
    if (!file.existsSync()) {
      await file.create(recursive: true);
      await file.writeAsString('{}');
    }
    return file;
  }

  Future<Map<String, PlaybackCheckpoint>> _loadCache() async {
    if (_cache != null) return _cache!;
    try {
      final file = await _getFile();
      final content = await file.readAsString();
      if (content.trim().isEmpty) {
        _cache = {};
        return _cache!;
      }
      final decoded = json.decode(content) as Map<String, dynamic>;
      _cache = decoded.map((key, value) {
        return MapEntry(
          key,
          PlaybackCheckpoint.fromJson(value as Map<String, dynamic>),
        );
      });
    } catch (_) {
      _cache = {};
    }
    return _cache!;
  }

  Future<void> _persist() async {
    if (_cache == null) return;
    try {
      final file = await _getFile();
      final jsonMap = _cache!.map((k, v) => MapEntry(k, v.toJson()));
      await file.writeAsString(json.encode(jsonMap));
    } catch (_) {}
  }

  @override
  Future<PlaybackCheckpoint?> getCheckpoint(String lessonId) async {
    final cache = await _loadCache();
    return cache[lessonId];
  }

  @override
  Future<void> saveCheckpoint(PlaybackCheckpoint checkpoint) async {
    final cache = await _loadCache();
    cache[checkpoint.lessonId] = checkpoint;
    await _persist();
  }

  @override
  Future<void> removeCheckpoint(String lessonId) async {
    final cache = await _loadCache();
    cache.remove(lessonId);
    await _persist();
  }

  @override
  Future<Map<String, PlaybackCheckpoint>> getAllCheckpoints() async {
    return _loadCache();
  }
}
