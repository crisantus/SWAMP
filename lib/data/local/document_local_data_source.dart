import 'package:hive/hive.dart';
import 'package:polymarq_flutter_assessment/domain/models/documents/verification_document.dart';
import 'verification_document_adapter.dart';

/// Local data source for VerificationDocument using Hive
class DocumentLocalDataSource {
  static const String boxName = 'verification_documents';
  final Box<VerificationDocument> _box;

  DocumentLocalDataSource._(this._box);

  /// Initializes Hive and opens the box. Registers all adapters.
  static Future<DocumentLocalDataSource> init() async {
    Hive.registerAdapter(VerificationDocumentAdapter());
    Hive.registerAdapter(DocumentTypeAdapter());
    Hive.registerAdapter(DocumentSourceAdapter());
    Hive.registerAdapter(VerificationStatusAdapter());
    Hive.registerAdapter(DocumentAuditEntryAdapter());
    final box = await Hive.openBox<VerificationDocument>(boxName);
    return DocumentLocalDataSource._(box);
  }

  /// Get all documents
  List<VerificationDocument> getAll() => _box.values.toList();

  /// Get a document by id
  VerificationDocument? getById(String id) => _box.get(id);

  /// Add or update a document
  Future<void> put(VerificationDocument doc) => _box.put(doc.id, doc);

  /// Delete a document by id
  Future<void> delete(String id) => _box.delete(id);

  /// Clear all documents
  Future<void> clear() => _box.clear();
}
