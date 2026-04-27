enum DocumentType { nationalId, passport, utilityBill }

enum DocumentSource { files, camera }

enum VerificationStatus { uploaded, pending, processing, verified, rejected }

class DocumentDraft {
  const DocumentDraft({
    required this.type,
    required this.source,
    required this.fileName,
    required this.fileExtension,
    required this.filePath,
    required this.sizeBytes,
    required this.checksum,
  });

  final DocumentType type;
  final DocumentSource source;
  final String fileName;
  final String fileExtension;
  final String filePath;
  final int sizeBytes;
  final String checksum;
}

class DocumentAuditEntry {
  const DocumentAuditEntry({
    required this.id,
    required this.message,
    required this.createdAt,
  });

  factory DocumentAuditEntry.fromJson(Map<String, dynamic> json) {
    return DocumentAuditEntry(
      id: json['id'] as String,
      message: json['message'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String message;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'message': message,
    'createdAt': createdAt.toIso8601String(),
  };
}

class DocumentStatusSnapshot {
  const DocumentStatusSnapshot({
    required this.status,
    required this.progress,
    required this.stage,
    required this.confidence,
    required this.issues,
    this.rejectionReason,
    this.verifiedAt,
    this.expiresAt,
  });

  final VerificationStatus status;
  final double progress;
  final String stage;
  final double confidence;
  final List<String> issues;
  final String? rejectionReason;
  final DateTime? verifiedAt;
  final DateTime? expiresAt;

  bool get isTerminal =>
      status == VerificationStatus.verified ||
      status == VerificationStatus.rejected;
}

class VerificationDocument {
  const VerificationDocument({
    required this.id,
    required this.type,
    required this.source,
    required this.fileName,
    required this.fileExtension,
    required this.filePath,
    required this.sizeBytes,
    required this.checksum,
    required this.status,
    required this.uploadedAt,
    required this.estimatedProcessingTimeSeconds,
    required this.progress,
    required this.stage,
    required this.confidence,
    required this.issues,
    required this.auditTrail,
    this.rejectionReason,
    this.verifiedAt,
    this.expiresAt,
  });

  factory VerificationDocument.fromJson(Map<String, dynamic> json) {
    return VerificationDocument(
      id: json['id'] as String,
      type: DocumentType.values.byName(json['type'] as String),
      source: DocumentSource.values.byName(json['source'] as String),
      fileName: json['fileName'] as String,
      fileExtension: json['fileExtension'] as String,
      filePath: json['filePath'] as String,
      sizeBytes: json['sizeBytes'] as int,
      checksum: json['checksum'] as String,
      status: VerificationStatus.values.byName(json['status'] as String),
      uploadedAt: DateTime.parse(json['uploadedAt'] as String),
      estimatedProcessingTimeSeconds:
          json['estimatedProcessingTimeSeconds'] as int,
      progress: (json['progress'] as num).toDouble(),
      stage: json['stage'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      issues: (json['issues'] as List<dynamic>? ?? const [])
          .cast<String>()
          .toList(growable: false),
      rejectionReason: json['rejectionReason'] as String?,
      verifiedAt: json['verifiedAt'] == null
          ? null
          : DateTime.parse(json['verifiedAt'] as String),
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.parse(json['expiresAt'] as String),
      auditTrail: (json['auditTrail'] as List<dynamic>? ?? const [])
          .map(
            (item) => DocumentAuditEntry.fromJson(item as Map<String, dynamic>),
          )
          .toList(growable: false),
    );
  }

  final String id;
  final DocumentType type;
  final DocumentSource source;
  final String fileName;
  final String fileExtension;
  final String filePath;
  final int sizeBytes;
  final String checksum;
  final VerificationStatus status;
  final DateTime uploadedAt;
  final int estimatedProcessingTimeSeconds;
  final double progress;
  final String stage;
  final double confidence;
  final List<String> issues;
  final String? rejectionReason;
  final DateTime? verifiedAt;
  final DateTime? expiresAt;
  final List<DocumentAuditEntry> auditTrail;

  bool get isTerminal =>
      status == VerificationStatus.verified ||
      status == VerificationStatus.rejected;

  VerificationDocument copyWith({
    VerificationStatus? status,
    DateTime? uploadedAt,
    int? estimatedProcessingTimeSeconds,
    double? progress,
    String? stage,
    double? confidence,
    List<String>? issues,
    String? rejectionReason,
    bool clearRejectionReason = false,
    DateTime? verifiedAt,
    bool clearVerifiedAt = false,
    DateTime? expiresAt,
    bool clearExpiresAt = false,
    List<DocumentAuditEntry>? auditTrail,
  }) {
    return VerificationDocument(
      id: id,
      type: type,
      source: source,
      fileName: fileName,
      fileExtension: fileExtension,
      filePath: filePath,
      sizeBytes: sizeBytes,
      checksum: checksum,
      status: status ?? this.status,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      estimatedProcessingTimeSeconds:
          estimatedProcessingTimeSeconds ?? this.estimatedProcessingTimeSeconds,
      progress: progress ?? this.progress,
      stage: stage ?? this.stage,
      confidence: confidence ?? this.confidence,
      issues: issues ?? this.issues,
      rejectionReason: clearRejectionReason
          ? null
          : (rejectionReason ?? this.rejectionReason),
      verifiedAt: clearVerifiedAt ? null : (verifiedAt ?? this.verifiedAt),
      expiresAt: clearExpiresAt ? null : (expiresAt ?? this.expiresAt),
      auditTrail: auditTrail ?? this.auditTrail,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'source': source.name,
    'fileName': fileName,
    'fileExtension': fileExtension,
    'filePath': filePath,
    'sizeBytes': sizeBytes,
    'checksum': checksum,
    'status': status.name,
    'uploadedAt': uploadedAt.toIso8601String(),
    'estimatedProcessingTimeSeconds': estimatedProcessingTimeSeconds,
    'progress': progress,
    'stage': stage,
    'confidence': confidence,
    'issues': issues,
    'rejectionReason': rejectionReason,
    'verifiedAt': verifiedAt?.toIso8601String(),
    'expiresAt': expiresAt?.toIso8601String(),
    'auditTrail': auditTrail.map((entry) => entry.toJson()).toList(),
  };
}

extension DocumentTypeLabel on DocumentType {
  String get label {
    switch (this) {
      case DocumentType.nationalId:
        return 'National ID';
      case DocumentType.passport:
        return 'Passport';
      case DocumentType.utilityBill:
        return 'Utility Bill';
    }
  }
}

extension DocumentSourceLabel on DocumentSource {
  String get label {
    switch (this) {
      case DocumentSource.files:
        return 'File upload';
      case DocumentSource.camera:
        return 'Camera capture';
    }
  }
}

extension VerificationStatusLabel on VerificationStatus {
  String get label {
    switch (this) {
      case VerificationStatus.uploaded:
        return 'Uploaded';
      case VerificationStatus.pending:
        return 'Pending';
      case VerificationStatus.processing:
        return 'Processing';
      case VerificationStatus.verified:
        return 'Verified';
      case VerificationStatus.rejected:
        return 'Rejected';
    }
  }
}
