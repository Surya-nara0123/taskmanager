import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../models/task.dart';
import 'notification_service.dart';

class TaskResetService {
  static final TaskResetService _instance = TaskResetService._internal();
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final NotificationService _notificationService = NotificationService();

  TaskResetService._internal();

  factory TaskResetService() => _instance;

  Future<void> checkAndResetStandardTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastResetDate = prefs.getString('last_standard_task_reset');
      final today = _getTodayDateString();

      print('Checking standard task reset...');
      print('Last reset: $lastResetDate');
      print('Today: $today');

      // If we haven't reset today, reset all standard tasks
      if (lastResetDate != today) {
        print('Resetting standard tasks for new day...');
        await _resetStandardTasks();
        await prefs.setString('last_standard_task_reset', today);
        print('Standard tasks reset complete');
      } else {
        print('Standard tasks already reset today');
      }
    } catch (e) {
      print('Error checking/resetting standard tasks: $e');
    }
  }

  Future<void> _resetStandardTasks() async {
    try {
      // Get all standard tasks
      final standardTasks = await _databaseHelper.getTasksByCategory(TaskCategory.standard);
      
      print('Found ${standardTasks.length} standard tasks to reset');

      for (final task in standardTasks) {
        // Reset progress to 0 and set new deadline for today EOD
        final now = DateTime.now();
        final newDeadline = DateTime(now.year, now.month, now.day, 23, 59, 59);
        
        final resetTask = task.copyWith(
          completionPercentage: 0,
          isCompleted: false,
          updatedAt: now,
          deadline: newDeadline,
        );

        await _databaseHelper.updateTask(resetTask);
        
        // Reschedule notifications for the new day
        await _notificationService.scheduleTaskNotifications(resetTask);
        
        print('Reset task: ${task.title}');
      }
    } catch (e) {
      print('Error resetting standard tasks: $e');
    }
  }

  String _getTodayDateString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
