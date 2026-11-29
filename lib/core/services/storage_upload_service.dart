import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum PlagroMediaCategory { image, video, anyMedia }

class StorageUploadService {
  static const String bucketName = 'plagro-media';
  static final _supabase = Supabase.instance.client;

  /// Picks a file (with bytes for Flutter Web) and uploads it to `plagro-media`.
  /// Returns the public URL or `null` if the user cancels.
  static Future<String?> pickAndUpload({
    required String folder, // e.g. 'flyers', 'posts', 'memories'
    PlagroMediaCategory category = PlagroMediaCategory.image,
  }) async {
    final allowedExtensions = switch (category) {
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

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
      withData: true, // Required for Flutter Web
    );

    if (result == null || result.files.isEmpty) return null;

    final file = result.files.first;
    final Uint8List? bytes = file.bytes;
    if (bytes == null) {
      throw Exception('Could not read file bytes. Please try another file.');
    }

    final ext = (file.extension ?? 'bin').toLowerCase();
    final safeBaseName = file.name
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_')
        .toLowerCase();
    final storagePath =
        '$folder/${DateTime.now().millisecondsSinceEpoch}_$safeBaseName';

    await _supabase.storage.from(bucketName).uploadBinary(
      storagePath,
      bytes,
      fileOptions: FileOptions(
        contentType: _inferMimeType(ext),
        upsert: true,
      ),
    );

    return _supabase.storage.from(bucketName).getPublicUrl(storagePath);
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