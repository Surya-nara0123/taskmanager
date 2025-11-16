import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _permissionGranted = false;

  NotificationService._internal();

  factory NotificationService() => _instance;

  Future<bool> requestPermissions() async {
    try {
      print('Requesting notification permissions...');
      
      // Request notification permission (Android 13+)
      final notificationStatus = await Permission.notification.request();
      print('Notification permission status: $notificationStatus');
      
      // Check and request exact alarm permission (Android 12+)
      try {
        final alarmStatus = await Permission.scheduleExactAlarm.status;
        print('Exact alarm permission status: $alarmStatus');
        
        if (!alarmStatus.isGranted) {
          print('Exact alarm not granted, requesting...');
          // On Android 12+, this opens settings where user must manually enable
          final result = await Permission.scheduleExactAlarm.request();
          print('Exact alarm request result: $result');
        }
      } catch (e) {
        print('Error with exact alarm permission (may not be needed on this Android version): $e');
      }

      _permissionGranted = notificationStatus.isGranted;
      print('Permissions granted: $_permissionGranted');
      return _permissionGranted;
    } catch (e) {
      print('Error requesting permissions: $e');
      return false;
    }
  }

  Future<bool> checkPermissions() async {
    final notificationStatus = await Permission.notification.status;
    _permissionGranted = notificationStatus.isGranted;
    return _permissionGranted;
  }

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      print('Initializing timezone data...');
      tz.initializeTimeZones();
      
      // Set local timezone with fallback
      try {
        tz.setLocalLocation(tz.getLocation('America/New_York'));
      } catch (e) {
        print('Failed to set timezone, using UTC: $e');
        tz.setLocalLocation(tz.UTC);
      }

      print('Initializing notification plugin...');
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);

      final initialized = await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (details) {
          print('Notification tapped: ${details.payload}');
        },
      );

      print('Notification plugin initialized: $initialized');
      _initialized = true;
      
      // Clear corrupted notification cache from SharedPreferences
      try {
        print('Clearing notification cache from SharedPreferences...');
        final prefs = await SharedPreferences.getInstance();
        
        // The plugin stores scheduled notifications with these keys
        final keys = prefs.getKeys().where((key) => 
          key.startsWith('scheduled_notification') || 
          key.startsWith('notification_')
        ).toList();
        
        print('Found ${keys.length} notification cache entries to clear');
        for (final key in keys) {
          await prefs.remove(key);
        }
        
        print('Notification cache cleared from SharedPreferences');
      } catch (e) {
        print('Error clearing SharedPreferences cache: $e');
      }
      
      // Clear any scheduled notifications
      try {
        print('Clearing all scheduled notifications...');
        await _notifications.cancelAll();
        print('All notifications cleared successfully');
      } catch (e) {
        print('Error clearing notifications: $e');
      }
      
      // Check if permissions are already granted
      await checkPermissions();
      print('Notification service initialization complete');
    } catch (e) {
      print('Error initializing notification service: $e');
      // Don't rethrow - allow app to continue without notifications
      _initialized = false;
    }
  }

  Future<void> scheduleTaskNotifications(Task task) async {
    try {
      print('\n=== Scheduling notifications for task: ${task.title} ===');
      
      if (!_initialized) {
        print('Initializing notification service...');
        await initialize();
      }

      // Check permissions before scheduling
      if (!_permissionGranted) {
        print('Checking permissions...');
        final granted = await checkPermissions();
        if (!granted) {
          print('Permissions not granted, skipping notification scheduling');
          return;
        }
      }

      // Cancel existing notifications for this task
      await cancelTaskNotifications(task.id!);

      if (task.isCompleted) {
        print('Task is completed, no notifications needed');
        return;
      }

      final now = DateTime.now();
      final deadline = task.deadline;
      print('Current time: $now');
      print('Task deadline: $deadline');

      // Don't schedule if deadline has passed
      if (deadline.isBefore(now)) {
        print('Deadline is in the past, skipping notifications');
        return;
      }

      final timeUntilDeadline = deadline.difference(now);
      print('Time until deadline: ${timeUntilDeadline.inMinutes} minutes');
      print('Reminder times: ${task.reminderMinutes}');

      // Schedule notifications based on user's selected reminder times
      final notificationTimes = <Duration, String>{};

      for (final minutes in task.reminderMinutes) {
        if (timeUntilDeadline.inMinutes > minutes) {
          final duration = Duration(minutes: minutes);
          String label;
          if (minutes >= 1440) {
            label = '${minutes ~/ 1440} day${minutes ~/ 1440 > 1 ? 's' : ''}';
          } else if (minutes >= 60) {
            label = '${minutes ~/ 60} hour${minutes ~/ 60 > 1 ? 's' : ''}';
          } else {
            label = '$minutes minute${minutes > 1 ? 's' : ''}';
          }
          notificationTimes[duration] = label;
        }
      }

      print('Will schedule ${notificationTimes.length + 1} notifications');

      int notificationId = task.id! * 10; // Base ID for this task

      for (final entry in notificationTimes.entries) {
        final scheduledTime = deadline.subtract(entry.key);
        
        if (scheduledTime.isAfter(now)) {
          try {
            await _scheduleNotification(
              id: notificationId++,
              title: 'Task Reminder',
              body: '${task.title} is due in ${entry.value}',
              scheduledTime: scheduledTime,
              isDeadline: false,
            );
          } catch (e) {
            print('Error scheduling notification for ${task.title}: $e');
          }
        }
      }

      // At deadline - use different sound
      if (deadline.isAfter(now)) {
        try {
          await _scheduleNotification(
            id: notificationId++,
            title: '⏰ Task Deadline!',
            body: '${task.title} is due now!',
            scheduledTime: deadline,
            isDeadline: true,
          );
        } catch (e) {
          print('Error scheduling deadline notification for ${task.title}: $e');
        }
      }
      
      print('=== Finished scheduling notifications ===\n');
    } catch (e) {
      print('Error in scheduleTaskNotifications: $e');
      // Don't rethrow - allow task to be saved even if notifications fail
    }
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    required bool isDeadline,
  }) async {
    try {
      final now = DateTime.now();
      print('Scheduling ${isDeadline ? "DEADLINE" : "reminder"} notification $id for $scheduledTime (current time: $now)');
      
      if (scheduledTime.isBefore(now)) {
        print('Skipping notification $id - scheduled time is in the past');
        return;
      }

      // Convert to TZ DateTime safely
      tz.TZDateTime tzScheduledTime;
      try {
        tzScheduledTime = tz.TZDateTime.from(scheduledTime, tz.local);
      } catch (e) {
        print('Error converting to TZ time, using UTC: $e');
        tzScheduledTime = tz.TZDateTime.from(scheduledTime, tz.UTC);
      }
      
      print('TZ scheduled time: $tzScheduledTime');

      // Use different channels for reminders vs deadlines
      final AndroidNotificationDetails androidDetails;
      
      if (isDeadline) {
        // Deadline notification - more urgent
        androidDetails = AndroidNotificationDetails(
          'task_deadlines',
          'Task Deadlines',
          channelDescription: 'Urgent notifications when tasks are due',
          importance: Importance.max,
          priority: Priority.max,
          playSound: true,
          enableVibration: true,
          showWhen: true,
          sound: const RawResourceAndroidNotificationSound('deadline_sound'),
          vibrationPattern: Int64List.fromList([0, 500, 200, 500, 200, 500]), // Triple vibration
          enableLights: true,
          ledColor: const Color(0xFFFF0000), // Red LED
          ledOnMs: 1000,
          ledOffMs: 500,
        );
      } else {
        // Regular reminder notification
        androidDetails = AndroidNotificationDetails(
          'task_reminders',
          'Task Reminders',
          channelDescription: 'Notifications for upcoming task deadlines',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          showWhen: true,
          vibrationPattern: Int64List.fromList([0, 250, 250, 250]), // Single vibration
        );
      }

      final notificationDetails = NotificationDetails(android: androidDetails);

      await _notifications.zonedSchedule(
        id,
        title,
        body,
        tzScheduledTime,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: 'task_$id',
      );
      
      print('Successfully scheduled ${isDeadline ? "DEADLINE" : "reminder"} notification $id');
    } catch (e) {
      print('Error scheduling notification $id: $e');
      // Don't rethrow - allow app to continue
    }
  }

  Future<void> cancelTaskNotifications(int taskId) async {
    try {
      print('Canceling notifications for task $taskId');
      // Cancel all notifications for this task (up to 10 notifications per task)
      for (int i = 0; i < 10; i++) {
        try {
          await _notifications.cancel(taskId * 10 + i);
        } catch (e) {
          // Ignore individual cancellation errors
          print('Error canceling notification ${taskId * 10 + i}: $e');
        }
      }
      print('Finished canceling notifications for task $taskId');
    } catch (e) {
      print('Error in cancelTaskNotifications: $e');
    }
  }

  Future<void> showImmediateNotification({
    required String title,
    required String body,
  }) async {
    try {
      print('Showing immediate notification: $title');
      
      if (!_initialized) {
        print('Initializing notification service...');
        await initialize();
      }

      // Check permissions before showing
      if (!_permissionGranted) {
        print('Checking permissions...');
        final granted = await checkPermissions();
        if (!granted) {
          print('Permissions not granted');
          return;
        }
      }

      final androidDetails = AndroidNotificationDetails(
        'task_updates',
        'Task Updates',
        channelDescription: 'Immediate notifications for task updates',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        vibrationPattern: Int64List.fromList([0, 250, 250, 250]),
      );

      final notificationDetails = NotificationDetails(android: androidDetails);

      final id = DateTime.now().millisecondsSinceEpoch % 100000;
      await _notifications.show(
        id,
        title,
        body,
        notificationDetails,
      );
      
      print('Immediate notification shown with ID: $id');
    } catch (e) {
      print('Error showing immediate notification: $e');
      rethrow;
    }
  }

  bool get hasPermission => _permissionGranted;

  Future<bool> canScheduleExactAlarms() async {
    try {
      final status = await Permission.scheduleExactAlarm.status;
      return status.isGranted;
    } catch (e) {
      // If permission doesn't exist (older Android), assume we can schedule
      return true;
    }
  }

  Future<List<Map<String, dynamic>>> getPendingNotifications() async {
    try {
      final pending = await _notifications.pendingNotificationRequests();
      return pending.map((n) => {
        'id': n.id,
        'title': n.title,
        'body': n.body,
        'payload': n.payload,
      }).toList();
    } catch (e) {
      print('Error getting pending notifications: $e');
      return [];
    }
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
}
