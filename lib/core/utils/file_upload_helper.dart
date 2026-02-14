import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class FileUploadHelper {
  static Future<String?> pickAndConvertToBase64({
    int maxSizeInBytes = 1048576, // 1MB = 1024 * 1024
    required BuildContext context,
  }) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
        allowMultiple: false,
      );

      if (result == null) {
        // User cancelled file picker
        return null;
      }

      if (result.files.isEmpty) {
        _showErrorDialog(
          context,
          'No File Selected',
          'Please select a file to upload.',
        );
        return null;
      }

      final file = File(result.files.single.path!);

      // Check if file exists and is readable
      if (!await file.exists()) {
        _showErrorDialog(
          context,
          'File Error',
          'The selected file no longer exists or cannot be accessed.',
        );
        return null;
      }

      final fileSize = await file.length();

      // Check file size
      if (fileSize > maxSizeInBytes) {
        _showSizeLimitDialog(
          context,
          fileSize,
          maxSizeInBytes,
        );
        return null;
      }

      // Check file extension
      final fileName = result.files.single.name.toLowerCase();
      final hasValidExtension = _hasValidFileExtension(fileName);

      if (!hasValidExtension) {
        _showInvalidFormatDialog(context);
        return null;
      }

      // Check for empty file
      if (fileSize == 0) {
        _showErrorDialog(
          context,
          'Empty File',
          'The selected file is empty. Please choose a valid file.',
        );
        return null;
      }

      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text('Processing file...'),
            ],
          ),
        ),
      );

      try {
        List<int> fileBytes = await file.readAsBytes();
        String base64String = base64Encode(fileBytes);

        // Close loading dialog
        if (context.mounted) Navigator.of(context).pop();

        // Show success message (optional)
        _showSuccessMessage(context, fileName, fileSize);

        return base64String;
      } catch (e) {
        // Close loading dialog if still open
        if (context.mounted) Navigator.of(context).pop();

        _showErrorDialog(
          context,
          'Processing Error',
          'Failed to process the file. Please try again.',
        );
        return null;
      }
    } catch (e) {
      // Handle any other errors
      if (context.mounted) {
        _showErrorDialog(
          context,
          'Error',
          'An error occurred: ${e.toString()}',
        );
      }
      return null;
    }
  }

  // Check if file has valid extension
  static bool _hasValidFileExtension(String fileName) {
    final ext = fileName.toLowerCase().split('.').last;
    return ['jpg', 'jpeg', 'png', 'pdf'].contains(ext);
  }

  // Show file size limit error dialog
  static void _showSizeLimitDialog(
      BuildContext context, int fileSize, int maxSizeInBytes) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.orange),
            SizedBox(width: 10),
            Text('File Too Large'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selected file size: ${formatFileSize(fileSize)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Maximum allowed size: ${formatFileSize(maxSizeInBytes)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Please select a smaller file or compress the file before uploading.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Show invalid format error dialog
  static void _showInvalidFormatDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(width: 10),
            Text('Invalid File Format'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Supported file formats:'),
            SizedBox(height: 8),
            Text('• JPG/JPEG (Image files)'),
            Text('• PNG (Image files)'),
            Text('• PDF (Document files)'),
            SizedBox(height: 16),
            Text('Please select a file in one of these formats.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Show generic error dialog
  static void _showErrorDialog(
      BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 10),
            Text(title),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Show success message
  static void _showSuccessMessage(
      BuildContext context, String fileName, int fileSize) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'File uploaded successfully',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${fileName.split('.').last.toUpperCase()} • ${formatFileSize(fileSize)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Helper method to format file size
  static String formatFileSize(int bytes, {int decimals = 1}) {
    if (bytes <= 0) return "0 Bytes";
    const suffixes = ["Bytes", "KB", "MB", "GB"];
    final i = (log(bytes) / log(1024)).floor();
    return '${(bytes / pow(1024, i)).toStringAsFixed(decimals)} ${suffixes[i]}';
  }

  // Method to get file info without picking
  static Future<FileInfo?> getFileInfo(File file) async {
    try {
      if (!await file.exists()) return null;

      final fileSize = await file.length();
      final fileName = file.path.split('/').last;
      final extension = fileName.split('.').last.toLowerCase();

      return FileInfo(
        name: fileName,
        size: fileSize,
        extension: extension,
        path: file.path,
      );
    } catch (e) {
      return null;
    }
  }
}

// Data class for file information
class FileInfo {
  final String name;
  final int size;
  final String extension;
  final String path;

  FileInfo({
    required this.name,
    required this.size,
    required this.extension,
    required this.path,
  });

  bool get isValidExtension =>
      ['jpg', 'jpeg', 'png', 'pdf'].contains(extension);

  String get formattedSize => FileUploadHelper.formatFileSize(size);
}
