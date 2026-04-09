import 'dart:io';
import 'package:path_provider/path_provider.dart';

class FileUtils {
  static Future<Directory> getDownloadsDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final downloadDir = Directory('${appDir.path}/downloads');
    
    if (!await downloadDir.exists()) {
      await downloadDir.create(recursive: true);
    }
    
    return downloadDir;
  }

  static Future<String> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        final bytes = await file.length();
        return formatBytes(bytes);
      }
      return '0 B';
    } catch (e) {
      return 'Unknown';
    }
  }

  static String formatBytes(int bytes) {
    if (bytes >= 1073741824) {
      return '${(bytes / 1073741824).toStringAsFixed(2)} GB';
    } else if (bytes >= 1048576) {
      return '${(bytes / 1048576).toStringAsFixed(2)} MB';
    } else if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    }
    return '$bytes B';
  }

  static Future<bool> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> fileExists(String filePath) async {
    try {
      final file = File(filePath);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }

  static String sanitizeFileName(String fileName) {
    return fileName
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'\.+$'), '')
        .substring(0, fileName.length > 100 ? 100 : fileName.length);
  }

  static String getFileExtension(String filePath) {
    final parts = filePath.split('.');
    return parts.isNotEmpty ? parts.last.toLowerCase() : '';
  }

  static bool isVideoFile(String filePath) {
    final videoExtensions = ['mp4', 'mkv', 'avi', 'mov', 'wmv', 'flv', 'webm'];
    return videoExtensions.contains(getFileExtension(filePath));
  }

  static bool isAudioFile(String filePath) {
    final audioExtensions = ['mp3', 'wav', 'aac', 'ogg', 'm4a', 'flac'];
    return audioExtensions.contains(getFileExtension(filePath));
  }
}
