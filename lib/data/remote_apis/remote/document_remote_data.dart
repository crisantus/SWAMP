// This file provides a mock remote data source for document verification.
// It simulates uploading, status streaming, and seeding of verification documents.

import 'dart:async';
import 'dart:math';

import 'package:polymarq_flutter_assessment/domain/models/documents/verification_document.dart';

/// Represents the result of a document upload, including an ID, upload time, and estimated processing time.
class UploadReceipt {
  const UploadReceipt({required this.id, required this.uploadedAt, required this.estimatedProcessingTimeSeconds});

  final String id;
  final DateTime uploadedAt;
  final int estimatedProcessingTimeSeconds;
}

/// Simulates a remote data source for document verification.
/// Provides methods to upload documents, stream status updates, fetch status, and seed mock documents.
class DocumentRemoteDataSource {
  /// Simulates uploading a document draft and returns a mock [UploadReceipt].
  Future<UploadReceipt> upload(DocumentDraft draft) async {
    // Simulate network delay
    await Future<void>.delayed(const Duration(milliseconds: 500));

    return UploadReceipt(
      id: 'doc-${DateTime.now().microsecondsSinceEpoch}',
      uploadedAt: DateTime.now(),
      estimatedProcessingTimeSeconds: _estimateProcessingTime(draft),
    );
  }

  /// Simulates a WebSocket connection that streams live status updates for a document.
  /// Yields [DocumentStatusSnapshot]s every second until a terminal state is reached.
  Stream<DocumentStatusSnapshot> connect(VerificationDocument document) async* {
    while (true) {
      final snapshot = _buildSnapshot(document, now: DateTime.now());
      yield snapshot;

      if (snapshot.isTerminal) {
        break;
      }

      // Simulate real-time update interval
      await Future<void>.delayed(const Duration(seconds: 1));
    }
  }

  /// Simulates fetching the current status of a document (e.g., via HTTP GET).
  Future<DocumentStatusSnapshot> fetchStatus(VerificationDocument document) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return _buildSnapshot(document, now: DateTime.now());
  }

  /// Returns a list of mock [VerificationDocument]s for seeding the app with sample data.
  List<VerificationDocument> seedDocuments() {
    final now = DateTime.now();

    return [
      // Example: a passport document in processing state
      VerificationDocument(
        id: 'doc-1',
        type: DocumentType.passport,
        source: DocumentSource.files,
        fileName: 'passport_front.jpg',
        fileExtension: 'jpg',
        filePath: '/mock/passport_front.jpg',
        sizeBytes: 184000,
        checksum: 'seed-passport-1',
        status: VerificationStatus.processing,
        uploadedAt: now.subtract(const Duration(seconds: 18)),
        estimatedProcessingTimeSeconds: 65,
        progress: 0.32,
        stage: 'OCR extraction',
        confidence: 0.62,
        issues: const [],
        auditTrail: [
          DocumentAuditEntry(id: 'audit-1', message: 'Upload accepted by mock API.', createdAt: now.subtract(const Duration(seconds: 18))),
          DocumentAuditEntry(
            id: 'audit-2',
            message: 'WebSocket stream connected for live status updates.',
            createdAt: now.subtract(const Duration(seconds: 17)),
          ),
        ],
      ),
      // Example: a utility bill document that was rejected
      VerificationDocument(
        id: 'doc-2',
        type: DocumentType.utilityBill,
        source: DocumentSource.files,
        fileName: 'utility_bill_blur.png',
        fileExtension: 'png',
        filePath: '/mock/utility_bill_blur.png',
        sizeBytes: 46000,
        checksum: 'seed-utility-2',
        status: VerificationStatus.rejected,
        uploadedAt: now.subtract(const Duration(days: 1)),
        estimatedProcessingTimeSeconds: 54,
        progress: 1,
        stage: 'Review completed',
        confidence: 0.31,
        issues: const ['Glare obscures the service address', 'Image edges are cropped'],
        rejectionReason: 'Image quality is too low. Retake the document in brighter lighting.',
        auditTrail: [
          DocumentAuditEntry(id: 'audit-3', message: 'Upload accepted by mock API.', createdAt: now.subtract(const Duration(days: 1))),
          DocumentAuditEntry(id: 'audit-4', message: 'Document rejected after manual review.', createdAt: now.subtract(const Duration(hours: 23))),
        ],
      ),
    ];
  }

  /// Builds a [DocumentStatusSnapshot] for a given document at a specific time.
  /// Simulates the document's progress through various verification stages.
  DocumentStatusSnapshot _buildSnapshot(VerificationDocument document, {required DateTime now}) {
    final total = max(document.estimatedProcessingTimeSeconds, 1);
    final elapsedSeconds = now.difference(document.uploadedAt).inSeconds.clamp(0, total);
    final rawProgress = elapsedSeconds / total;
    final finalStateRejected = _shouldReject(document);

    // Stage 1: Just uploaded
    if (elapsedSeconds <= 1) {
      return const DocumentStatusSnapshot(status: VerificationStatus.uploaded, progress: 0.04, stage: 'Upload received', confidence: 0, issues: []);
    }

    // Stage 2: Pending (queued for validation)
    if (rawProgress < 0.18) {
      return DocumentStatusSnapshot(
        status: VerificationStatus.pending,
        progress: 0.12 + (rawProgress * 0.18),
        stage: 'Queued for checksum validation',
        confidence: 0.18,
        issues: const [],
      );
    }

    // Stage 3: Processing (OCR, security, compliance)
    if (rawProgress < 1) {
      return DocumentStatusSnapshot(
        status: VerificationStatus.processing,
        progress: (rawProgress * 0.88).clamp(0.22, 0.96),
        stage: _processingStage(rawProgress),
        confidence: (0.38 + (rawProgress * 0.5)).clamp(0.38, 0.89),
        issues: const [],
      );
    }

    // Stage 4: Terminal state (rejected or verified)
    if (finalStateRejected) {
      return DocumentStatusSnapshot(
        status: VerificationStatus.rejected,
        progress: 1,
        stage: 'Review completed',
        confidence: 0.34,
        issues: _rejectionIssues(document),
        rejectionReason: 'Image quality is too low. Retake the document in brighter lighting.',
      );
    }

    // Stage 5: Verified
    return DocumentStatusSnapshot(
      status: VerificationStatus.verified,
      progress: 1,
      stage: 'Verification complete',
      confidence: 0.97,
      issues: const [],
      verifiedAt: document.uploadedAt.add(Duration(seconds: total)),
      expiresAt: _expiryFor(document),
    );
  }

  /// Returns the expiry date for a document based on its type.
  DateTime _expiryFor(VerificationDocument document) {
    return switch (document.type) {
      DocumentType.passport => document.uploadedAt.add(const Duration(days: 365)),
      DocumentType.nationalId => document.uploadedAt.add(const Duration(days: 730)),
      DocumentType.utilityBill => document.uploadedAt.add(const Duration(days: 90)),
    };
  }

  /// Estimates the processing time for a document draft based on its type and size.
  int _estimateProcessingTime(DocumentDraft draft) {
    final base = switch (draft.type) {
      DocumentType.passport => 58,
      DocumentType.nationalId => 46,
      DocumentType.utilityBill => 52,
    };
    final sizeFactor = (draft.sizeBytes / 100000).round().clamp(0, 25);
    return (base + sizeFactor).clamp(30, 95);
  }

  /// Returns the current processing stage string based on progress value.
  String _processingStage(double progress) {
    if (progress < 0.35) {
      return 'OCR extraction';
    }
    if (progress < 0.65) {
      return 'Security feature analysis';
    }
    return 'Compliance review';
  }

  /// Returns a list of issues explaining why a document was rejected.
  List<String> _rejectionIssues(VerificationDocument document) {
    final fileName = document.fileName.toLowerCase();
    if (fileName.contains('blur')) {
      return const ['Glare obscures the service address', 'Image edges are cropped'];
    }
    if (document.sizeBytes < 50000) {
      return const ['File resolution is too low for OCR', 'Portrait zone is unreadable'];
    }
    return const ['Document number is partially obscured', 'Capture angle prevents full review'];
  }

  /// Determines if a document should be rejected based on its file name, size, or checksum.
  bool _shouldReject(VerificationDocument document) {
    final fileName = document.fileName.toLowerCase();
    if (fileName.contains('reject') || fileName.contains('blur') || fileName.contains('fail')) {
      return true;
    }

    if (document.sizeBytes < 50000) {
      return true;
    }

    // Randomly reject some documents based on checksum for variety in mock data
    return document.checksum.hashCode.abs() % 7 == 0;
  }
}
