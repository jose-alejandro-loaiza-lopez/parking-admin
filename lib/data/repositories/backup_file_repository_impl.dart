import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/repositories/backup_file_repository.dart';

/// Adaptador de plugins del sistema para leer y compartir archivos de respaldo.
class BackupFileRepositoryImpl implements BackupFileRepository {
  @override
  Future<String?> pickBackupFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json', 'csv'],
    );

    final path = result?.files.single.path;
    if (path == null) return null;

    return File(path).readAsString();
  }

  @override
  Future<void> shareBackupFile(String content, String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsString(content);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Respaldo Parking Admin',
    );
  }
}
