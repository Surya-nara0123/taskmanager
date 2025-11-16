# Task Manager App - Complete Project Specification

## Project Overview
Create an Android-specific application for managing tasks and to-dos using Flutter. The app should support four categories of tasks with persistent local storage and smart notifications.

## Core Requirements

### 1. Task Categories
Implement four task categories:
- **Daily Tasks**: One-time tasks to be completed within the same day
- **Weekly Tasks**: Tasks with weekly deadlines (can be extended beyond current week)
- **Monthly Tasks**: Tasks with monthly deadlines (can be extended beyond current month)
- **Standard Tasks**: Recurring daily habits that automatically reset every day at midnight
  - Progress resets to 0% each day
  - Deadline always set to end of day (11:59 PM)
  - Perfect for daily habits like exercise, meditation, reading

### 2. Task Management Features
Users should be able to:
- **Add tasks** with title, description, category, and deadline
- **Edit tasks** including changing deadlines and categories
- **Delete tasks** with confirmation dialog
- **Mark tasks as completed** (automatically at 100% progress)
- **Update completion percentage** (0-100%) using:
  - Slider for precise control
  - Quick buttons (0%, 25%, 50%, 75%, 100%)
- **View tasks** organized by category in tabs

### 3. Deadline Management
Implement category-specific deadline rules:
- **Daily/Standard Tasks**: 
  - Must be within the same day
  - Only time selection (date is always today)
  - Default: End of day (11:59 PM)
- **Weekly Tasks**:
  - Default: End of current week (Sunday 11:59 PM)
  - Can be extended to any future date
  - Date + time selection
- **Monthly Tasks**:
  - Default: End of current month (11:59 PM)
  - Can be extended to any future date
  - Date + time selection

### 4. Data Persistence
Use SQLite database with:
- **Tasks table**: id, title, description, category, completion_percentage, is_completed, created_at, updated_at, deadline
- **Task History table**: id, task_id, date, completion_percentage, is_completed
- Automatic schema migration support
- Foreign key relationships with CASCADE delete

### 5. User Interface

#### Navigation Structure
Three main tabs with bottom navigation:
1. **Overview Tab** (Main screen):
   - Shows ALL tasks sorted by deadline
   - Grouped by timeframes: Overdue, Today, Tomorrow, This Week, Later
   - Color-coded sections with task count badges
   - Toggle to show/hide completed tasks
   - Pull-to-refresh functionality

2. **Categories Tab**:
   - Sub-tabs for: Daily & Standard, Weekly, Monthly
   - Tasks sorted by deadline within each category
   - Floating action button to add new tasks
   - Empty state with helpful messages

3. **History Tab**:
   - Day-wise view of task completion history
   - Shows completion statistics per day
   - Average progress calculation
   - "Today" and "Yesterday" labels
   - Visual indicators for completed vs incomplete tasks

#### Task Display
Each task card should show:
- Title and description
- Category badge (with special purple badge for standard tasks)
- Progress bar with percentage
- Deadline with warning icon if overdue
- Edit and delete options in context menu
- Visual indication of completion status

### 6. Smart Notifications (Local)
Implement local notifications using flutter_local_notifications (version 16.3.3):

#### Notification Schedule
For each task, send notifications at:
- 1 hour before deadline (if deadline > 1 hour away)
- 30 minutes before deadline (if deadline > 30 min away)
- 15 minutes before deadline (if deadline > 15 min away)
- 5 minutes before deadline (if deadline > 5 min away)
- At exact deadline

#### Notification Features
- **Local notifications** (work offline, no server needed)
- Work when app is closed or device is locked
- Survive device reboots (boot receiver)
- Auto-cancel when task is completed
- Auto-update when deadline changes
- Persist across app updates

#### Permission Handling
- Welcome screen on first launch explaining notification benefits
- Request POST_NOTIFICATIONS permission (Android 13+)
- Request SCHEDULE_EXACT_ALARM permission (Android 12+)
- Settings screen to manage permissions later
- Test notification feature to verify functionality

### 7. Standard Task Auto-Reset
Implement automatic daily reset for standard tasks:
- Check on app startup if it's a new day
- Reset all standard tasks to 0% progress
- Set new deadline to today's EOD
- Reschedule notifications for the new day
- Store last reset date in SharedPreferences

### 8. Settings Screen
Provide settings with:
- Notification toggle (enable/disable)
- Exact alarms status indicator
- Pending notifications count and viewer
- Test notification button
- How notifications work explanation
- Link to open system settings if needed

## Technical Specifications

### Dependencies
```yaml
dependencies:
  flutter:
    sdk: flutter
  sqflite: ^2.3.0
  path: ^1.8.3
  intl: ^0.19.0
  flutter_local_notifications: ^16.3.3  # Use this specific version
  timezone: ^0.9.2
  permission_handler: ^11.0.1
  shared_preferences: ^2.2.2
```

### Android Configuration

#### Permissions (AndroidManifest.xml)
```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.USE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.VIBRATE"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
```

#### Notification Receivers
```xml
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        <action android:name="android.intent.action.QUICKBOOT_POWERON" />
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
    </intent-filter>
</receiver>
```

#### Build Configuration (build.gradle.kts)
```kotlin
compileOptions {
    sourceCompatibility = JavaVersion.VERSION_17
    targetCompatibility = JavaVersion.VERSION_17
    isCoreLibraryDesugaringEnabled = true
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```

### Project Structure
```
lib/
├── main.dart                          # App entry point
├── models/
│   ├── task.dart                      # Task model and TaskCategory
│   └── task_history.dart              # TaskHistory model
├── database/
│   └── database_helper.dart           # SQLite operations
├── services/
│   ├── notification_service.dart      # Notification management
│   └── task_reset_service.dart        # Standard task reset logic
├── screens/
│   ├── home_screen.dart               # Bottom navigation
│   ├── overview_screen.dart           # Main overview tab
│   ├── tasks_screen.dart              # Categories tab
│   ├── history_screen.dart            # History tab
│   ├── add_edit_task_screen.dart      # Task form
│   ├── permission_screen.dart         # First-launch permissions
│   └── settings_screen.dart           # Settings and diagnostics
└── widgets/
    ├── task_list.dart                 # Task list by category
    └── task_item.dart                 # Individual task card
```

## Key Implementation Details

### 1. Database Schema
```sql
CREATE TABLE tasks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    description TEXT,
    category TEXT NOT NULL,
    completion_percentage INTEGER DEFAULT 0,
    is_completed INTEGER DEFAULT 0,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    deadline TEXT NOT NULL
);

CREATE TABLE task_history (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    task_id INTEGER NOT NULL,
    date TEXT NOT NULL,
    completion_percentage INTEGER DEFAULT 0,
    is_completed INTEGER DEFAULT 0,
    FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE CASCADE,
    UNIQUE(task_id, date)
);
```

### 2. Notification Service
- Initialize timezone data on app start
- Clear notification cache to prevent corruption
- Use AndroidScheduleMode.exactAllowWhileIdle for precise timing
- Handle permission checks before scheduling
- Graceful error handling (app works without notifications)

### 3. Task Reset Service
- Check last reset date from SharedPreferences
- Compare with current date
- If different, reset all standard tasks:
  - Set completion_percentage to 0
  - Set is_completed to false
  - Update deadline to today's EOD
  - Reschedule notifications
- Update last reset date

### 4. UI/UX Considerations
- Material Design 3
- Color-coded task categories
- Visual feedback for all actions
- Loading states and error messages
- Empty states with helpful guidance
- Pull-to-refresh on all list screens
- Confirmation dialogs for destructive actions

## Error Handling

### Notification Issues
- Wrap all notification operations in try-catch
- Allow app to function without notifications
- Provide clear error messages
- Guide users to settings when needed
- Test notification feature for diagnostics

### Database Issues
- Handle migration errors gracefully
- Provide default values for missing fields
- Log errors for debugging
- Don't crash app on database errors

### Permission Issues
- Check permissions before operations
- Provide fallback behavior
- Guide users to grant permissions
- Show permission status in settings

## Testing Checklist

### Functionality
- [ ] Create tasks in all categories
- [ ] Edit task details and deadlines
- [ ] Delete tasks with confirmation
- [ ] Update task progress
- [ ] Mark tasks as complete
- [ ] View tasks in all tabs
- [ ] Filter completed tasks
- [ ] View task history

### Notifications
- [ ] Test notification appears immediately
- [ ] Create task with 2-min deadline
- [ ] Verify notification fires when app is closed
- [ ] Check notifications after device reboot
- [ ] Verify notifications cancel when task completed
- [ ] Test notification updates when deadline changes

### Standard Tasks
- [ ] Create standard task
- [ ] Complete it
- [ ] Close and reopen app next day
- [ ] Verify task is reset to 0%
- [ ] Verify new deadline is set

### Edge Cases
- [ ] Tasks with past deadlines
- [ ] Tasks with very short deadlines (<5 min)
- [ ] Multiple tasks with same deadline
- [ ] Editing task while notification is pending
- [ ] App behavior without permissions

## Documentation to Include

Create these documentation files:
1. **README.md** - Project overview, features, installation
2. **FEATURES.md** - Detailed feature descriptions
3. **HOW_NOTIFICATIONS_WORK.md** - Technical explanation of local notifications
4. **NOTIFICATION_FAQ.md** - Common questions about notifications
5. **TESTING_NOTIFICATIONS.md** - Step-by-step testing guide
6. **TROUBLESHOOTING.md** - Common issues and solutions

## Important Notes

### Version-Specific Requirements
- Use **flutter_local_notifications 16.3.3** specifically (newer versions have bugs)
- Use **desugar_jdk_libs 2.1.4** or higher
- Minimum Android SDK: 21 (Android 5.0)
- Target Android SDK: Latest stable

### Known Issues to Avoid
- Don't use flutter_local_notifications 17.x or 18.x (serialization bugs)
- Clear notification cache on app initialization
- Don't try to cancel notifications that don't exist
- Handle timezone initialization errors gracefully

### Best Practices
- Use const constructors where possible
- Implement proper error handling everywhere
- Log important operations for debugging
- Provide user feedback for all actions
- Test on real devices, not just emulators
- Test with different Android versions
- Test with battery optimization enabled

## Success Criteria

The app is complete when:
1. ✅ All four task categories work correctly
2. ✅ Tasks can be created, edited, and deleted
3. ✅ Progress tracking works with history
4. ✅ Deadlines are enforced per category rules
5. ✅ Notifications fire at correct times when app is closed
6. ✅ Standard tasks reset automatically each day
7. ✅ Overview shows all tasks sorted by deadline
8. ✅ History tracks daily completion
9. ✅ Settings allow notification management
10. ✅ App works gracefully without permissions
11. ✅ Database persists across app restarts
12. ✅ Notifications survive device reboots

## Additional Features (Optional Enhancements)

Consider adding:
- Task categories customization
- Task priority levels
- Task tags or labels
- Search and filter functionality
- Export/import tasks
- Dark mode support
- Task templates
- Recurring task patterns (beyond standard)
- Task notes or attachments
- Statistics and analytics
- Widgets for home screen
- Backup to cloud storage

---

**Use this specification to recreate the entire Task Manager application with all features, proper error handling, and comprehensive documentation.**
