import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:snapshots/data/persistence/record_repository.dart';

part 'record_repository_provider.g.dart';

@Riverpod(keepAlive: true)
RecordRepository recordRepository(Ref ref) {
  throw UnimplementedError('Override recordRepositoryProvider in bootstrap');
}