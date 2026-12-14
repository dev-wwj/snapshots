import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/providers/record_repository_provider.dart';
import '../application/providers/record_store_provider.dart';
import '../data/persistence/record_repository.dart';
import 'app.dart';

Future<void> runSnapshotsApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  final repository = await RecordRepository.open();
  final container = ProviderContainer(
    overrides: [
      recordRepositoryProvider.overrideWithValue(repository),
    ],
  );
  await container.read(recordStoreProvider.notifier).loadFromDisk();
  container.read(recordStoreProvider.notifier).markPrefsPersistenceReady();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const SnapshotsApp(),
    ),
  );
}