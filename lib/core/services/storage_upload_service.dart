import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum PlagroMediaCategory { image, video, anyMedia }

class StorageUploadService {
  static const String bucketName = 'plagro-media';
  static final _supabase = Supabase.instance.client;

  static List<String> _extensionsFor(PlagroMediaCategory category) {
    return switch (category) {
      PlagroMediaCategory.image => ['jpg', 'jpeg', 'png', 'webp'],
      PlagroMediaCategory.video => ['mp4', 'webm', 'mov'],
      PlagroMediaCategory.anyMedia => [
        'jpg',
        'jpeg',
        'png',
        'webp',
        'mp4',
        'webm',
        'mov',
      ],
    };
  }

  /// Picks a single file (with bytes for Flutter Web) and uploads it to `plagro-media`.
  /// Returns the public URL or `null` if the user cancels.
  static Future<String?> pickAndUpload({
    required String folder, // e.g. 'flyers', 'posts', 'memories'
    PlagroMediaCategory category = PlagroMediaCategory.image,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: _extensionsFor(category),
      allowMultiple: false,
      withData: true, // Required for Flutter Web
    );

    if (result == null || result.files.isEmpty) return null;

    final urls = await _uploadFiles(
      files: [result.files.first],
      folder: folder,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
    return urls.isEmpty ? null : urls.first;
  }

  /// Picks multiple files (with bytes for Flutter Web) and uploads them to `plagro-media`.
  /// Returns a list of public URLs, or an empty list if cancelled.
  static Future<List<String>> pickAndUploadMultiple({
    required String folder,
    PlagroMediaCategory category = PlagroMediaCategory.image,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: _extensionsFor(category),
      allowMultiple: true,
      withData: true, // Required for Flutter Web
    );

    if (result == null || result.files.isEmpty) return [];

    return _uploadFiles(
      files: result.files,
      folder: folder,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
  }

  static Future<List<String>> _uploadFiles({
    required List<PlatformFile> files,
    required String folder,
    required int timestamp,
  }) async {
    final List<String> urls = [];

    for (var i = 0; i < files.length; i++) {
      final file = files[i];
      final Uint8List? bytes = file.bytes;
      if (bytes == null) {
        throw Exception(
          'Could not read bytes for "${file.name}". Please try another file.',
        );
      }

      final ext = (file.extension ?? 'bin').toLowerCase();
      final safeBaseName = file.name
          .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_')
          .toLowerCase();
      final storagePath = '$folder/${timestamp}_${i}_$safeBaseName';

      await _supabase.storage.from(bucketName).uploadBinary(
        storagePath,
        bytes,
        fileOptions: FileOptions(
          contentType: _inferMimeType(ext),
          upsert: true,
        ),
      );

      urls.add(_supabase.storage.from(bucketName).getPublicUrl(storagePath));
    }

    return urls;
  }

  static String _inferMimeType(String ext) {
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'mp4':
        return 'video/mp4';
      case 'webm':
        return 'video/webm';
      case 'mov':
        return 'video/quicktime';
      default:
        return 'application/octet-stream';
    }
  }
}