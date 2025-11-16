# Testing Notifications - Step by Step Guide

## ✅ Step 1: Check App Loads
1. Install the app: `flutter install` or install the APK
2. Open the app - you should see the permission screen
3. Tap "Enable Notifications" and grant permission
4. App should load to the Overview screen

## ✅ Step 2: Test Immediate Notification
1. Tap the Settings icon (⚙️) in the Overview screen
2. Scroll down and tap "Test Notification"
3. You should see a notification appear immediately
4. **If you see the notification**: ✅ Basic notifications are working!
5. **If you don't see it**: ❌ Go to troubleshooting below

## ✅ Step 3: Test Scheduled Notifications
1. Create a new task with a deadline 10 minutes from now
2. Save the task
3. Check the console/logcat for messages like:
   ```
   Scheduling notification X for [time]
   Successfully scheduled notification X
   ```
4. Wait for the notifications (5 min before, at deadline)

## 🔍 Debugging Steps

### Check Console Output
When you create a task, you should see logs like:
```
=== Scheduling notifications for task: [Task Name] ===
Current time: [timestamp]
Task deadline: [timestamp]
Time until deadline: X minutes
Will schedule Y notifications
Scheduling notification [id] for [time]
Successfully scheduled notification [id]
=== Finished scheduling notifications ===
```

### Check Permissions
1. Go to device Settings > Apps > Task Manager
2. Check these permissions:
   - ✅ Notifications: Allowed
   - ✅ Alarms & reminders: Allowed (Android 12+)
3. Check notification settings:
   - Settings > Apps > Task Manager > Notifications
   - Ensure "Task Reminders" channel is enabled

### Check Battery Optimization
1. Settings > Apps > Task Manager > Battery
2. Set to "Unrestricted" or "Not optimized"
3. This prevents Android from killing scheduled notifications

### Test with Short Deadline
Create a task with deadline in 2-3 minutes:
1. Create new task
2. Set deadline to 2 minutes from now
3. Save task
4. You should get notification at deadline

### Test with App Closed (IMPORTANT!)
**Notifications work even when app is closed:**
1. Create task with 3-minute deadline
2. **Close the app completely** (swipe away from recent apps)
3. Wait for notification time
4. ✅ Notification should still appear!
5. This proves local notifications work independently

### Test After Reboot
**Notifications survive device restart:**
1. Create task with 10-minute deadline
2. Reboot your device
3. Don't open the app
4. Wait for notification time
5. ✅ Notification should appear after reboot

## 📱 Using ADB to Check Logs

Connect your device and run:
```bash
adb logcat | grep -i "notification\|flutter"
```

Look for:
- "Scheduling notification" messages
- "Successfully scheduled" confirmations
- Any error messages

## 🐛 Common Issues

### Issue: "Permissions not granted"
**Solution**: 
- Go to Settings screen in app
- Toggle notifications on
- Grant permission when prompted

### Issue: "Error scheduling notification"
**Solution**:
- Check console for specific error
- Ensure exact alarm permission is granted
- Try rebooting device

### Issue: Notifications don't appear at scheduled time
**Solution**:
- Check battery optimization is disabled
- Ensure Do Not Disturb is off
- Try creating task with very short deadline (1-2 min)

### Issue: App crashes on launch
**Solution**:
- Uninstall app completely
- Run `flutter clean`
- Rebuild and reinstall
- Grant all permissions

## 📊 Expected Behavior

For a task with deadline 1 hour from now:
- ✅ Notification at 1 hour before (immediately if created)
- ✅ Notification at 30 minutes before
- ✅ Notification at 15 minutes before
- ✅ Notification at 5 minutes before
- ✅ Notification at deadline

For a task with deadline 10 minutes from now:
- ✅ Notification at 5 minutes before
- ✅ Notification at deadline

## 🎯 Quick Test Checklist

- [ ] App loads without crashing
- [ ] Permission screen appears on first launch
- [ ] Can grant notification permission
- [ ] Test notification works from Settings
- [ ] Can create tasks
- [ ] Console shows "Scheduling notification" messages
- [ ] Console shows "Successfully scheduled" messages
- [ ] Notifications appear at scheduled times
- [ ] Completing task cancels notifications
- [ ] Editing deadline updates notifications

## 💡 Tips

1. **Start with test notification**: Always test the immediate notification first
2. **Use short deadlines**: Test with 2-5 minute deadlines initially
3. **Check logs**: Console output tells you exactly what's happening
4. **One task at a time**: Test with single task first
5. **Reboot if needed**: Sometimes Android needs a reboot for alarm permissions

## 🆘 Still Not Working?

If notifications still don't work after all these steps:
1. Note your Android version
2. Note your device manufacturer (Samsung, Xiaomi, etc.)
3. Check if other apps' notifications work
4. Some manufacturers (Xiaomi, Huawei) have extra restrictions
5. You may need to add app to "Autostart" or "Protected apps"
