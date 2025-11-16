import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final NotificationService _notificationService = NotificationService();
  bool _notificationsEnabled = false;
  bool _isLoading = true;
  bool _exactAlarmsEnabled = false;
  int _pendingNotificationCount = 0;

  @override
  void initState() {
    super.initState();
    _checkPermissionStatus();
  }

  Future<void> _checkPermissionStatus() async {
    setState(() => _isLoading = true);
    final hasPermission = await _notificationService.checkPermissions();
    final canScheduleExact = await _notificationService.canScheduleExactAlarms();
    final pending = await _notificationService.getPendingNotifications();
    
    setState(() {
      _notificationsEnabled = hasPermission;
      _exactAlarmsEnabled = canScheduleExact;
      _pendingNotificationCount = pending.length;
      _isLoading = false;
    });
    
    print('Notification status:');
    print('- Notifications enabled: $_notificationsEnabled');
    print('- Exact alarms enabled: $_exactAlarmsEnabled');
    print('- Pending notifications: $_pendingNotificationCount');
    print('Pending notification details:');
    for (var n in pending) {
      print('  ID: ${n['id']}, Title: ${n['title']}');
    }
  }

  Future<void> _toggleNotifications(bool value) async {
    if (value) {
      // Request permissions
      final granted = await _notificationService.requestPermissions();
      if (granted) {
        setState(() => _notificationsEnabled = true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Notifications enabled! You\'ll receive task reminders.'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // Show dialog to open settings
        if (mounted) {
          _showOpenSettingsDialog();
        }
      }
    } else {
      // Explain that they need to disable in system settings
      _showDisableInSettingsDialog();
    }
  }

  void _showOpenSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Required'),
        content: const Text(
          'To enable notifications, please grant permission in your device settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await openAppSettings();
              // Recheck after returning from settings
              await Future.delayed(const Duration(seconds: 1));
              _checkPermissionStatus();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _showDisableInSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disable Notifications'),
        content: const Text(
          'To disable notifications, please go to your device settings:\n\n'
          'Settings > Apps > Task Manager > Notifications',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Notifications',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Task Reminders'),
                  subtitle: Text(
                    _notificationsEnabled
                        ? 'You\'ll receive notifications before task deadlines'
                        : 'Enable to get reminders for your tasks',
                  ),
                  value: _notificationsEnabled,
                  onChanged: _toggleNotifications,
                  secondary: Icon(
                    _notificationsEnabled
                        ? Icons.notifications_active
                        : Icons.notifications_off,
                    color: _notificationsEnabled ? Colors.blue : Colors.grey,
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: Icon(
                    _exactAlarmsEnabled ? Icons.alarm_on : Icons.alarm_off,
                    color: _exactAlarmsEnabled ? Colors.green : Colors.orange,
                  ),
                  title: const Text('Exact Alarms'),
                  subtitle: Text(
                    _exactAlarmsEnabled
                        ? 'Enabled - Notifications will fire at exact times'
                        : 'Disabled - Tap to enable for precise timing',
                  ),
                  trailing: _exactAlarmsEnabled ? const Icon(Icons.check_circle, color: Colors.green) : const Icon(Icons.warning, color: Colors.orange),
                  onTap: !_exactAlarmsEnabled ? () async {
                    await Permission.scheduleExactAlarm.request();
                    _checkPermissionStatus();
                  } : null,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.pending_actions),
                  title: const Text('Pending Notifications'),
                  subtitle: Text('$_pendingNotificationCount scheduled notifications'),
                  trailing: TextButton(
                    onPressed: () async {
                      final pending = await _notificationService.getPendingNotifications();
                      if (!mounted) return;
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Pending Notifications'),
                          content: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: pending.isEmpty
                                  ? [const Text('No pending notifications')]
                                  : pending.map((n) => Padding(
                                        padding: const EdgeInsets.only(bottom: 8),
                                        child: Text('ID: ${n['id']}\n${n['title']}\n${n['body']}'),
                                      )).toList(),
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text('View'),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Notification Schedule'),
                  subtitle: const Text(
                    'Reminders at: 1 hour, 30 min, 15 min, 5 min before deadline',
                  ),
                ),
                const Divider(),
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'About',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                ),
                const ListTile(
                  leading: Icon(Icons.info),
                  title: Text('Version'),
                  subtitle: Text('1.0.0'),
                ),
                ListTile(
                  leading: const Icon(Icons.description),
                  title: const Text('How Notifications Work'),
                  subtitle: const Text('Learn about task reminders'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showNotificationInfoDialog(),
                ),
                ListTile(
                  leading: const Icon(Icons.notifications_active),
                  title: const Text('Test Notification'),
                  subtitle: const Text('Send a test notification now'),
                  trailing: const Icon(Icons.send),
                  onTap: () => _sendTestNotification(),
                ),
              ],
            ),
    );
  }

  Future<void> _sendTestNotification() async {
    try {
      await _notificationService.showImmediateNotification(
        title: 'Test Notification',
        body: 'If you see this, notifications are working! 🎉',
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Test notification sent! Check your notification panel.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send notification: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showNotificationInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('How Notifications Work'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Task Manager sends you timely reminders to help you stay on track:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text('📢 Notification Schedule:'),
              SizedBox(height: 8),
              Text('• 1 hour before deadline'),
              Text('• 30 minutes before deadline'),
              Text('• 15 minutes before deadline'),
              Text('• 5 minutes before deadline'),
              Text('• At the exact deadline'),
              SizedBox(height: 16),
              Text('✨ Smart Features:'),
              SizedBox(height: 8),
              Text('• Notifications auto-cancel when you complete a task'),
              Text('• Updates automatically when you change deadlines'),
              Text('• No notifications for overdue tasks'),
              Text('• Persists across device restarts'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}
