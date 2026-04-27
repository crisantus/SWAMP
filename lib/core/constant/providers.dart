import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:polymarq_flutter_assessment/core/services/reminder_scheduler.dart';
import 'package:polymarq_flutter_assessment/data/remote_apis/remote/document_remote_data.dart';
import 'package:polymarq_flutter_assessment/data/remote_apis/remote/task_remote_data.dart';
import 'package:polymarq_flutter_assessment/data/repository_impl/repository/document_impl.dart';
import 'package:polymarq_flutter_assessment/data/repository_impl/repository/task_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main().');
});

final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  return LocalReminderScheduler();
});

final taskRemoteDataSourceProvider = Provider<TaskRemoteDataSource>((ref) {
  return TaskRemoteDataSource();
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(ref.watch(sharedPreferencesProvider), ref.watch(taskRemoteDataSourceProvider));
});

final documentRemoteDataSourceProvider = Provider<DocumentRemoteDataSource>((ref) {
  return DocumentRemoteDataSource();
});

/// Async provider for initializing the DocumentRepository with Hive
final documentRepositoryProvider = FutureProvider<DocumentRepository>((ref) async {
  final remote = ref.watch(documentRemoteDataSourceProvider);
  return await DocumentRepository.init(remote);
});
