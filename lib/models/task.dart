import 'package:flutter/material.dart';

class Task {
  final int? id;
  final String title;
  final String? description;
  final String category;
  final int completionPercentage;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime deadline;
  final List<int> reminderMinutes; // Minutes before deadline to send reminders

  Task({
    this.id,
    required this.title,
    this.description,
    required this.category,
    this.completionPercentage = 0,
    this.isCompleted = false,
    required this.createdAt,
    required this.updatedAt,
    required this.deadline,
    this.reminderMinutes = const [60, 30, 15, 5], // Default: 1hr, 30min, 15min, 5min
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'completion_percentage': completionPercentage,
      'is_completed': isCompleted ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'deadline': deadline.toIso8601String(),
      'reminder_minutes': reminderMinutes.join(','), // Store as comma-separated string
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    List<int> reminders = [60, 30, 15, 5]; // Default
    if (map['reminder_minutes'] != null && map['reminder_minutes'].toString().isNotEmpty) {
      try {
        reminders = map['reminder_minutes']
            .toString()
            .split(',')
            .map((s) => int.parse(s.trim()))
            .toList();
      } catch (e) {
        print('Error parsing reminder_minutes: $e');
      }
    }

    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      category: map['category'],
      completionPercentage: map['completion_percentage'] ?? 0,
      isCompleted: map['is_completed'] == 1,
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
      deadline: DateTime.parse(map['deadline']),
      reminderMinutes: reminders,
    );
  }

  Task copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    int? completionPercentage,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deadline,
    List<int>? reminderMinutes,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      completionPercentage: completionPercentage ?? this.completionPercentage,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deadline: deadline ?? this.deadline,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    );
  }

  bool get isOverdue {
    return !isCompleted && DateTime.now().isAfter(deadline);
  }
}

// Predefined reminder options
class ReminderOption {
  final int minutes;
  final String label;
  final IconData icon;

  const ReminderOption({
    required this.minutes,
    required this.label,
    required this.icon,
  });

  static const List<ReminderOption> options = [
    ReminderOption(minutes: 5, label: '5 min', icon: Icons.timer),
    ReminderOption(minutes: 10, label: '10 min', icon: Icons.timer_10),
    ReminderOption(minutes: 15, label: '15 min', icon: Icons.timer_3),
    ReminderOption(minutes: 30, label: '30 min', icon: Icons.timer_outlined),
    ReminderOption(minutes: 60, label: '1 hour', icon: Icons.access_time),
    ReminderOption(minutes: 120, label: '2 hours', icon: Icons.schedule),
    ReminderOption(minutes: 1440, label: '1 day', icon: Icons.calendar_today),
  ];
}

class TaskCategory {
  static const String daily = 'daily';
  static const String weekly = 'weekly';
  static const String monthly = 'monthly';
  static const String standard = 'standard';

  static const List<String> all = [daily, weekly, monthly];
  
  static String getDisplayName(String category) {
    switch (category) {
      case daily:
        return 'Daily & Standard';
      case weekly:
        return 'Weekly';
      case monthly:
        return 'Monthly';
      case standard:
        return 'Standard';
      default:
        return category;
    }
  }

  static DateTime getDefaultDeadline(String category, {DateTime? baseDate}) {
    final now = baseDate ?? DateTime.now();
    
    switch (category) {
      case daily:
      case standard:
        // End of day (23:59:59)
        return DateTime(now.year, now.month, now.day, 23, 59, 59);
      
      case weekly:
        // End of current week (Sunday 23:59:59)
        final daysUntilSunday = 7 - now.weekday;
        final endOfWeek = now.add(Duration(days: daysUntilSunday));
        return DateTime(endOfWeek.year, endOfWeek.month, endOfWeek.day, 23, 59, 59);
      
      case monthly:
        // End of current month (23:59:59)
        final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);
        return DateTime(lastDayOfMonth.year, lastDayOfMonth.month, lastDayOfMonth.day, 23, 59, 59);
      
      default:
        return DateTime(now.year, now.month, now.day, 23, 59, 59);
    }
  }

  static DateTime? getMinDeadline(String category, {DateTime? baseDate}) {
    final now = baseDate ?? DateTime.now();
    
    switch (category) {
      case daily:
      case standard:
        // Can't be earlier than now, must be within today
        return now;
      
      case weekly:
      case monthly:
        // Can be any time from now onwards
        return now;
      
      default:
        return now;
    }
  }

  static DateTime? getMaxDeadline(String category, {DateTime? baseDate}) {
    final now = baseDate ?? DateTime.now();
    
    switch (category) {
      case daily:
      case standard:
        // Must be within today
        return DateTime(now.year, now.month, now.day, 23, 59, 59);
      
      case weekly:
        // Can extend beyond current week if needed
        return null;
      
      case monthly:
        // Can extend beyond current month if needed
        return null;
      
      default:
        return null;
    }
  }
}