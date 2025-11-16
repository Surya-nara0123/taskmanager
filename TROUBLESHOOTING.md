# Troubleshooting Guide

## Notification Issues

### Problem: "Error saving task" with notification-related error

**Cause**: The notification system may encounter issues when scheduling or canceling notifications.

**Solution**: The app now handles these errors gracefully:
- Tasks will still be saved even if notifications fail
- You'll see a message: "Task saved, but notifications may not work"
- The app will continue to function normally

**Steps to resolve**:
1. Go to Settings (⚙️ icon in Overview screen)
2. Toggle "Task Reminders" off and back on
3. If that doesn't work, try these steps:
   - Go to device Settings > Apps > Task Manager
   - Clear app cache (not data)
   - Reopen the app
   - Re-enable notifications in app Settings

### Problem: Not receiving notifications

**Check these settings**:

1. **App Permissions**:
   - Settings > Apps > Task Manager > Permissions
   - Ensure "Notifications" is enabled

2. **Notification Settings**:
   - Settings > Apps > Task Manager > Notifications
   - Ensure notifications are not blocked
   - Check that "Task Reminders" channel is enabled

3. **Battery Optimization**:
   - Settings > Apps > Task Manager > Battery
   - Set to "Unrestricted" or "Not optimized"
   - This prevents Android from killing background notifications

4. **Do Not Disturb**:
   - Check if Do Not Disturb mode is enabled
   - Add Task Manager to priority apps if needed

5. **Exact Alarm Permission** (Android 12+):
   - Settings > Apps > Task Manager > Alarms & reminders
   - Ensure "Allow setting alarms and reminders" is enabled

### Problem: Notifications arrive late or not at exact time

**Cause**: Android battery optimization or exact alarm permission

**Solution**:
1. Disable battery optimization for Task Manager
2. Grant "Exact Alarm" permission:
   - Settings > Apps > Task Manager > Alarms & reminders
   - Enable "Allow setting alarms and reminders"

### Problem: Permission screen doesn't appear on first launch

**Cause**: App may have cached the permission screen state

**Solution**:
1. Uninstall and reinstall the app, OR
2. Clear app data:
   - Settings > Apps > Task Manager > Storage
   - Tap "Clear Data"
   - Reopen the app

## Task Management Issues

### Problem: Tasks not appearing in Overview

**Solution**:
- Pull down to refresh the list
- Check if "Show Completed" toggle is off (if looking for completed tasks)
- Verify tasks exist in the Categories tab

### Problem: Deadline can't be set beyond today for Daily tasks

**This is by design**:
- Daily tasks must be completed within the same day
- Use Weekly or Monthly categories for tasks with future deadlines
- Or mark as "Standard Task" for recurring daily habits

### Problem: Database errors or tasks not saving

**Solution**:
1. Restart the app
2. If problem persists:
   - Export important task data (if possible)
   - Clear app data
   - Recreate tasks

## Performance Issues

### Problem: App is slow or laggy

**Solution**:
1. Clear app cache:
   - Settings > Apps > Task Manager > Storage > Clear Cache
2. Reduce number of completed tasks:
   - Delete old completed tasks from History
3. Restart the device

## General Tips

### Best Practices:
- Grant all requested permissions for full functionality
- Keep app updated to latest version
- Don't force-stop the app (prevents notifications)
- Set realistic deadlines to avoid notification spam
- Regularly review and delete old completed tasks

### If nothing works:
1. Note down your tasks
2. Uninstall the app completely
3. Restart your device
4. Reinstall the app
5. Grant all permissions when prompted
6. Recreate your tasks

## Reporting Issues

If you continue to experience problems:
1. Note the exact error message
2. Note what you were doing when the error occurred
3. Check if the issue is reproducible
4. Include your Android version and device model

## Known Limitations

- Notifications require Android 5.0 (API 21) or higher
- Exact alarm scheduling requires Android 12+ for precise timing
- Some manufacturers (Xiaomi, Huawei, etc.) have aggressive battery optimization that may affect notifications
- Background restrictions may prevent notifications on some devices
