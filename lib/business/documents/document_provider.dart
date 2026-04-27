import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:polymarq_flutter_assessment/core/constant/providers.dart';
import 'package:polymarq_flutter_assessment/domain/models/documents/verification_document.dart';

/// State for the document dashboard
class DocumentDashboardState {
  final List<VerificationDocument> documents;
  final bool useRealtimeStream;
  DocumentDashboardState({required this.documents, required this.useRealtimeStream});

  DocumentDashboardState copyWith({List<VerificationDocument>? documents, bool? useRealtimeStream}) {
    return DocumentDashboardState(documents: documents ?? this.documents, useRealtimeStream: useRealtimeStream ?? this.useRealtimeStream);
  }
}

/// Notifier for managing document dashboard state
class DocumentDashboardNotifier extends AsyncNotifier<DocumentDashboardState> {
  /// Delete a document by id and update state
  Future<void> deleteDocument(String documentId) async {
    final repo = await ref.watch(documentRepositoryProvider.future);
    await repo.delete(documentId);
    final current = state.asData?.value.documents ?? await repo.getAll();
    final newDocs = current.where((doc) => doc.id != documentId).toList();
    final currentState = state.value ?? DocumentDashboardState(documents: newDocs, useRealtimeStream: true);
    state = AsyncData(currentState.copyWith(documents: newDocs));
  }

  @override
  FutureOr<DocumentDashboardState> build() async {
    // Load saved documents from repository (local storage or mock)
    final repo = await ref.watch(documentRepositoryProvider.future);
    final documents = await repo.getAll();
    return DocumentDashboardState(documents: documents, useRealtimeStream: true);
  }

  /// Refresh the status of a document (mock: fetches new status from remote and updates local)
  Future<void> refreshDocument(String documentId) async {
    final repo = await ref.watch(documentRepositoryProvider.future);
    final remote = ref.read(documentRemoteDataSourceProvider);
    final current = state.asData?.value.documents ?? await repo.getAll();
    final index = current.indexWhere((doc) => doc.id == documentId);
    if (index == -1) return;
    final doc = current[index];
    final snapshot = await remote.fetchStatus(doc);
    final updated = doc.copyWith(
      status: snapshot.status,
      progress: snapshot.progress,
      stage: snapshot.stage,
      confidence: snapshot.confidence,
      issues: snapshot.issues,
      rejectionReason: snapshot.rejectionReason,
      verifiedAt: snapshot.verifiedAt,
      expiresAt: snapshot.expiresAt,
      auditTrail: [
        ...doc.auditTrail,
        DocumentAuditEntry(id: 'audit-refresh-${DateTime.now().microsecondsSinceEpoch}', message: 'Status refreshed.', createdAt: DateTime.now()),
      ],
    );
    await repo.upsert(updated);
    final newDocs = [...current];
    newDocs[index] = updated;
    final currentState = state.value ?? DocumentDashboardState(documents: newDocs, useRealtimeStream: true);
    state = AsyncData(currentState.copyWith(documents: newDocs));
  }

  /// Upload a new document draft and stream its status updates
  Future<void> uploadDraft(DocumentDraft draft) async {
    final repo = await ref.watch(documentRepositoryProvider.future);
    final remote = ref.read(documentRemoteDataSourceProvider);
    final receipt = await remote.upload(draft);
    final now = DateTime.now();
    var doc = VerificationDocument(
      id: receipt.id,
      type: draft.type,
      source: draft.source,
      fileName: draft.fileName,
      fileExtension: draft.fileExtension,
      filePath: draft.filePath,
      sizeBytes: draft.sizeBytes,
      checksum: draft.checksum,
      status: VerificationStatus.uploaded,
      uploadedAt: receipt.uploadedAt,
      estimatedProcessingTimeSeconds: receipt.estimatedProcessingTimeSeconds,
      progress: 0.0,
      stage: 'Uploaded',
      confidence: 0.0,
      issues: [],
      auditTrail: [DocumentAuditEntry(id: 'audit-upload-${now.microsecondsSinceEpoch}', message: 'Document uploaded.', createdAt: now)],
      rejectionReason: null,
      verifiedAt: null,
      expiresAt: null,
    );
    await repo.upsert(doc);
    List<VerificationDocument> newDocs = [...(state.asData?.value.documents ?? await repo.getAll()), doc];
    var currentState = state.value ?? DocumentDashboardState(documents: newDocs, useRealtimeStream: true);
    state = AsyncData(currentState.copyWith(documents: newDocs));

    // Start streaming status updates
    remote.connect(doc).listen((snapshot) async {
      doc = doc.copyWith(
        status: snapshot.status,
        progress: snapshot.progress,
        stage: snapshot.stage,
        confidence: snapshot.confidence,
        issues: snapshot.issues,
        rejectionReason: snapshot.rejectionReason,
        verifiedAt: snapshot.verifiedAt,
        expiresAt: snapshot.expiresAt,
        auditTrail: [
          ...doc.auditTrail,
          DocumentAuditEntry(
            id: 'audit-stream-${DateTime.now().microsecondsSinceEpoch}',
            message: 'Status streamed update.',
            createdAt: DateTime.now(),
          ),
        ],
      );
      await repo.upsert(doc);
      final idx = newDocs.indexWhere((d) => d.id == doc.id);
      if (idx != -1) {
        newDocs[idx] = doc;
        currentState = state.value ?? DocumentDashboardState(documents: newDocs, useRealtimeStream: true);
        state = AsyncData(currentState.copyWith(documents: newDocs));
      }
      if (snapshot.isTerminal) {
        // Stop listening
        return;
      }
    });
  }

  /// Retry a rejected document: reset status, progress, and clear rejection reason, then stream updates
  Future<void> retryDocument(String documentId) async {
    final repo = await ref.watch(documentRepositoryProvider.future);
    final remote = ref.read(documentRemoteDataSourceProvider);
    final current = state.asData?.value.documents ?? await repo.getAll();
    final index = current.indexWhere((doc) => doc.id == documentId);
    if (index == -1) return;
    var doc = current[index];
    if (doc.status != VerificationStatus.rejected) return;
    final now = DateTime.now();
    doc = doc.copyWith(
      status: VerificationStatus.pending,
      progress: 0.0,
      stage: 'Queued for verification',
      confidence: 0.0,
      issues: [],
      rejectionReason: null,
      clearRejectionReason: true,
      verifiedAt: null,
      clearVerifiedAt: true,
      auditTrail: [
        ...doc.auditTrail,
        DocumentAuditEntry(id: 'audit-${now.microsecondsSinceEpoch}', message: 'Retry requested. Document re-queued.', createdAt: now),
      ],
    );
    await repo.upsert(doc);
    final newDocs = [...current];
    newDocs[index] = doc;
    var currentState = state.value ?? DocumentDashboardState(documents: newDocs, useRealtimeStream: true);
    state = AsyncData(currentState.copyWith(documents: newDocs));

    // Start streaming status updates
    remote.connect(doc).listen((snapshot) async {
      doc = doc.copyWith(
        status: snapshot.status,
        progress: snapshot.progress,
        stage: snapshot.stage,
        confidence: snapshot.confidence,
        issues: snapshot.issues,
        rejectionReason: snapshot.rejectionReason,
        verifiedAt: snapshot.verifiedAt,
        expiresAt: snapshot.expiresAt,
        auditTrail: [
          ...doc.auditTrail,
          DocumentAuditEntry(
            id: 'audit-stream-${DateTime.now().microsecondsSinceEpoch}',
            message: 'Status streamed update.',
            createdAt: DateTime.now(),
          ),
        ],
      );
      await repo.upsert(doc);
      final idx = newDocs.indexWhere((d) => d.id == doc.id);
      if (idx != -1) {
        newDocs[idx] = doc;
        currentState = state.value ?? DocumentDashboardState(documents: newDocs, useRealtimeStream: true);
        state = AsyncData(currentState.copyWith(documents: newDocs));
      }
      if (snapshot.isTerminal) {
        // Stop listening
        return;
      }
    });
  }
}

final documentDashboardProvider = AsyncNotifierProvider<DocumentDashboardNotifier, DocumentDashboardState>(DocumentDashboardNotifier.new);
