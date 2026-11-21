import 'dart:convert';
import 'dart:io';
import '../../../../core/utils/storage_directory_provider.dart';
import '../../domain/entities/download_item.dart';

abstract class DownloadLocalDataSource {
  Future<List<DownloadItem>> getAllDownloadItems();
  Future<DownloadItem?> getDownloadItem(String lessonId);
  Future<void> saveDownloadItem(DownloadItem item);
  Future<void> removeDownloadItem(String lessonId);
  Future<bool> doesFileExist(String filePath);
  Future<void> deleteFile(String filePath);
}

class JsonFileDownloadLocalDataSource implements DownloadLocalDataSource {
  final StorageDirectoryHelper storageHelper;
  Map<String, DownloadItem>? _cache;

  JsonFileDownloadLocalDataSource({required this.storageHelper});

  Future<File> _getMetaFile() async {
    final dirPath = await storageHelper.getDownloadDirectoryPath();
    final file = File('$dirPath/downloads_metadata.json');
    if (!file.existsSync()) {
      await file.create(recursive: true);
      await file.writeAsString('{}');
    }
    return file;
  }

  Future<Map<String, DownloadItem>> _loadCache() async {
    if (_cache != null) return _cache!;
    try {
      final file = await _getMetaFile();
      final content = await file.readAsString();
      if (content.trim().isEmpty) {
        _cache = {};
        return _cache!;
      }
      final decoded = json.decode(content) as Map<String, dynamic>;
      _cache = decoded.map((key, value) {
        return MapEntry(
          key,
          DownloadItem.fromJson(value as Map<String, dynamic>),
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
      final file = await _getMetaFile();
      final jsonMap = _cache!.map((k, v) => MapEntry(k, v.toJson()));
      await file.writeAsString(json.encode(jsonMap));
    } catch (_) {}
  }

  @override
  Future<List<DownloadItem>> getAllDownloadItems() async {
    final cache = await _loadCache();
    return cache.values.toList();
  }

  @override
  Future<DownloadItem?> getDownloadItem(String lessonId) async {
    final cache = await _loadCache();
    return cache[lessonId];
  }

  @override
  Future<void> saveDownloadItem(DownloadItem item) async {
    final cache = await _loadCache();
    cache[item.lessonId] = item;
    await _persist();
  }

  @override
  Future<void> removeDownloadItem(String lessonId) async {
    final cache = await _loadCache();
    cache.remove(lessonId);
    await _persist();
  }

  @override
  Future<bool> doesFileExist(String filePath) async {
    return File(filePath).existsSync();
  }

  @override
  Future<void> deleteFile(String filePath) async {
    final file = File(filePath);
    if (file.existsSync()) {
      await file.delete();
    }
  }
}
