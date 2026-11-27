import 'package:parking_admin/domain/repositories/backup_file_repository.dart';

class FakeBackupFileRepository implements BackupFileRepository {
  String? contentToPick;
  String? sharedContent;
  String? sharedFileName;
  int pickCalls = 0;
  int shareCalls = 0;

  @override
  Future<String?> pickBackupFile() async {
    pickCalls++;
    return contentToPick;
  }

  @override
  Future<void> shareBackupFile(String content, String fileName) async {
    shareCalls++;
    sharedContent = content;
    sharedFileName = fileName;
  }
}
