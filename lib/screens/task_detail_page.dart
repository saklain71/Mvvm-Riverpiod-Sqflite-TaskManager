
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:task/core/theme.dart';
import 'package:task/models/task.dart';
import 'package:task/viewmodels/task_form_vm.dart';
import 'package:task/viewmodels/task_list_vm.dart';

class TaskDetailPage extends ConsumerStatefulWidget {
  final Task task;
  const TaskDetailPage({super.key, required this.task});

  @override
  ConsumerState<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends ConsumerState<TaskDetailPage> {
  late TextEditingController titleC;
  late TextEditingController descC;
  DateTime? startDate;
  DateTime? endDate;

  @override
  void initState() {
    super.initState();
    titleC = TextEditingController(text: widget.task.title);
    descC = TextEditingController(text: widget.task.description);
    startDate = widget.task.startDate;
    endDate = widget.task.endDate;
  }

  @override
  void dispose() {
    titleC.dispose();
    descC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(taskRepositoryProvider);

    Future<void> pick(bool isStart) async {
      final now = DateTime.now();
      final picked = await showDatePicker(
        context: context,
        firstDate: DateTime(now.year - 3),
        lastDate: DateTime(now.year + 5),
        initialDate: (isStart ? startDate : endDate) ?? now,
      );
      if (picked != null) setState(() => isStart ? startDate = picked : endDate = picked);
    }

    Future<void> save() async {
      final t = widget.task.copyWith(
        title: titleC.text.trim(),
        description: descC.text.trim(),
        startDate: startDate,
        endDate: endDate,
      );
      await repo.update(t);
      await ref.read(taskListVMProvider.notifier).refresh();
      if (mounted) { Navigator.pop(context); }
    }

    Future<void> complete() async {
      if (widget.task.id != null) {
        await repo.setStatus(widget.task.id!, 'complete');
        await ref.read(taskListVMProvider.notifier).refresh();
        if (mounted) Navigator.pop(context);
      }
    }

    Future<void> delete() async {
      if (widget.task.id != null) {
        await repo.delete(widget.task.id!);
        await ref.read(taskListVMProvider.notifier).refresh();
        if (mounted) Navigator.pop(context);
      }
    }

    final fmt = DateFormat('MMMM d, y');

    return Scaffold(
      appBar: AppBar(
        title: const Text('View Task'),
        actions: [
          TextButton(onPressed: delete, child: const Text('Delete', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 20, offset: Offset(0, 8))],
            ),
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Task Name', style: TextStyle(color: AppColors.textLight, fontSize: 13)),
              const SizedBox(height: 8),
              TextField(controller: titleC, decoration: const InputDecoration(hintText: 'Task title')),
              const SizedBox(height: 18),
              const Text('Task description', style: TextStyle(color: AppColors.textLight, fontSize: 13)),
              const SizedBox(height: 8),
              TextField(controller: descC, maxLines: 5, minLines: 4, decoration: const InputDecoration(hintText: 'Description')),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(
                  child: _DetailDate(label: 'Start Date', text: fmt.format(startDate ?? DateTime.now()), onTap: () => pick(true)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DetailDate(label: 'End Date', text: fmt.format(endDate ?? DateTime.now()), onTap: () => pick(false)),
                ),
              ]),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(onPressed: save, child: const Text('Save changes')),
              ),
              const SizedBox(height: 12),
              if (widget.task.status != 'complete')
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(onPressed: complete, child: const Text('Mark Complete')),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _DetailDate extends StatelessWidget {
  final String label; final String text; final VoidCallback onTap;
  const _DetailDate({required this.label, required this.text, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: AppColors.textLight, fontSize: 13)),
      const SizedBox(height: 8),
      InkWell(
        onTap: onTap,
        child: InputDecorator(
          decoration: const InputDecoration(hintText: 'Pick a date'),
          child: Row(children: [
            const Icon(Icons.calendar_month_rounded, color: AppColors.textLight),
            const SizedBox(width: 8),
            Expanded(child: Text(text, overflow: TextOverflow.ellipsis)),
            const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textLight),
          ]),
        ),
      )
    ]);
  }
}

