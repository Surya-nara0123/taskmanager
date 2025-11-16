import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';
import 'screens/permission_screen.dart';
import 'services/notification_service.dart';
import 'services/task_reset_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notification service (don't block app if it fails)
  try {
    await NotificationService().initialize();
  } catch (e) {
    print('Failed to initialize notifications: $e');
    // Continue anyway - app will work without notifications
  }

  // Check and reset standard tasks if it's a new day
  try {
    await TaskResetService().checkAndResetStandardTasks();
  } catch (e) {
    print('Failed to reset standard tasks: $e');
  }

  runApp(const TaskManagerApp());
}

class TaskManagerApp extends StatelessWidget {
  const TaskManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Manager',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkPermissionsAndNavigate();
  }

  Future<void> _checkPermissionsAndNavigate() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenPermissionScreen = prefs.getBool('has_seen_permission_screen') ?? false;

    // Check if user has already seen the permission screen
    if (hasSeenPermissionScreen) {
      // Go directly to home
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } else {
      // Show permission screen
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const PermissionRequestScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class PermissionRequestScreen extends StatefulWidget {
  const PermissionRequestScreen({super.key});

  @override
  State<PermissionRequestScreen> createState() => _PermissionRequestScreenState();
}

class _PermissionRequestScreenState extends State<PermissionRequestScreen> {
  @override
  void initState() {
    super.initState();
    _markPermissionScreenSeen();
  }

  Future<void> _markPermissionScreenSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_permission_screen', true);
  }

  @override
  Widget build(BuildContext context) {
    return const PermissionScreen();
  }
}
