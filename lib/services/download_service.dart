import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';

class DownloadService {
  static final Dio _dio = Dio();

  static String getFileName(String title, String url) {
    String uniqueId = _getStableId(url);
    return "pdf_$uniqueId.pdf";
  }

  static String _getStableId(String url) {
    // Try to extract Drive ID if present
    final driveIdMatch = RegExp(r'[-\w]{25,}').firstMatch(url);
    if (driveIdMatch != null) {
      return driveIdMatch.group(0)!;
    }
    
    // Fallback: create a simple stable numeric "hash" from string
    int hash = 0;
    for (int i = 0; i < url.length; i++) {
      hash = (31 * hash + url.codeUnitAt(i)) & 0xFFFFFFFF;
    }
    return hash.toString();
  }

  static Future<String?> getLocalPath(String title, String url) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = getFileName(title, url);
      final filePath = p.join(directory.path, fileName);
      final file = File(filePath);
      
      if (await file.exists()) {
        final size = await file.length();
        if (size > 100) { // Ensure it's not an empty file or error message
          return filePath;
        } else {
          // If file is too small, it's likely a failed download, delete it
          await file.delete();
        }
      }
    } catch (e) {
      debugPrint("Error checking local file: $e");
    }
    return null;
  }

  static Future<String?> downloadFile({
    required String url,
    required String title,
    String? originalUrl,
    required Function(double) onProgress,
  }) async {
    try {
      // Even for private storage, some devices behave better with basic permissions
      await [Permission.storage].request();

      final directory = await getApplicationDocumentsDirectory();
      final fileName = getFileName(title, originalUrl ?? url);
      final filePath = p.join(directory.path, fileName);

      // Delete existing file if any to start fresh
      final existingFile = File(filePath);
      if (await existingFile.exists()) {
        await existingFile.delete();
      }

      final response = await _dio.download(
        url,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            onProgress(received / total);
          }
        },
        options: Options(
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200) {
        final file = File(filePath);
        if (await file.exists() && await file.length() > 100) {
          return filePath;
        }
      }
      debugPrint("Download failed with status: ${response.statusCode}");
      return null;
    } catch (e) {
      debugPrint("Download error details: $e");
      return null;
    }
  }

  static Future<String?> exportToPublicStorage(String localPath, String fileName) async {
    try {
      final localFile = File(localPath);
      if (!await localFile.exists()) {
        debugPrint("Local file does not exist at $localPath");
        return null;
      }

      if (Platform.isAndroid) {
        // Aggressive permission request
        await Permission.storage.request();
        await Permission.manageExternalStorage.request();
        
        final status = await Permission.manageExternalStorage.status;
        if (!status.isGranted) {
          // If still not granted, try one more time or redirect to settings
          await openAppSettings();
        }
      }

      Directory? publicDir;
      if (Platform.isAndroid) {
        List<String> pathsToTry = [
          '/storage/emulated/0/Download',
          '/storage/emulated/0/Downloads',
          '/sdcard/Download',
        ];

        for (String path in pathsToTry) {
          final dir = Directory(path);
          if (await dir.exists()) {
            publicDir = dir;
            break;
          }
        }
      } else if (Platform.isWindows || Platform.isMacOS) {
        publicDir = await getDownloadsDirectory();
      }

      if (publicDir == null) {
        publicDir = await getExternalStorageDirectory();
      }

      if (publicDir == null) {
        publicDir = await getApplicationDocumentsDirectory();
      }

      final publicFilePath = p.join(publicDir.path, fileName);
      
      try {
        await localFile.copy(publicFilePath);
      } catch (e) {
        final bytes = await localFile.readAsBytes();
        await File(publicFilePath).writeAsBytes(bytes);
      }
      
      return publicFilePath;
    } catch (e) {
      debugPrint("Export error details: $e");
    }
    return null;
  }
}
