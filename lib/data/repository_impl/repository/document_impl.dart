import 'package:hive/hive.dart';
import 'package:polymarq_flutter_assessment/data/local/verification_document_adapter.dart';
import 'package:polymarq_flutter_assessment/data/remote_apis/remote/document_remote_data.dart';
import 'package:polymarq_flutter_assessment/domain/models/documents/verification_document.dart';

/// Simple repository for documents: local-first, remote seed fallback.
class DocumentRepository {
  static const String boxName = 'verification_documents';
  final DocumentRemoteDataSource _remote;
  final Box<VerificationDocument> _box;

  DocumentRepository._(this._remote, this._box);

  /// Initialize Hive and open the box. Register adapters if needed.
  static Future<DocumentRepository> init(DocumentRemoteDataSource remote) async {
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(VerificationDocumentAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(DocumentTypeAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(DocumentSourceAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(VerificationStatusAdapter());
    if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(DocumentAuditEntryAdapter());
    final box = await Hive.openBox<VerificationDocument>(boxName);
    return DocumentRepository._(remote, box);
  }

  /// Get all documents (local-first, fallback to remote seed if empty)
  Future<List<VerificationDocument>> getAll() async {
    final docs = _box.values.toList();
    if (docs.isNotEmpty) return docs;
    // If local is empty, seed from remote and save
    final seeded = _remote.seedDocuments();
    await _box.addAll(seeded);
    return seeded;
  }

  /// Get a document by id
  VerificationDocument? getById(String id) => _box.get(id);

  /// Add or update a document
  Future<void> upsert(VerificationDocument doc) => _box.put(doc.id, doc);

  /// Delete a document by id
  Future<void> delete(String id) => _box.delete(id);

  /// Clear all documents
  Future<void> clear() => _box.clear();
}
