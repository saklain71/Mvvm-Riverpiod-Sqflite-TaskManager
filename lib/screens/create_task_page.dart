
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:task/core/theme.dart';
import 'package:task/screens/task_detail_page.dart';
import 'package:task/viewmodels/task_form_vm.dart';

class CreateTaskPage extends ConsumerWidget {
   CreateTaskPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(taskFormVMProvider);
    final vm = ref.read(taskFormVMProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Top subtle gradient like the mock
            Container(
              height: 180,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white, AppColors.bg],
                ),
              ),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Back button removed per request
                      const SizedBox(width: 8),
                      const Text('Create new task', style: TextStyle(color: Colors.black87,fontSize: 16, fontWeight: FontWeight.w600)),
                      const Spacer(),
                      // Quick link to All Tasks
                      // (Or use the snackbar VIEW action after saving)
                      TextButton(onPressed: () {}, child: const Icon(Icons.notifications_none_rounded),),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Card container
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 20, offset: Offset(0, 8))],
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Task Name', style: TextStyle(color: AppColors.textLight, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextField(onChanged: vm.setTitle, decoration: const InputDecoration(hintText: 'Task Title ...')),

                        const SizedBox(height: 18),
                        Text('Task description', style: TextStyle(color: AppColors.textLight, fontSize: 13)),
                        const SizedBox(height: 8),
                        _DescriptionField(value: state.description, onChanged: vm.setDescription),

                        const SizedBox(height: 18),
                        Row(children: [
                          Expanded(child: _DateField(label: 'Start Date', date: state.startDate, onPick: (d) => vm.setStartDate(d))),
                          const SizedBox(width: 12),
                          Expanded(child: _DateField(label: 'End Date', date: state.endDate, onPick: (d) => vm.setEndDate(d))),
                        ]),

                        if (state.error != null) ...[
                          const SizedBox(height: 12),
                          Text(state.error!, style: const TextStyle(color: Colors.redAccent)),
                        ],

                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                              textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                            ),
                            onPressed: state.saving
                                ? null
                                : () async {
                              final saved = await vm.submit();
                              if (saved != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text('Task created'),
                                    action: SnackBarAction(
                                      label: 'VIEW',
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(builder: (_) => TaskDetailPage(task: saved)),
                                        );
                                      },
                                    ),
                                  ),
                                );
                              }
                            } ,

                            child:  state.saving
                                ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.blueAccent))
                                : const Text('Create new tasks', style: TextStyle(color: Colors.white54)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DescriptionField extends StatefulWidget {
  final String value; final ValueChanged<String> onChanged;
  const _DescriptionField({required this.value, required this.onChanged});
  @override State<_DescriptionField> createState() => _DescriptionFieldState();
}

class _DescriptionFieldState extends State<_DescriptionField> {
  late final TextEditingController _c = TextEditingController(text: widget.value);
  static const int maxLen = 150;
  @override void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return Stack(alignment: Alignment.bottomRight, children: [
      TextField(
        controller: _c,
        onChanged: widget.onChanged,
        maxLines: 5,
        minLines: 4,
        maxLength: maxLen,
        decoration: const InputDecoration(
          hintText: 'task description ... ',
          counterText: '',
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(right: 12, bottom: 8),
        child: Text('${_c.text.length}/$maxLen', style: const TextStyle(color: AppColors.textLight, fontSize: 12)),
      )
    ]);
  }
}

class _DateField extends StatelessWidget {
  final String label; final DateTime? date; final ValueChanged<DateTime> onPick;
  const _DateField({required this.label, required this.date, required this.onPick});
  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('MMMM d, y');
    return SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: AppColors.textLight, fontSize: 13)),
        const SizedBox(height: 8),

        InkWell(
          onTap: () async {
            final now = DateTime.now();
            final picked = await showDatePicker(
              context: context,
              firstDate: DateTime(now.year - 3),
              lastDate: DateTime(now.year + 5),
              initialDate: date ?? now,
              helpText: label,
            );
            if (picked != null) onPick(picked);
          },
          child: InputDecorator(
            decoration: const InputDecoration(hintText: 'Pick a date'),
            child: Row(
              children: [
                const Icon(Icons.calendar_month_rounded, color: AppColors.textLight),
                const SizedBox(width: 8),
                // Let the text take remaining width and ellipsize if needed
                Expanded(
                  child: Text(
                    date == null ? 'Select date' : fmt.format(date!),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: date == null ? AppColors.textLight : AppColors.textDark,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textLight),
              ],
            ),
          ),
        )

        // InkWell(
        //   onTap: () async {
        //     final now = DateTime.now();
        //     final picked = await showDatePicker(
        //       context: context,
        //       firstDate: DateTime(now.year - 3),
        //       lastDate: DateTime(now.year + 5),
        //       initialDate: date ?? now,
        //       helpText: label,
        //     );
        //     if (picked != null) onPick(picked);
        //   },
        //   child: InputDecorator(
        //     decoration: const InputDecoration(hintText: 'Pick a date'),
        //     child: Row(children: [
        //       const Icon(Icons.calendar_month_rounded, color: AppColors.textLight),
        //       const SizedBox(width: 8),
        //       Text(date == null ? 'Select date' : fmt.format(date!), style: TextStyle(color: date == null ? AppColors.textLight : AppColors.textDark)),
        //       const  Spacer(),
        //       const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textLight),
        //     ]),
        //   ),
        // )
      ]),
    );
  }
}

