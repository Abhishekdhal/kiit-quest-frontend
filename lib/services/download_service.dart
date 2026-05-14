import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';

class DownloadService {
  static final Dio _dio = Dio();

  static String getFileName(String title, String url) {
    // Sanitize title
    String sanitizedTitle = title.replaceAll(RegExp(r'[^\w\s]+'), '_').replaceAll(' ', '_');
    
    // Extract a stable unique ID from the URL (like Google Drive ID)
    // Or just use a simple hash-like string that is stable
    String uniqueId = _getStableId(url);
    
    return "${sanitizedTitle}_$uniqueId.pdf";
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
      );

      if (response.statusCode == 200) {
        // Double check file exists and has content
        final file = File(filePath);
        if (await file.exists() && await file.length() > 100) {
          return filePath;
        }
      }
      return null;
    } catch (e) {
      debugPrint("Download error: $e");
      return null;
    }
  }


  static Future<String?> exportToPublicStorage(String localPath, String fileName) async {
    try {
      if (Platform.isAndroid) {
        // Request storage permissions for Android
        if (await Permission.storage.request().isGranted || 
            await Permission.manageExternalStorage.request().isGranted) {
          // Permission granted
        } else {
          debugPrint("Storage permission denied");
          return null;
        }
      }

      Directory? publicDir;
      if (Platform.isAndroid) {
        publicDir = Directory('/storage/emulated/0/Download');
        if (!await publicDir.exists()) {
          // Try to create it or fallback
          try {
            await publicDir.create(recursive: true);
          } catch (e) {
            publicDir = await getExternalStorageDirectory();
          }
        }
      } else if (Platform.isWindows || Platform.isMacOS) {
        publicDir = await getDownloadsDirectory();
      }

      if (publicDir == null) {
        publicDir = await getExternalStorageDirectory();
      }

      if (publicDir == null) return null;

      final publicFilePath = p.join(publicDir.path, fileName);
      final localFile = File(localPath);
      
      if (await localFile.exists()) {
        await localFile.copy(publicFilePath);
        return publicFilePath;
      }
    } catch (e) {
      debugPrint("Export error: $e");
    }
    return null;
  }
}
