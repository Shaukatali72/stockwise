import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repository.dart';
import '../domain/record.dart';

class WorkspaceState {
  const WorkspaceState({
    this.records = const [],
    this.busy = false,
    this.error,
  });
  final List<WorkspaceRecord> records;
  final bool busy;
  final String? error;
}

class WorkspaceCubit extends Cubit<WorkspaceState> {
  WorkspaceCubit(this.repository) : super(const WorkspaceState());
  final WorkspaceRepository repository;
  Future<void> load() async {
    if (state.busy || isClosed) return;
    emit(WorkspaceState(records: state.records, busy: true));
    try {
      final records = await repository.list();
      if (!isClosed) emit(WorkspaceState(records: records));
    } on Exception {
      if (!isClosed) {
        emit(
          WorkspaceState(
            records: state.records,
            error: 'Could not load records. Retry when connected.',
          ),
        );
      }
    }
  }

  Future<bool> update(WorkspaceRecord record, String value) async {
    if (state.busy || isClosed) return false;
    emit(WorkspaceState(records: state.records, busy: true));
    try {
      final updated = await repository.update(record, value);
      if (isClosed) return false;
      emit(
        WorkspaceState(
          records: [
            for (final entry in state.records)
              entry.id == updated.id ? updated : entry,
          ],
        ),
      );
      return true;
    } on FormatException catch (e) {
      if (!isClosed) {
        emit(WorkspaceState(records: state.records, error: e.message));
      }
      return false;
    } on Exception {
      if (!isClosed) {
        emit(
          WorkspaceState(
            records: state.records,
            error: 'Update could not be confirmed. Refresh before retrying.',
          ),
        );
      }
      return false;
    }
  }
}
