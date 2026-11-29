import 'package:flutter/material.dart';
import '../../core/services/storage_upload_service.dart';
import '../../core/theme/app_theme.dart';

class MediaUploadField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String folder;
  final PlagroMediaCategory category;

  const MediaUploadField({
    super.key,
    required this.controller,
    required this.label,
    required this.folder,
    this.category = PlagroMediaCategory.image,
  });

  @override
  State<MediaUploadField> createState() => _MediaUploadFieldState();
}

class _MediaUploadFieldState extends State<MediaUploadField> {
  bool _isUploading = false;

  Future<void> _handleUpload() async {
    setState(() => _isUploading = true);
    try {
      final publicUrl = await StorageUploadService.pickAndUpload(
        folder: widget.folder,
        category: widget.category,
      );
      if (publicUrl != null && mounted) {
        setState(() {
          widget.controller.text = publicUrl;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File uploaded to plagro-media.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: widget.controller,
                decoration: InputDecoration(
                  labelText: widget.label,
                  hintText: 'Upload a file or paste a URL',
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: PlagroColors.midnightNavy,
                  foregroundColor: PlagroColors.royalGold,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                onPressed: _isUploading ? null : _handleUpload,
                icon: _isUploading
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: PlagroColors.royalGold,
                  ),
                )
                    : const Icon(Icons.cloud_upload_outlined, size: 20),
                label: Text(_isUploading ? 'UPLOADING...' : 'UPLOAD'),
              ),
            ),
          ],
        ),
        if (widget.controller.text.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            'Ready: ${widget.controller.text.split('/').last}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: PlagroColors.burnishedGold,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}