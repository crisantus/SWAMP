import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:polymarq_flutter_assessment/presentation/screens/tasks/task_board_screen.dart';
import 'package:polymarq_flutter_assessment/presentation/screens/documents/document_list_screen.dart';

@RoutePage()
class BottomNavScreen extends ConsumerStatefulWidget {
  const BottomNavScreen({super.key});

  @override
  ConsumerState<BottomNavScreen> createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends ConsumerState<BottomNavScreen> {
  int _selectedIndex = 0;
  static const _pages = <Widget>[TaskBoardScreen(), DocumentListScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.view_kanban_outlined), label: 'Task Board'),
          BottomNavigationBarItem(icon: Icon(Icons.verified_user_outlined), label: 'Verification'),
        ],
      ),
    );
  }
}
