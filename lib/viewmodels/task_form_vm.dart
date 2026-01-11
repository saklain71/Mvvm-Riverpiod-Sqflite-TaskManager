
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task/models/task.dart';
import 'package:task/repositories/task_repository.dart';
import 'package:task/viewmodels/task_list_vm.dart';

class TaskFormState {
  final String title;
  final String description;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool saving;
  final String? error;

  const TaskFormState({
    this.title = '',
    this.description = '',
    this.startDate,
    this.endDate,
    this.saving = false,
    this.error,
  });

  TaskFormState copyWith({
    String? title,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    bool? saving,
    String? error,
  }) => TaskFormState(
    title: title ?? this.title,
    description: description ?? this.description,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    saving: saving ?? this.saving,
    error: error,
  );
}

class TaskFormVM extends StateNotifier<TaskFormState> {
  final Ref ref;
  final TaskRepository repo;
  TaskFormVM(this.ref, this.repo) : super(const TaskFormState());

  void setTitle(String v) => state = state.copyWith(title: v);
  void setDescription(String v) => state = state.copyWith(description: v);
  void setStartDate(DateTime d) => state = state.copyWith(startDate: d);
  void setEndDate(DateTime d) => state = state.copyWith(endDate: d);

  /// Saves and returns the created Task with its new id.
  Future<Task?> submit() async {
    if (state.title.trim().isEmpty) {
      state = state.copyWith(error: 'Please enter a task name.');
      return null;
    }
    if (state.startDate == null || state.endDate == null) {
      state = state.copyWith(error: 'Please choose start and end dates.');
      return null;
    }
    if (state.endDate!.isBefore(state.startDate!)) {
      state = state.copyWith(error: 'End date must be after start date.');
      return null;
    }
    state = state.copyWith(saving: true, error: null);
    try {
      final t = Task(
        title: state.title.trim(),
        description: state.description.trim(),
        startDate: state.startDate!,
        endDate: state.endDate!,
      );
      final id = await repo.create(t);
      // ensure list provider reflects new data
      await ref.read(taskListVMProvider.notifier).refresh();
      ref.invalidate(taskListVMProvider);
      state = const TaskFormState();
      return t.copyWith(id: id);
    } catch (e) {
      state = state.copyWith(saving: false, error: 'Failed to save: $e');
      return null;
    }
  }
}

final taskRepositoryProvider =  Provider<TaskRepository>((ref) => TaskRepository());
final taskFormVMProvider = StateNotifierProvider.autoDispose<TaskFormVM, TaskFormState>((ref) {
  final repo = ref.read(taskRepositoryProvider);
  return TaskFormVM(ref, repo);
});