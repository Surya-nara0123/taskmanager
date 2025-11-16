import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../database/database_helper.dart';
import '../services/notification_service.dart';

class AddEditTaskScreen extends StatefulWidget {
  final Task? task;
  final String category;

  const AddEditTaskScreen({
    super.key,
    this.task,
    required this.category,
  });

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final NotificationService _notificationService = NotificationService();
  
  String _selectedCategory = '';
  int _completionPercentage = 0;
  bool _isLoading = false;
  DateTime? _deadline;
  bool _isStandardTask = false;
  Set<int> _selectedReminders = {60, 30, 15, 5}; // Default reminders

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.category;
    
    if (widget.task != null) {
      _titleController.text = widget.task!.title;
      _descriptionController.text = widget.task!.description ?? '';
      _selectedCategory = widget.task!.category;
      _completionPercentage = widget.task!.completionPercentage;
      _deadline = widget.task!.deadline;
      _isStandardTask = widget.task!.category == TaskCategory.standard;
      _selectedReminders = widget.task!.reminderMinutes.toSet();
    } else {
      _deadline = TaskCategory.getDefaultDeadline(_selectedCategory);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    if (_deadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a deadline')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final now = DateTime.now();
      final actualCategory = _isStandardTask ? TaskCategory.standard : _selectedCategory;
      
      final task = Task(
        id: widget.task?.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty 
            ? null 
            : _descriptionController.text.trim(),
        category: actualCategory,
        completionPercentage: _completionPercentage,
        isCompleted: _completionPercentage >= 100,
        createdAt: widget.task?.createdAt ?? now,
        updatedAt: now,
        deadline: _deadline!,
        reminderMinutes: _selectedReminders.toList()..sort((a, b) => b.compareTo(a)),
      );

      int taskId;
      if (widget.task == null) {
        taskId = await _databaseHelper.insertTask(task);
      } else {
        await _databaseHelper.updateTask(task);
        taskId = task.id!;
      }

      // Schedule notifications for the task
      try {
        final savedTask = task.copyWith(id: taskId);
        print('\n========================================');
        print('ATTEMPTING TO SCHEDULE NOTIFICATIONS');
        print('Task: ${savedTask.title}');
        print('Task ID: ${savedTask.id}');
        print('Deadline: ${savedTask.deadline}');
        print('========================================\n');
        
        await _notificationService.scheduleTaskNotifications(savedTask);
        
        print('\n========================================');
        print('NOTIFICATION SCHEDULING COMPLETED');
        print('========================================\n');
      } catch (e, stackTrace) {
        // Log error but don't prevent task from being saved
        print('Failed to schedule notifications: $e');
        print('Stack trace: $stackTrace');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Task saved, but notifications failed: ${e.toString()}'),
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: 'Settings',
                onPressed: () {
                  // Could navigate to settings here
                },
              ),
            ),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving task: $e')),
        );
      }
    }
  }

  Future<void> _selectDeadline() async {
    final now = DateTime.now();
    final minDate = TaskCategory.getMinDeadline(_selectedCategory) ?? now;
    final maxDate = TaskCategory.getMaxDeadline(_selectedCategory);

    if (_selectedCategory == TaskCategory.daily || _isStandardTask) {
      // For daily/standard tasks, only allow time selection within today
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_deadline ?? now),
      );

      if (pickedTime != null) {
        setState(() {
          _deadline = DateTime(
            now.year,
            now.month,
            now.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    } else {
      // For weekly/monthly tasks, allow date and time selection
      final DateTime? pickedDate = await showDatePicker(
        context: context,
        initialDate: _deadline ?? now,
        firstDate: minDate,
        lastDate: maxDate ?? now.add(const Duration(days: 365)),
      );

      if (pickedDate != null) {
        if (!mounted) return;
        
        final TimeOfDay? pickedTime = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(_deadline ?? now),
        );

        if (pickedTime != null) {
          setState(() {
            _deadline = DateTime(
              pickedDate.year,
              pickedDate.month,
              pickedDate.day,
              pickedTime.hour,
              pickedTime.minute,
            );
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.task != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Task' : 'Add Task'),
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _saveTask,
              child: Text(
                isEditing ? 'Update' : 'Save',
                style: const TextStyle(fontSize: 16),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a task title';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (Optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: TaskCategory.all.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(TaskCategory.getDisplayName(category)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value!;
                  _isStandardTask = false;
                  _deadline = TaskCategory.getDefaultDeadline(_selectedCategory);
                });
              },
            ),
            const SizedBox(height: 16),
            if (_selectedCategory == TaskCategory.daily)
              SwitchListTile(
                title: const Text('Standard Task (Daily Habit)'),
                subtitle: const Text('Repeats every day with EOD deadline'),
                value: _isStandardTask,
                onChanged: (value) {
                  setState(() {
                    _isStandardTask = value;
                    if (value) {
                      _deadline = TaskCategory.getDefaultDeadline(TaskCategory.standard);
                    } else {
                      _deadline = TaskCategory.getDefaultDeadline(TaskCategory.daily);
                    }
                  });
                },
              ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Deadline'),
                subtitle: Text(
                  _deadline != null
                      ? '${DateFormat('MMM dd, yyyy').format(_deadline!)} at ${DateFormat('hh:mm a').format(_deadline!)}'
                      : 'Not set',
                ),
                trailing: const Icon(Icons.edit),
                onTap: _selectDeadline,
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.notifications_active, color: Theme.of(context).primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'Reminder Times',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Select when to receive notifications before the deadline',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ReminderOption.options.map((option) {
                        final isSelected = _selectedReminders.contains(option.minutes);
                        return FilterChip(
                          selected: isSelected,
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                option.icon,
                                size: 16,
                                color: isSelected ? Colors.white : Colors.grey[700],
                              ),
                              const SizedBox(width: 4),
                              Text(option.label),
                            ],
                          ),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedReminders.add(option.minutes);
                              } else {
                                _selectedReminders.remove(option.minutes);
                              }
                            });
                          },
                          selectedColor: Theme.of(context).primaryColor,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey[700],
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        );
                      }).toList(),
                    ),
                    if (_selectedReminders.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '⚠️ No reminders selected - you won\'t receive notifications',
                          style: TextStyle(
                            color: Colors.orange[700],
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Completion Progress',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '$_completionPercentage%',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Slider(
                      value: _completionPercentage.toDouble(),
                      min: 0,
                      max: 100,
                      divisions: 20,
                      label: '$_completionPercentage%',
                      onChanged: (value) {
                        setState(() {
                          _completionPercentage = value.round();
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _completionPercentage = 0;
                            });
                          },
                          child: const Text('0%'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _completionPercentage = 25;
                            });
                          },
                          child: const Text('25%'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _completionPercentage = 50;
                            });
                          },
                          child: const Text('50%'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _completionPercentage = 75;
                            });
                          },
                          child: const Text('75%'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _completionPercentage = 100;
                            });
                          },
                          child: const Text('100%'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_isStandardTask)
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue[700]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Standard tasks are daily habits with an end-of-day deadline that repeat every day.',
                          style: TextStyle(color: Colors.blue[700]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (_selectedCategory == TaskCategory.daily && !_isStandardTask)
              Card(
                color: Colors.orange[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.orange[700]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Daily tasks must be completed within today.',
                          style: TextStyle(color: Colors.orange[700]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}