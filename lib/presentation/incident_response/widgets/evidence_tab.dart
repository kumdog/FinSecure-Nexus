import 'dart:convert';
import 'dart:io' if (dart.library.io) 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sizer/sizer.dart';
import 'package:universal_html/html.dart' as html;

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class EvidenceTab extends StatefulWidget {
  final List<Map<String, dynamic>> evidenceFiles;
  final Function(Map<String, dynamic>) onFileAdded;

  const EvidenceTab({
    super.key,
    required this.evidenceFiles,
    required this.onFileAdded,
  });

  @override
  State<EvidenceTab> createState() => _EvidenceTabState();
}

class _EvidenceTabState extends State<EvidenceTab> {
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Upload section
        Container(
          width: double.infinity,
          margin: EdgeInsets.all(4.w),
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            children: [
              CustomIconWidget(
                iconName: 'cloud_upload',
                color: theme.colorScheme.primary,
                size: 32,
              ),
              SizedBox(height: 2.h),
              Text(
                'Upload Evidence',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                'Screenshots, logs, documents, and other files',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11.sp,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isUploading ? null : _pickFile,
                      icon: _isUploading
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  theme.colorScheme.onPrimary,
                                ),
                              ),
                            )
                          : CustomIconWidget(
                              iconName: 'attach_file',
                              color: theme.colorScheme.onPrimary,
                              size: 16,
                            ),
                      label: Text(
                        _isUploading ? 'Uploading...' : 'Choose File',
                        style: TextStyle(fontSize: 12.sp),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Evidence files list
        Expanded(
          child: widget.evidenceFiles.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomIconWidget(
                        iconName: 'folder_open',
                        color: theme.colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.5),
                        size: 48,
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'No evidence files yet',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        'Upload files to start building your evidence collection',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.7),
                          fontSize: 11.sp,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  itemCount: widget.evidenceFiles.length,
                  itemBuilder: (context, index) {
                    final file = widget.evidenceFiles[index];
                    return _buildEvidenceCard(context, file, index);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEvidenceCard(
      BuildContext context, Map<String, dynamic> file, int index) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: _getFileTypeColor(file['type'] as String, theme)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomIconWidget(
                  iconName: _getFileTypeIcon(file['type'] as String),
                  color: _getFileTypeColor(file['type'] as String, theme),
                  size: 20,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      file['name'] as String,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 0.5.h),
                    Row(
                      children: [
                        Text(
                          _formatFileSize(file['size'] as int),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 10.sp,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          '•',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          _formatUploadTime(file['uploadedAt'] as DateTime),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 10.sp,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: CustomIconWidget(
                  iconName: 'more_vert',
                  color: theme.colorScheme.onSurfaceVariant,
                  size: 20,
                ),
                onSelected: (value) => _handleFileAction(context, file, value),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'preview',
                    child: Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'visibility',
                          color: theme.colorScheme.onSurface,
                          size: 16,
                        ),
                        SizedBox(width: 2.w),
                        Text('Preview'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'download',
                    child: Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'download',
                          color: theme.colorScheme.onSurface,
                          size: 16,
                        ),
                        SizedBox(width: 2.w),
                        Text('Download'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'share',
                    child: Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'share',
                          color: theme.colorScheme.onSurface,
                          size: 16,
                        ),
                        SizedBox(width: 2.w),
                        Text('Share'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'delete',
                          color: theme.colorScheme.error,
                          size: 16,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Delete',
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (file['description'] != null) ...[
            SizedBox(height: 2.h),
            Text(
              file['description'] as String,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 11.sp,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          SizedBox(height: 2.h),
          Row(
            children: [
              CustomIconWidget(
                iconName: 'person',
                color: theme.colorScheme.onSurfaceVariant,
                size: 14,
              ),
              SizedBox(width: 1.w),
              Text(
                'Uploaded by ${file['uploadedBy']}',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 10.sp,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickFile() async {
    setState(() => _isUploading = true);

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'csv',
          'txt',
          'doc',
          'docx',
          'png',
          'jpg',
          'jpeg'
        ],
        allowMultiple: false,
      );

      if (result != null) {
        final file = result.files.first;
        final newFile = {
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'name': file.name,
          'type': file.extension ?? 'unknown',
          'size': file.size,
          'uploadedAt': DateTime.now(),
          'uploadedBy': 'Current User',
          'description': 'Evidence file for incident investigation',
          'path': file.path,
          'bytes': file.bytes,
        };

        widget.onFileAdded(newFile);
        HapticFeedback.lightImpact();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload file'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  void _handleFileAction(
      BuildContext context, Map<String, dynamic> file, String action) {
    switch (action) {
      case 'preview':
        _previewFile(context, file);
        break;
      case 'download':
        _downloadFile(file);
        break;
      case 'share':
        _shareFile(context, file);
        break;
      case 'delete':
        _deleteFile(context, file);
        break;
    }
  }

  void _previewFile(BuildContext context, Map<String, dynamic> file) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(file['name'] as String),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Type: ${file['type']}'),
            Text('Size: ${_formatFileSize(file['size'] as int)}'),
            Text(
                'Uploaded: ${_formatUploadTime(file['uploadedAt'] as DateTime)}'),
            if (file['description'] != null) ...[
              SizedBox(height: 1.h),
              Text('Description:'),
              Text(
                file['description'] as String,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadFile(Map<String, dynamic> file) async {
    try {
      final content =
          'Evidence file: ${file['name']}\nUploaded: ${file['uploadedAt']}\nDescription: ${file['description'] ?? 'No description'}';

      if (kIsWeb) {
        final bytes = utf8.encode(content);
        final blob = html.Blob([bytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute("download", file['name'] as String)
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final downloadFile = File('${directory.path}/${file['name']}');
        await downloadFile.writeAsString(content);
      }

      HapticFeedback.lightImpact();
    } catch (e) {
      // Handle error silently
    }
  }

  void _shareFile(BuildContext context, Map<String, dynamic> file) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: EdgeInsets.only(top: 2.h),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 2.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'email',
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              title: Text('Share via Email'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'message',
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              title: Text('Share via Message'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'link',
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              title: Text('Copy Link'),
              onTap: () {
                Navigator.pop(context);
                Clipboard.setData(
                    ClipboardData(text: 'Evidence file: ${file['name']}'));
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _deleteFile(BuildContext context, Map<String, dynamic> file) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Evidence'),
        content: Text(
            'Are you sure you want to delete "${file['name']}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Handle delete
              HapticFeedback.mediumImpact();
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  Color _getFileTypeColor(String type, ThemeData theme) {
    switch (type.toLowerCase()) {
      case 'pdf':
        return const Color(0xFFE53E3E);
      case 'doc':
      case 'docx':
        return const Color(0xFF2B6CB0);
      case 'csv':
      case 'txt':
        return const Color(0xFF38A169);
      case 'png':
      case 'jpg':
      case 'jpeg':
        return const Color(0xFFD69E2E);
      default:
        return theme.colorScheme.primary;
    }
  }

  String _getFileTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'pdf':
        return 'picture_as_pdf';
      case 'doc':
      case 'docx':
        return 'description';
      case 'csv':
      case 'txt':
        return 'text_snippet';
      case 'png':
      case 'jpg':
      case 'jpeg':
        return 'image';
      default:
        return 'insert_drive_file';
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  String _formatUploadTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${timestamp.month}/${timestamp.day}/${timestamp.year}';
    }
  }
}