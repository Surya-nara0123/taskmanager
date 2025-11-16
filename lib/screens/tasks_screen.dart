import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/task_list.dart';
import 'add_edit_task_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: TaskCategory.all.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Manager'),
        bottom: TabBar(
          controller: _tabController,
          tabs: TaskCategory.all.map((category) {
            return Tab(text: TaskCategory.getDisplayName(category));
          }).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: TaskCategory.all.map((category) {
          return TaskList(
            category: category,
            onTaskUpdated: () => setState(() {}),
          );
        }).toList(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddEditTaskScreen(
                category: TaskCategory.all[_tabController.index],
              ),
            ),
          );
          if (result == true) {
            setState(() {});
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}