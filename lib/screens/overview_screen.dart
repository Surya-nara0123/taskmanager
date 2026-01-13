import 'package:flutter/material.dart';
import '../models/task.dart';
import '../database/database_helper.dart';
import '../widgets/task_item.dart';
import 'add_edit_task_screen.dart';
import 'settings_screen.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key});

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  List<Task> _allTasks = [];
  bool _isLoading = true;
  bool _showCompletedTasks = false;

  @override
  void initState() {
    super.initState();
    _loadAllTasks();
  }

  Future<void> _loadAllTasks() async {
    setState(() => _isLoading = true);
    try {
      final tasks = await _databaseHelper.getAllTasks();
      setState(() {
        _allTasks = tasks;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading tasks: $e')),
        );
      }
    }
  }

  List<Task> get _filteredTasks {
    final tasks = _showCompletedTasks
        ? _allTasks
        : _allTasks.where((task) => !task.isCompleted).toList();
    
    // Sort by deadline (earliest first)
    tasks.sort((a, b) => a.deadline.compareTo(b.deadline));
    return tasks;
  }

  Map<String, List<Task>> _groupTasksByTimeframe() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final nextWeek = today.add(const Duration(days: 7));

    final grouped = <String, List<Task>>{
      'Overdue': [],
      'Today': [],
      'Tomorrow': [],
      'This Week': [],
      'Later': [],
    };

    for (final task in _filteredTasks) {
      final taskDate = DateTime(
        task.deadline.year,
        task.deadline.month,
        task.deadline.day,
      );

      if (task.isOverdue) {
        grouped['Overdue']!.add(task);
      } else if (taskDate.isAtSameMomentAs(today)) {
        grouped['Today']!.add(task);
      } else if (taskDate.isAtSameMomentAs(tomorrow)) {
        grouped['Tomorrow']!.add(task);
      } else if (taskDate.isBefore(nextWeek)) {
        grouped['This Week']!.add(task);
      } else {
        grouped['Later']!.add(task);
      }
    }

    // Remove empty groups
    grouped.removeWhere((key, value) => value.isEmpty);
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Tasks'),
        actions: [
          // IconButton(
          //   icon: Icon(_showCompletedTasks ? Icons.check_box : Icons.check_box_outline_blank),
          //   onPressed: () {
          //     setState(() {
          //       _showCompletedTasks = !_showCompletedTasks;
          //     });
          //   },
          //   tooltip: _showCompletedTasks ? 'Hide Completed' : 'Show Completed',
          // ),
          IconButton(
            onPressed: _loadAllTasks,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filteredTasks.isEmpty
              ? _buildEmptyState()
              : _buildTasksList(),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditTaskScreen(
                category: TaskCategory.daily,
              ),
            ),
          );
          if (result == true) {
            _loadAllTasks();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _showCompletedTasks ? Icons.task_alt : Icons.inbox,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            _showCompletedTasks ? 'No tasks yet' : 'No pending tasks',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            _showCompletedTasks
                ? 'Create your first task to get started'
                : 'All tasks are completed!',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildTasksList() {
    final groupedTasks = _groupTasksByTimeframe();

    return RefreshIndicator(
      onRefresh: _loadAllTasks,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: groupedTasks.length,
        itemBuilder: (context, index) {
          final timeframe = groupedTasks.keys.elementAt(index);
          final tasks = groupedTasks[timeframe]!;

          return _buildTimeframeSection(timeframe, tasks);
        },
      ),
    );
  }

  Widget _buildTimeframeSection(String timeframe, List<Task> tasks) {
    Color headerColor = Colors.blue;
    IconData headerIcon = Icons.schedule;

    switch (timeframe) {
      case 'Overdue':
        headerColor = Colors.red;
        headerIcon = Icons.warning;
        break;
      case 'Today':
        headerColor = Colors.orange;
        headerIcon = Icons.today;
        break;
      case 'Tomorrow':
        headerColor = Colors.green;
        headerIcon = Icons.event;
        break;
      case 'This Week':
        headerColor = Colors.blue;
        headerIcon = Icons.date_range;
        break;
      case 'Later':
        headerColor = Colors.grey;
        headerIcon = Icons.calendar_month;
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12, top: 8),
          child: Row(
            children: [
              Icon(headerIcon, color: headerColor, size: 20),
              const SizedBox(width: 8),
              Text(
                timeframe,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: headerColor,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: headerColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${tasks.length}',
                  style: TextStyle(
                    color: headerColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        ...tasks.map((task) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TaskItem(
                task: task,
                onProgressChanged: (percentage) => _updateTaskProgress(task, percentage),
                onEdit: () => _editTask(task),
                onDelete: () => _deleteTask(task),
              ),
            )),
        const SizedBox(height: 16),
      ],
    );
  }

  Future<void> _updateTaskProgress(Task task, int percentage) async {
    try {
      final updatedTask = task.copyWith(
        completionPercentage: percentage,
        isCompleted: percentage >= 100,
        updatedAt: DateTime.now(),
      );

      await _databaseHelper.updateTask(updatedTask);
      _loadAllTasks();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating task: $e')),
        );
      }
    }
  }

  Future<void> _editTask(Task task) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditTaskScreen(
          task: task,
          category: task.category,
        ),
      ),
    );
    if (result == true) {
      _loadAllTasks();
    }
  }

  Future<void> _deleteTask(Task task) async {
    try {
      await _databaseHelper.deleteTask(task.id!);
      _loadAllTasks();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task deleted successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting task: $e')),
        );
      }
    }
  }
}
