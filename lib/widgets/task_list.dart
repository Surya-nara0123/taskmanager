import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/task_history.dart';
import '../database/database_helper.dart';
import '../services/notification_service.dart';
import '../screens/add_edit_task_screen.dart';
import 'task_item.dart';

class TaskList extends StatefulWidget {
  final String category;
  final VoidCallback onTaskUpdated;

  const TaskList({
    super.key,
    required this.category,
    required this.onTaskUpdated,
  });

  @override
  State<TaskList> createState() => _TaskListState();
}

class _TaskListState extends State<TaskList> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final NotificationService _notificationService = NotificationService();
  List<Task> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    try {
      final tasks = await _databaseHelper.getTasksByCategory(widget.category);
      setState(() {
        _tasks = tasks;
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

  Future<void> _updateTaskProgress(Task task, int percentage) async {
    try {
      final updatedTask = task.copyWith(
        completionPercentage: percentage,
        isCompleted: percentage >= 100,
        updatedAt: DateTime.now(),
      );
      
      await _databaseHelper.updateTask(updatedTask);
      
      // Record in history
      final today = DateTime.now();
      final history = TaskHistory(
        taskId: task.id!,
        date: today,
        completionPercentage: percentage,
        isCompleted: percentage >= 100,
      );
      await _databaseHelper.insertOrUpdateTaskHistory(history);
      
      // Update notifications
      try {
        if (percentage >= 100) {
          await _notificationService.cancelTaskNotifications(task.id!);
        } else {
          await _notificationService.scheduleTaskNotifications(updatedTask);
        }
      } catch (e) {
        print('Failed to update notifications: $e');
        // Don't show error to user for notification issues during progress update
      }
      
      _loadTasks();
      widget.onTaskUpdated();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating task: $e')),
        );
      }
    }
  }

  Future<void> _deleteTask(Task task) async {
    try {
      // Try to cancel notifications, but don't fail if it errors
      try {
        await _notificationService.cancelTaskNotifications(task.id!);
      } catch (e) {
        print('Failed to cancel notifications: $e');
      }
      
      await _databaseHelper.deleteTask(task.id!);
      _loadTasks();
      widget.onTaskUpdated();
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.task_alt,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No ${TaskCategory.getDisplayName(widget.category).toLowerCase()} tasks yet',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to add your first task',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadTasks,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _tasks.length,
        itemBuilder: (context, index) {
          final task = _tasks[index];
          return TaskItem(
            task: task,
            onProgressChanged: (percentage) => _updateTaskProgress(task, percentage),
            onEdit: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddEditTaskScreen(
                    task: task,
                    category: widget.category,
                  ),
                ),
              );
              if (result == true) {
                _loadTasks();
                widget.onTaskUpdated();
              }
            },
            onDelete: () => _deleteTask(task),
          );
        },
      ),
    );
  }
}