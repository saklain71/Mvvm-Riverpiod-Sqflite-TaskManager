

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task/models/task.dart';
import 'package:task/viewmodels/task_form_vm.dart';

class TaskListVM extends AsyncNotifier<List<Task>> {
  @override
  Future<List<Task>> build() async {
    final repo = ref.read(taskRepositoryProvider);
    return repo.all();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final repo = ref.read(taskRepositoryProvider);
    final items = await repo.all();
    state = AsyncData(items);
  }

  Future<void> markComplete(Task t) async {
    final repo = ref.read(taskRepositoryProvider);
    if (t.id != null) await repo.setStatus(t.id!, 'complete');
    await refresh();
  }

  Future<void> deleteTask(Task t) async {
    final repo = ref.read(taskRepositoryProvider);
    if (t.id != null) await repo.delete(t.id!);
    await refresh();
  }
}

final taskListVMProvider = AsyncNotifierProvider<TaskListVM, List<Task>>(TaskListVM.new);


final summaryProvider = Provider<({int assigned, int completed})>((ref) {
  final async = ref.watch(taskListVMProvider);

  return async.maybeWhen(
    data: (list) {
      final completed = list.where((t) => t.status == 'complete').length;
      final assigned  = list.length - completed;
      return (assigned: assigned, completed: completed);
    },
    orElse: () => (assigned: 0, completed: 0),
  );
});