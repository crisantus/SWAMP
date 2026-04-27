import 'dart:math';
import 'package:auto_route/auto_route.dart';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:polymarq_flutter_assessment/business/documents/document_provider.dart';
import 'package:polymarq_flutter_assessment/core/theme/theme.dart';
import 'package:polymarq_flutter_assessment/domain/models/documents/verification_document.dart';
import 'package:polymarq_flutter_assessment/shared/widgets/metrics_card.dart';
import 'package:polymarq_flutter_assessment/shared/widgets/section_card.dart';

@RoutePage()
/// Main screen for uploading and tracking document verification.
/// Supports file/camera uploads, mock status updates, and demo rejection flows.
class DocumentListScreen extends ConsumerStatefulWidget {
  const DocumentListScreen({super.key});

  @override
  ConsumerState<DocumentListScreen> createState() => _DocumentListScreenState();
}

/// State for DocumentListScreen, manages UI and upload logic.
class _DocumentListScreenState extends ConsumerState<DocumentListScreen> {
  DocumentType _selectedType = DocumentType.passport;
  bool _isPicking = false;

  @override
  Widget build(BuildContext context) {
    // Listen to the document dashboard provider for status and document list
    final dashboardAsync = ref.watch(documentDashboardProvider);

    return dashboardAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Verification dashboard failed to load: $error')),
      data: (dashboard) {
        final total = dashboard.documents.length;
        final verified = dashboard.documents.where((d) => d.status == VerificationStatus.verified).length;
        final rejected = dashboard.documents.where((d) => d.status == VerificationStatus.rejected).length;
        final pending = dashboard.documents.where((d) => d.status == VerificationStatus.pending).length;
        return Padding(
           padding: EdgeInsets.only(left: 20, right: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 80),
              MetricsCard(
                title: 'Verification Summary',
                color: Colors.teal.shade50,
                metrics: [
                  Row(
                    children: [
                      buildMetricBox(context, 'Verified', verified, Colors.green),
                      const SizedBox(width: 12),
                      buildMetricBox(context, 'Rejected', rejected, Colors.red),
                      const SizedBox(width: 12),
                      buildMetricBox(context, 'Pending', pending, Colors.orange),
                      const SizedBox(width: 12),
                      buildMetricBox(context, 'Total', total, Colors.teal),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 50),
              // Upload controls: document type, file/camera buttons
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 220,
                    child: DropdownButtonFormField<DocumentType>(
                      initialValue: _selectedType,
                      decoration: const InputDecoration(labelText: 'Document type'),
                      items: DocumentType.values.map((type) => DropdownMenuItem(value: type, child: Text(type.label))).toList(growable: false),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedType = value);
                        }
                      },
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isPicking ? null : _pickFromFiles,
                    icon: const Icon(Icons.upload_file_outlined),
                    label: Text(_isPicking ? 'Working...' : 'Upload file'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _isPicking ? null : _captureFromCamera,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Use camera'),
                  ),
                ],
              ),
              //const SizedBox(height: 16),
              // Status card: shows realtime mode and demo tip
              // SectionCard(
              //   color: dashboard.useRealtimeStream ? AppColors.accentSoft : AppColors.amberSoft,
              //   padding: const EdgeInsets.all(16),
              //   child: Row(
              //     children: [
              //       Expanded(
              //         child: Column(
              //           crossAxisAlignment: CrossAxisAlignment.start,
              //           children: [
              //             Text(dashboard.useRealtimeStream ? 'WebSocket mode active' : 'Polling fallback active', style: context.textTheme.titleMedium),
              //             const SizedBox(height: 6),
              //             Text(
              //               dashboard.useRealtimeStream
              //                   ? 'Live status updates stream from the mocked WebSocket channel.'
              //                   : 'Realtime channel is degraded, so the dashboard polls every 3 seconds.',
              //               style: context.textTheme.bodyMedium,
              //             ),
              //             const SizedBox(height: 8),
              //             Text(
              //               // DEMO: uploading a file named 'blur' triggers a mock rejection/low quality flow
              //               'Tip: upload a file named with `blur` to demo a rejection and retry flow.',
              //               style: context.textTheme.bodySmall,
              //             ),
              //           ],
              //         ),
              //       ),
              //       const SizedBox(width: 12),
              //       Switch.adaptive(
              //         value: dashboard.useRealtimeStream,
              //         onChanged: (value) {
              //           ref.read(documentDashboardProvider.notifier).setRealtimeMode(value);
              //         },
              //       ),
              //     ],
              //   ),
              // ),
             // const SizedBox(height: 18),
              // List of uploaded documents, or empty state
              Expanded(
                child: dashboard.documents.isEmpty
                    ? const _EmptyDocumentState()
                    : ListView.separated(
                     
                        itemCount: dashboard.documents.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final document = dashboard.documents[index];
                          return _DocumentCard(document: document);
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Capture a document image using the device camera and upload as a draft.
  Future<void> _captureFromCamera() async {
    await _runPickerTask(() async {
      final picker = ImagePicker();
      // Pick an image from the camera (imageQuality: 85 for compression)
      final image = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
      if (!mounted || image == null) {
        return;
      }

      // Use a timestamped name if the camera image has no name
      final fileName = image.name.isEmpty ? 'camera_capture_${DateTime.now().millisecondsSinceEpoch}.jpg' : image.name;
      final sizeBytes = await image.length();

      // Create a draft object for upload
      final draft = DocumentDraft(
        type: _selectedType,
        source: DocumentSource.camera,
        fileName: fileName,
        fileExtension: _extensionFrom(fileName.isEmpty ? image.path : fileName),
        filePath: image.path,
        sizeBytes: sizeBytes,
        checksum: _checksumFor(fileName, sizeBytes),
      );

      // Upload the draft and show a confirmation message
      await ref.read(documentDashboardProvider.notifier).uploadDraft(draft);
      _showMessage('Camera capture queued for verification.');
    });
  }

  /// Pick a file (image or PDF) from device storage and upload as a draft.
  Future<void> _pickFromFiles() async {
    await _runPickerTask(() async {
      // Allow user to pick jpg, jpeg, png, or pdf files
      final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf']);
      if (!mounted || result == null || result.files.isEmpty) {
        return;
      }

      // Prepare the picked file as a draft for upload
      final file = result.files.single;
      final filePath = file.path ?? file.name;
      final draft = DocumentDraft(
        type: _selectedType,
        source: DocumentSource.files,
        fileName: file.name,
        fileExtension: _extensionFrom(file.name),
        filePath: filePath,
        sizeBytes: file.size,
        checksum: _checksumFor(filePath, file.size),
      );

      // Upload the draft and show a confirmation message
      await ref.read(documentDashboardProvider.notifier).uploadDraft(draft);
      _showMessage('Document uploaded to the mock verification queue.');
    });
  }

  /// Generate a simple checksum for the file (for mock/demo purposes)
  String _checksumFor(String source, int size) {
    return '${source.hashCode.abs()}-$size-${DateTime.now().millisecondsSinceEpoch}';
  }

  /// Extract the file extension from a filename, default to 'jpg' if missing
  String _extensionFrom(String value) {
    final parts = value.split('.');
    if (parts.length < 2) {
      return 'jpg';
    }
    return parts.last.toLowerCase();
  }

  /// Helper to show a loading state during async picker/upload actions
  Future<void> _runPickerTask(Future<void> Function() action) async {
    setState(() => _isPicking = true);

    try {
      await action();
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isPicking = false);
      }
    }
  }

  /// Show a snackbar message to the user
  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Card widget for displaying a single document's status, progress, and actions.
class _DocumentCard extends ConsumerWidget {
  const _DocumentCard({required this.document});

  final VerificationDocument document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Pick a background color for the card based on document status
    final tone = switch (document.status) {
      VerificationStatus.uploaded => AppColors.surfaceMuted,
      VerificationStatus.pending => AppColors.amberSoft,
      VerificationStatus.processing => AppColors.accentSoft,
      VerificationStatus.verified => AppColors.successSoft,
      VerificationStatus.rejected => AppColors.dangerSoft,
    };

    // Calculate remaining ETA for processing
    final remainingSeconds = max(0, document.estimatedProcessingTimeSeconds - DateTime.now().difference(document.uploadedAt).inSeconds);

    // Main card UI: icon, filename, status, progress, and actions
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: document icon, name, type/source/size, and status chip
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: tone,
                child: Icon(_iconForType(document.type), color: AppColors.ink),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(document.fileName, style: context.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      '${document.type.label} • ${document.source.label} • ${_formatFileSize(document.sizeBytes)}',
                      style: context.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Chip(backgroundColor: tone, label: Text(document.status.label)),
            ],
          ),
          const SizedBox(height: 16),
          // Progress bar for document verification
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: document.progress,
              minHeight: 10,
              backgroundColor: AppColors.surfaceMuted,
              valueColor: AlwaysStoppedAnimation<Color>(
                document.status == VerificationStatus.rejected
                    ? AppColors.danger
                    : document.status == VerificationStatus.verified
                    ? AppColors.success
                    : AppColors.accent,
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Stage and ETA/terminal label
          Row(
            children: [
              Expanded(
                child: Text(document.stage, style: context.textTheme.bodyMedium?.copyWith(color: AppColors.ink)),
              ),
              Text(document.isTerminal ? _terminalLabel(document) : 'ETA ${_formatEta(remainingSeconds)}', style: context.textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 12),
          // Confidence and upload time
          Row(
            children: [
              Text('Confidence ${(document.confidence * 100).round()}%', style: context.textTheme.bodySmall),
              const SizedBox(width: 16),
              Text('Uploaded ${DateFormat('d MMM • h:mm a').format(document.uploadedAt)}', style: context.textTheme.bodySmall),
            ],
          ),
          // Show rejection reason if present
          if (document.rejectionReason != null) ...[
            const SizedBox(height: 14),
            Text(
              document.rejectionReason!,
              style: context.textTheme.bodyMedium?.copyWith(color: AppColors.danger, fontWeight: FontWeight.w600),
            ),
          ],
          // Show any document issues as chips
          if (document.issues.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: document.issues.map((issue) => Chip(backgroundColor: AppColors.surfaceMuted, label: Text(issue))).toList(growable: false),
            ),
          ],
          const SizedBox(height: 14),
          // Action buttons: refresh/retry/delete
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (!document.isTerminal)
                OutlinedButton.icon(
                  onPressed: () {
                    ref.read(documentDashboardProvider.notifier).refreshDocument(document.id);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh'),
                ),
              if (document.status == VerificationStatus.rejected)
                ElevatedButton.icon(
                  onPressed: () {
                    ref.read(documentDashboardProvider.notifier).retryDocument(document.id);
                  },
                  icon: const Icon(Icons.replay_outlined),
                  label: const Text('Retry'),
                ),
              // Add delete button for all documents
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, foregroundColor: Colors.white),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete Document'),
                      content: const Text('Are you sure you want to delete this document? This cannot be undone.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: const Text('Delete', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await ref.read(documentDashboardProvider.notifier).deleteDocument(document.id);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Document deleted.')));
                  }
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Audit trail of status changes
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: EdgeInsets.zero,
            title: const Text('Audit trail'),
            children: [
              for (final entry in document.auditTrail.reversed) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history_toggle_off),
                  title: Text(entry.message),
                  subtitle: Text(DateFormat('EEE d MMM • h:mm a').format(entry.createdAt)),
                ),
                const Divider(height: 1),
              ],
            ],
          ),
        ],
      ),
    );
  }

  /// Pick an icon for the document type
  IconData _iconForType(DocumentType type) {
    switch (type) {
      case DocumentType.nationalId:
        return Icons.badge_outlined;
      case DocumentType.passport:
        return Icons.book_outlined;
      case DocumentType.utilityBill:
        return Icons.receipt_long_outlined;
    }
  }

  /// Format ETA as Xm Ys or just Ys
  String _formatEta(int seconds) {
    final minutes = seconds ~/ 60;
    final remainder = seconds % 60;
    if (minutes == 0) {
      return '${remainder}s';
    }
    return '${minutes}m ${remainder}s';
  }

  /// Format file size as MB or KB
  String _formatFileSize(int sizeBytes) {
    if (sizeBytes >= 1000000) {
      return '${(sizeBytes / 1000000).toStringAsFixed(1)} MB';
    }
    return '${(sizeBytes / 1000).toStringAsFixed(0)} KB';
  }

  /// Format the label for terminal (complete) states
  String _terminalLabel(VerificationDocument document) {
    if (document.status == VerificationStatus.verified && document.verifiedAt != null) {
      return 'Verified ${DateFormat('d MMM').format(document.verifiedAt!)}';
    }
    if (document.status == VerificationStatus.rejected) {
      return 'Needs retry';
    }
    return 'Complete';
  }
}

class _EmptyDocumentState extends StatelessWidget {
  const _EmptyDocumentState();

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      color: AppColors.surfaceMuted,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_upload_outlined, size: 42),
            const SizedBox(height: 12),
            Text('No documents yet', style: context.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Upload a passport, national ID, or utility bill to see the mocked verification lifecycle.',
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
