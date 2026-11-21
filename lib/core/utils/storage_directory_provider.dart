import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

abstract class StorageDirectoryHelper {
  Future<String> getDownloadDirectoryPath();
}

class AppStorageDirectoryHelper implements StorageDirectoryHelper {
  const AppStorageDirectoryHelper();

  @override
  Future<String> getDownloadDirectoryPath() async {
    Directory? dir;
    try {
      dir = await getDownloadsDirectory();
    } catch (_) {
      dir = null;
    }
    dir ??= await getApplicationDocumentsDirectory();

    final downloadDir = Directory('${dir.path}/downloads/videos');
    if (!downloadDir.existsSync()) {
      await downloadDir.create(recursive: true);
    }
    return downloadDir.path;
  }
}

final storageDirectoryHelperProvider = Provider<StorageDirectoryHelper>((ref) {
  return const AppStorageDirectoryHelper();
});
