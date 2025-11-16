# Task Manager

A comprehensive Android task management application built with Flutter that helps users organize and track their daily, weekly, monthly, and standard tasks.

## Features

### Task Categories
- **Daily & Standard Tasks**: Combined tab for daily tasks and recurring daily habits
  - **Daily Tasks**: One-time tasks to be completed within the same day
  - **Standard Tasks**: Recurring daily habits that **automatically reset every day**
    - Progress resets to 0% at midnight
    - Deadline automatically set to end of day (11:59 PM)
    - Perfect for daily habits like exercise, meditation, reading
- **Weekly Tasks**: Tasks with weekly deadlines (can be extended)
- **Monthly Tasks**: Tasks with monthly deadlines (can be extended)

### Core Functionality
- ✅ Add, edit, and delete tasks
- 📊 Update completion percentage for any task (0-100%)
- ✔️ Mark tasks as completed
- 📅 Flexible deadline management with category-specific constraints:
  - Daily/Standard: Must be within the same day (time selection only)
  - Weekly: Can be set to any future date within or beyond the week
  - Monthly: Can be set to any future date within or beyond the month
- ⏰ Overdue task indicators with visual warnings
- 📱 Clean, intuitive Material Design interface
- 💾 Persistent local storage using SQLite with automatic migration

### Overview Dashboard
- 📊 Main screen showing all tasks sorted by deadline
- 🔴 Overdue tasks highlighted with warnings
- 📅 Tasks grouped by timeframes: Overdue, Today, Tomorrow, This Week, Later
- 👁️ Toggle to show/hide completed tasks
- 📈 Task count badges for each timeframe

### Task History
- 📅 Day-wise history view showing all task completions
- 📈 Track completion status and progress over time
- 📊 Daily completion statistics and average progress
- 🔍 Review past performance and consistency

### Smart Notifications (Local - Work Offline!)
- 🔔 **Local notifications** - work even when app is closed
- ⏰ **Customizable reminders** - choose from: 5 min, 10 min, 15 min, 30 min, 1 hour, 2 hours, 1 day
- 🎨 **Visual selection** - toggle chips change color when selected
- 🚨 **Different sounds** - deadline notifications use a distinct urgent sound
- 📳 **Smart vibration** - triple vibration for deadlines, single for reminders
- 💡 **LED alerts** - red LED for deadline notifications (on supported devices)
- 🔕 Auto-cancel notifications when task is completed
- 📱 Survive device reboots and app updates
- 🌐 **No internet required** - all notifications are scheduled locally
- 💤 Work when device is locked or app is completely closed

See [CUSTOM_SOUNDS.md](CUSTOM_SOUNDS.md) for adding custom notification sounds.

## Technical Implementation

### Database Schema
- **Tasks Table**: Stores task information with categories and completion status
- **Task History Table**: Records daily progress for each task
- **SQLite**: Reliable local storage with foreign key relationships

### Architecture
- **Models**: Task and TaskHistory data models
- **Database**: SQLite helper with CRUD operations
- **Screens**: Home, Tasks, History, and Add/Edit screens
- **Widgets**: Reusable task list and task item components

## Getting Started

### Prerequisites
- Flutter SDK (3.10.0 or higher)
- Android Studio or VS Code
- Android device or emulator

### Installation
1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```

### Building for Android
```bash
flutter build apk --release
```

## Usage

### Navigation
The app has three main tabs:
1. **Overview**: See all tasks sorted by deadline across all categories
2. **Categories**: Browse tasks organized by Daily/Standard, Weekly, and Monthly
3. **History**: Review past task completion records

### Adding Tasks
- Use the floating action button (+ icon) to create new tasks
- Choose between Daily, Weekly, or Monthly categories
- Toggle "Standard Task" for recurring daily habits
- Set custom deadlines within category constraints
- Notifications are automatically scheduled

### Managing Deadlines
- **Daily/Standard tasks**: Select time within today (deadline cannot exceed EOD)
- **Weekly/Monthly tasks**: Select both date and time (can be extended beyond current period)
- Edit deadlines anytime by editing the task
- Notifications automatically update when deadline changes

### Managing Progress
- Tap the edit icon on any task to update completion percentage
- Use quick buttons (0%, 25%, 50%, 75%, 100%) or slider for precise control
- Completing a task (100%) automatically cancels its notifications

### Overview Dashboard
- View all tasks grouped by: Overdue, Today, Tomorrow, This Week, Later
- Overdue tasks are highlighted in red with warning icons
- Toggle completed tasks visibility with the checkbox icon
- Pull down to refresh the task list

### Notifications
- **First Launch**: You'll see a permission screen explaining notification benefits
- **Grant Permission**: Tap "Enable Notifications" to allow reminders
- **Skip Option**: You can skip and enable later in Settings
- **Reminder Schedule**: Receive notifications at 1 hour, 30 min, 15 min, and 5 min before deadline
- **Final Alert**: Get notified when the task is due
- **Smart Management**: Notifications auto-cancel when tasks are completed
- **Settings Access**: Manage notification permissions anytime via the settings icon

## Dependencies
- `sqflite`: SQLite database for local storage
- `path`: File path utilities
- `intl`: Internationalization and date formatting
- `flutter_local_notifications`: Local push notifications
- `timezone`: Timezone support for scheduled notifications
- `permission_handler`: Runtime permission management

## Permissions
The app requires the following Android permissions:
- `POST_NOTIFICATIONS`: Display notifications
- `SCHEDULE_EXACT_ALARM`: Schedule precise notification timing
- `USE_EXACT_ALARM`: Use exact alarm scheduling
- `RECEIVE_BOOT_COMPLETED`: Restore notifications after device restart
- `VIBRATE`: Vibrate on notification
- `WAKE_LOCK`: Wake device for notifications

**Note:** These are **local notifications** managed by Android's AlarmManager. They work even when:
- ✅ App is completely closed
- ✅ Device is rebooted
- ✅ No internet connection
- ✅ Device is locked

**Learn more:**
- [NOTIFICATION_FAQ.md](NOTIFICATION_FAQ.md) - Common questions answered
- [HOW_NOTIFICATIONS_WORK.md](HOW_NOTIFICATIONS_WORK.md) - Technical details

## Testing & Troubleshooting

### Testing Notifications
Follow the step-by-step guide in [TESTING_NOTIFICATIONS.md](TESTING_NOTIFICATIONS.md) to verify notifications are working correctly.

Quick test:
1. Open app and grant notification permission
2. Go to Settings (⚙️ icon)
3. Tap "Test Notification"
4. You should see a notification immediately

### Troubleshooting
If you encounter any issues, refer to [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for detailed solutions.

Common issues:
- Notifications not appearing → Check app permissions and battery optimization
- Tasks not saving → The app handles notification errors gracefully; tasks will still save
- App not loading → Try `flutter clean` and rebuild
- Permission screen not showing → Clear app data or reinstall
