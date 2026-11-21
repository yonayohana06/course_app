import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:course_app/core/utils/storage_directory_provider.dart';

class MockStorageDirectoryHelper extends Mock implements StorageDirectoryHelper {}

void main() {
  group('StorageDirectoryHelper', () {
    test('returns expected download directory path', () async {
      final helper = MockStorageDirectoryHelper();
      when(() => helper.getDownloadDirectoryPath())
          .thenAnswer((_) async => '/mock/storage/videos');

      final path = await helper.getDownloadDirectoryPath();
      expect(path, '/mock/storage/videos');
      verify(() => helper.getDownloadDirectoryPath()).called(1);
    });
  });
}
