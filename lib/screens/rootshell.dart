import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'all_tasks_page.dart';
import 'create_task_page.dart';
import 'homePage.dart';


// Global bottom-nav index provider so any page can switch tabs
final navIndexProvider = StateProvider<int>((ref) => 0);

class RootShell extends ConsumerWidget {
  const fRootShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(navIndexProvider);

    return Scaffold(
      // backgroundColor: CupertinoColors.systemGreen,
      body: IndexedStack(
        index: index,
        children:  [
          HomePage(),
          CreateTaskPage(),
          AllTasksPage(),
        ],
      ),
      bottomNavigationBar: Container(
        clipBehavior: Clip.hardEdge,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
          boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 20, offset: Offset(0, -6))],
        ),
        child: SafeArea(
          top: false,
          child: NavigationBarTheme(
            data: NavigationBarThemeData(
              labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
                    (Set<WidgetState> states) => states.contains(WidgetState.selected)
                    ? const TextStyle(color: Colors.blue)
                    : const TextStyle(color: Colors.black),
              ),
            ),
            child: NavigationBar(
              selectedIndex: index,
              height: 68,
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.grey,
              indicatorColor: const Color(0xFF979bfe),
               onDestinationSelected: (i) => ref.read(navIndexProvider.notifier).state = i,
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_rounded), label: ''),
                NavigationDestination(icon: Icon(Icons.assignment), label: ''),
                NavigationDestination(icon: Icon(Icons.calendar_month_rounded), label: ''),
              ],
            ),
          ),
        ),
      ),
    );
  }
}