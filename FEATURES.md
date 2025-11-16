# Task Manager - Feature Overview

## 🎯 Core Features

### 1. Overview Dashboard (Main Screen)
The Overview screen is your command center, showing all tasks sorted by deadline:

**Timeframe Groups:**
- 🔴 **Overdue**: Tasks past their deadline (highlighted in red)
- 🟠 **Today**: Tasks due today
- 🟢 **Tomorrow**: Tasks due tomorrow
- 🔵 **This Week**: Tasks due within 7 days
- ⚪ **Later**: Tasks due beyond this week

**Features:**
- Task count badges for each group
- Toggle completed tasks visibility
- Pull-to-refresh functionality
- Quick access to add new tasks

### 2. Category Organization
Tasks are organized into three main categories:

**Daily & Standard Tab:**
- **Daily Tasks**: One-time tasks for today
- **Standard Tasks**: Recurring daily habits (marked with purple badge)
- Deadline: Must be within the same day (EOD default)

**Weekly Tab:**
- Tasks with weekly deadlines
- Default: End of current week
- Can be extended beyond the week

**Monthly Tab:**
- Tasks with monthly deadlines
- Default: End of current month
- Can be extended beyond the month

### 3. Smart Notifications 🔔
Automatic reminders keep you on track:

**Notification Schedule:**
- ⏰ 1 hour before deadline
- ⏰ 30 minutes before deadline
- ⏰ 15 minutes before deadline
- ⏰ 5 minutes before deadline
- 🚨 At deadline (final reminder)

**Smart Features:**
- Auto-schedule when creating/editing tasks
- Auto-cancel when task is completed
- Auto-update when deadline changes
- Persist across device restarts

### 4. Task Management
Complete control over your tasks:

**Create/Edit:**
- Title and description
- Category selection
- Standard task toggle (for daily habits)
- Custom deadline picker
- Initial completion percentage

**Progress Tracking:**
- 0-100% completion slider
- Quick buttons: 0%, 25%, 50%, 75%, 100%
- Visual progress bars
- Automatic completion at 100%

**Actions:**
- Edit task details
- Update progress
- Change deadline
- Delete task

### 5. History Tracking 📊
Review your productivity over time:

**Day-wise View:**
- Tasks grouped by date
- Completion statistics per day
- Average progress calculation
- "Today" and "Yesterday" labels

**Task Details:**
- Completion status
- Progress percentage
- Task category
- Visual indicators

## 🎨 User Interface

### Bottom Navigation
1. **Overview** (Dashboard icon): All tasks by deadline
2. **Categories** (Category icon): Tasks by type
3. **History** (History icon): Past performance

### Visual Indicators
- 🟣 Purple badge: Standard tasks
- 🔴 Red text/icon: Overdue tasks
- ⚠️ Warning icon: Deadline approaching
- ✅ Green: Completed tasks
- 📊 Progress bars: Visual completion status

### Interactive Elements
- Floating Action Button: Add new task
- Pull-to-refresh: Update task lists
- Swipe gestures: Natural navigation
- Context menus: Quick actions

## 🔧 Technical Features

### Database
- SQLite for persistent storage
- Automatic schema migration
- Foreign key relationships
- Efficient querying

### Notifications
- Background scheduling
- Exact alarm timing
- Boot-completed receiver
- Multiple notification channels

### Performance
- Lazy loading
- Efficient sorting
- Minimal re-renders
- Optimized queries

## 📱 Android Integration

### Permissions
- Notification display
- Exact alarm scheduling
- Boot receiver
- Vibration

### Compatibility
- Android 5.0+ (API 21+)
- Material Design 3
- Dark mode support (system)
- Adaptive icons

## 🚀 Getting Started

1. **First Launch**: 
   - You'll see a welcome screen explaining notification benefits
   - Tap "Enable Notifications" to grant permission
   - Or skip and enable later in Settings
   
2. **Add Tasks**: Tap the + button

3. **Set Deadlines**: Choose appropriate times

4. **Track Progress**: Update completion percentage

5. **Review History**: Check your productivity

## 🔔 Notification Permission Flow

### First Time Setup
When you first open the app, you'll see a permission request screen that explains:
- Why notifications are helpful
- What reminders you'll receive
- How to manage them later

### Permission Options
- **Enable Notifications**: Grants permission and schedules reminders
- **Skip for now**: Continue without notifications (can enable later)

### Managing Permissions Later
1. Tap the settings icon (⚙️) in the Overview screen
2. Toggle "Task Reminders" on/off
3. If permission was denied, you'll be guided to device settings

### How Notifications Work
- Automatically scheduled when you create/edit tasks
- Auto-cancel when tasks are completed
- Update when you change deadlines
- Persist across device restarts
- Only sent for incomplete tasks with future deadlines

## 💡 Tips

- Use **Standard Tasks** for daily habits like exercise or meditation
- Set realistic deadlines to avoid constant overdue notifications
- Check the **Overview** tab each morning to plan your day
- Review **History** weekly to track consistency
- Toggle completed tasks off for a cleaner view
- Update progress incrementally as you work on tasks
