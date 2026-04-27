import 'package:hive/hive.dart';
import 'package:polymarq_flutter_assessment/domain/models/documents/verification_document.dart';

/// Hive adapter for DocumentType enum
class DocumentTypeAdapter extends TypeAdapter<DocumentType> {
  @override
  final int typeId = 1;

  @override
  DocumentType read(BinaryReader reader) {
    return DocumentType.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, DocumentType obj) {
    writer.writeByte(obj.index);
  }
}

/// Hive adapter for DocumentSource enum
class DocumentSourceAdapter extends TypeAdapter<DocumentSource> {
  @override
  final int typeId = 2;

  @override
  DocumentSource read(BinaryReader reader) {
    return DocumentSource.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, DocumentSource obj) {
    writer.writeByte(obj.index);
  }
}

/// Hive adapter for VerificationStatus enum
class VerificationStatusAdapter extends TypeAdapter<VerificationStatus> {
  @override
  final int typeId = 3;

  @override
  VerificationStatus read(BinaryReader reader) {
    return VerificationStatus.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, VerificationStatus obj) {
    writer.writeByte(obj.index);
  }
}

/// Hive adapter for DocumentAuditEntry
class DocumentAuditEntryAdapter extends TypeAdapter<DocumentAuditEntry> {
  @override
  final int typeId = 4;

  @override
  DocumentAuditEntry read(BinaryReader reader) {
    return DocumentAuditEntry(
      id: reader.readString(),
      message: reader.readString(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, DocumentAuditEntry obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.message);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}

/// Hive adapter for VerificationDocument
class VerificationDocumentAdapter extends TypeAdapter<VerificationDocument> {
  @override
  final int typeId = 0;

  @override
  VerificationDocument read(BinaryReader reader) {
    // Read fields in the same order as written
    return VerificationDocument(
      id: reader.readString(),
      type: DocumentType.values[reader.readByte()],
      source: DocumentSource.values[reader.readByte()],
      fileName: reader.readString(),
      fileExtension: reader.readString(),
      filePath: reader.readString(),
      sizeBytes: reader.readInt(),
      checksum: reader.readString(),
      status: VerificationStatus.values[reader.readByte()],
      uploadedAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      estimatedProcessingTimeSeconds: reader.readInt(),
      progress: reader.readDouble(),
      stage: reader.readString(),
      confidence: reader.readDouble(),
      issues: reader.readList().cast<String>(),
      rejectionReason: reader.readBool() ? reader.readString() : null,
      verifiedAt: reader.readBool() ? DateTime.fromMillisecondsSinceEpoch(reader.readInt()) : null,
      expiresAt: reader.readBool() ? DateTime.fromMillisecondsSinceEpoch(reader.readInt()) : null,
      auditTrail: reader.readList().cast<DocumentAuditEntry>(),
    );
  }

  @override
  void write(BinaryWriter writer, VerificationDocument obj) {
    // Write fields in a fixed order
    writer.writeString(obj.id);
    writer.writeByte(obj.type.index);
    writer.writeByte(obj.source.index);
    writer.writeString(obj.fileName);
    writer.writeString(obj.fileExtension);
    writer.writeString(obj.filePath);
    writer.writeInt(obj.sizeBytes);
    writer.writeString(obj.checksum);
    writer.writeByte(obj.status.index);
    writer.writeInt(obj.uploadedAt.millisecondsSinceEpoch);
    writer.writeInt(obj.estimatedProcessingTimeSeconds);
    writer.writeDouble(obj.progress);
    writer.writeString(obj.stage);
    writer.writeDouble(obj.confidence);
    writer.writeList(obj.issues);
    writer.writeBool(obj.rejectionReason != null);
    if (obj.rejectionReason != null) writer.writeString(obj.rejectionReason!);
    writer.writeBool(obj.verifiedAt != null);
    if (obj.verifiedAt != null) writer.writeInt(obj.verifiedAt!.millisecondsSinceEpoch);
    writer.writeBool(obj.expiresAt != null);
    if (obj.expiresAt != null) writer.writeInt(obj.expiresAt!.millisecondsSinceEpoch);
    writer.writeList(obj.auditTrail);
  }
}
