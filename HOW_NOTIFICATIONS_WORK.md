# How Local Notifications Work in Task Manager

## 🔔 What Are Local Notifications?

Local notifications are **scheduled on your device** and managed by Android's system, not by a remote server. This means they work completely offline and independently of the app.

## ✅ When Notifications WILL Work

### App States:
- ✅ **App in foreground** (you're using it)
- ✅ **App in background** (minimized but not closed)
- ✅ **App completely closed** (swiped away from recent apps)
- ✅ **App force-stopped** (stopped from Settings)
- ✅ **Device locked** (screen off)
- ✅ **After device reboot** (notifications are restored)
- ✅ **Airplane mode / No internet** (works offline)

### How It Works:
1. When you create a task, the app schedules notifications with Android's AlarmManager
2. Android stores these scheduled notifications in system memory
3. At the scheduled time, Android triggers the notification
4. The notification appears even if the app isn't running
5. No app code needs to be running for notifications to fire

## 🔧 Technical Details

### Scheduling Process:
```
User creates task → App calculates notification times → 
App registers alarms with Android → Android stores alarms → 
At scheduled time → Android fires notification → 
Notification appears in status bar
```

### What Happens When:

**App is closed:**
- Scheduled notifications remain in Android's AlarmManager
- Android will fire them at the correct time
- No app process needs to be running

**Device is rebooted:**
- Android fires BOOT_COMPLETED broadcast
- Our BootReceiver catches this
- flutter_local_notifications reschedules all pending notifications
- All your task reminders are restored

**App is updated:**
- Android fires MY_PACKAGE_REPLACED broadcast
- Notifications are automatically rescheduled
- No data loss

## ⚙️ Android System Components Used

### 1. AlarmManager
- System service that manages scheduled events
- Survives app closure
- Survives device sleep
- Uses `EXACT_ALLOW_WHILE_IDLE` for precise timing

### 2. BroadcastReceiver
- Listens for scheduled alarm events
- Listens for boot completion
- Triggers notification display

### 3. NotificationManager
- Displays the actual notification
- Manages notification channels
- Handles notification actions

## 🛡️ Permissions Required

### Critical Permissions:
1. **POST_NOTIFICATIONS** (Android 13+)
   - Required to show notifications
   - User must grant this

2. **SCHEDULE_EXACT_ALARM** (Android 12+)
   - Required for precise timing
   - Usually auto-granted, but some devices require user approval

3. **RECEIVE_BOOT_COMPLETED**
   - Allows app to restore notifications after reboot
   - Auto-granted (not dangerous permission)

4. **WAKE_LOCK**
   - Allows device to wake up for notifications
   - Auto-granted

## ⚠️ Potential Issues

### Battery Optimization
**Problem:** Some devices aggressively kill background processes

**Solution:**
- Disable battery optimization for Task Manager
- Settings → Apps → Task Manager → Battery → Unrestricted

### Manufacturer Restrictions
Some manufacturers add extra restrictions:

**Xiaomi (MIUI):**
- Go to Settings → Apps → Manage apps → Task Manager
- Enable "Autostart"
- Disable "Battery saver"

**Huawei (EMUI):**
- Settings → Battery → App launch
- Set Task Manager to "Manage manually"
- Enable all three options

**Samsung (One UI):**
- Settings → Apps → Task Manager → Battery
- Set to "Unrestricted"
- Disable "Put app to sleep"

**OnePlus (OxygenOS):**
- Settings → Battery → Battery optimization
- Select "All apps"
- Find Task Manager → Don't optimize

### Do Not Disturb Mode
- Notifications may be silenced during DND
- Add Task Manager to priority apps if needed

## 🧪 Testing Closed App Notifications

### Test 1: Background Test
1. Create task with 2-minute deadline
2. Press home button (app goes to background)
3. Wait for notification
4. ✅ Should appear at deadline

### Test 2: Closed App Test
1. Create task with 2-minute deadline
2. Swipe app away from recent apps (completely close)
3. Wait for notification
4. ✅ Should still appear at deadline

### Test 3: Force Stop Test
1. Create task with 2-minute deadline
2. Go to Settings → Apps → Task Manager → Force Stop
3. Wait for notification
4. ✅ Should still appear (AlarmManager survives force stop)

### Test 4: Reboot Test
1. Create task with 10-minute deadline
2. Reboot device
3. Wait for notification time
4. ✅ Should appear after reboot

## 📊 Notification Lifecycle

```
Task Created
    ↓
Calculate notification times (1hr, 30min, 15min, 5min, deadline)
    ↓
Schedule with AlarmManager (stored in system)
    ↓
App can be closed/killed
    ↓
[Time passes...]
    ↓
AlarmManager triggers at scheduled time
    ↓
BroadcastReceiver wakes up
    ↓
Notification displayed
    ↓
User sees notification (app still closed)
```

## 🔍 Debugging

### Check if notifications are scheduled:
```bash
adb shell dumpsys alarm | grep taskmanager
```

### Check notification channels:
```bash
adb shell dumpsys notification | grep taskmanager
```

### View logs when notification fires:
```bash
adb logcat | grep -i "notification\|alarm"
```

## 💡 Best Practices

### For Reliable Notifications:
1. ✅ Grant all requested permissions
2. ✅ Disable battery optimization
3. ✅ Don't force-stop the app unnecessarily
4. ✅ Keep device time accurate
5. ✅ Check manufacturer-specific settings

### For Users:
- Notifications work best when battery optimization is disabled
- Some devices need "Autostart" permission
- Notifications survive app closure and reboots
- No internet connection required

## 🎯 Summary

**Your notifications WILL work when the app is closed because:**
1. They're scheduled with Android's system (AlarmManager)
2. Android manages them independently of your app
3. The system fires them at the correct time
4. Boot receiver restores them after reboot
5. No app process needs to be running

**This is NOT push notifications:**
- No server required
- No internet required
- No Firebase or cloud service
- Everything happens locally on the device

**Think of it like an alarm clock:**
- You set an alarm
- You can close the clock app
- The alarm still rings
- Same principle for task notifications!
