# Notification FAQ - Common Questions

## ❓ Will notifications work if I close the app?

**YES!** Absolutely. These are **local notifications** scheduled with Android's system. They work exactly like an alarm clock - you can close the clock app, but the alarm still rings.

### What happens when you close the app:
1. ✅ Scheduled notifications remain in Android's AlarmManager
2. ✅ Android fires them at the correct time
3. ✅ Notifications appear even with app completely closed
4. ✅ No app process needs to be running

## ❓ Do I need internet for notifications?

**NO!** These are local notifications, not push notifications. They work completely offline.

- ✅ Work in airplane mode
- ✅ Work without WiFi
- ✅ Work without mobile data
- ✅ No server required
- ✅ No Firebase needed

## ❓ What if I reboot my device?

**Notifications are restored!** The app has a boot receiver that reschedules all pending notifications after device restart.

1. You create tasks with deadlines
2. You reboot your device
3. Android fires BOOT_COMPLETED broadcast
4. Our app reschedules all notifications
5. ✅ All your reminders are back!

## ❓ What if I force-stop the app?

**Notifications still work!** AlarmManager survives force-stop.

- Settings → Apps → Task Manager → Force Stop
- ✅ Scheduled notifications remain active
- ✅ They will still fire at the correct time

## ❓ What's the difference between local and push notifications?

### Local Notifications (What you have):
- ✅ Scheduled on device
- ✅ Work offline
- ✅ Work when app is closed
- ✅ No server needed
- ✅ Instant setup
- ✅ Free

### Push Notifications (What you DON'T have):
- ❌ Require server (Firebase, etc.)
- ❌ Need internet connection
- ❌ More complex setup
- ❌ May have costs
- ✅ Can be sent remotely

## ❓ Why am I not receiving notifications?

### Check these in order:

1. **Permissions**
   - Settings → Apps → Task Manager → Permissions
   - Ensure "Notifications" is enabled

2. **Notification Channel**
   - Settings → Apps → Task Manager → Notifications
   - Ensure "Task Reminders" is enabled

3. **Battery Optimization**
   - Settings → Apps → Task Manager → Battery
   - Set to "Unrestricted"

4. **Exact Alarm Permission** (Android 12+)
   - Settings → Apps → Task Manager → Alarms & reminders
   - Ensure enabled

5. **Do Not Disturb**
   - Check if DND is on
   - Add app to priority if needed

6. **Manufacturer Settings**
   - Xiaomi: Enable "Autostart"
   - Huawei: Set to "Manage manually"
   - Samsung: Disable "Put app to sleep"
   - OnePlus: Disable battery optimization

## ❓ How can I test if notifications work?

### Quick Test:
1. Open app
2. Go to Settings (⚙️)
3. Tap "Test Notification"
4. Check if notification appears immediately

### Real Test:
1. Create task with 2-minute deadline
2. Close app completely
3. Wait 2 minutes
4. ✅ Notification should appear

## ❓ When will I receive notifications?

For each task, you'll get notifications at:
- 1 hour before deadline (if deadline is >1 hour away)
- 30 minutes before deadline (if deadline is >30 min away)
- 15 minutes before deadline (if deadline is >15 min away)
- 5 minutes before deadline (if deadline is >5 min away)
- At the exact deadline

## ❓ Can I customize notification times?

Currently, notification times are fixed at 1hr, 30min, 15min, 5min, and deadline. This ensures you get timely reminders without notification spam.

## ❓ What happens when I complete a task?

- ✅ All scheduled notifications for that task are automatically canceled
- ✅ You won't receive reminders for completed tasks
- ✅ Happens instantly when you mark task as 100% complete

## ❓ What happens when I change a deadline?

- ✅ Old notifications are canceled
- ✅ New notifications are scheduled based on new deadline
- ✅ Updates happen automatically

## ❓ What happens when I delete a task?

- ✅ All notifications for that task are canceled
- ✅ No orphaned notifications remain

## ❓ Do notifications drain battery?

**No, minimal impact.** Local notifications use Android's AlarmManager which is very battery-efficient:
- Notifications are scheduled, not constantly checked
- No background service running
- No network requests
- Similar battery usage to alarm clock apps

## ❓ How many notifications can I have?

- Each task can have up to 5 notifications (1hr, 30min, 15min, 5min, deadline)
- Android supports thousands of scheduled notifications
- No practical limit for normal usage

## ❓ Will notifications work on all Android versions?

- ✅ Android 5.0+ (API 21+): Basic notifications
- ✅ Android 8.0+ (API 26+): Notification channels
- ✅ Android 12+ (API 31+): Exact alarms (requires permission)
- ✅ Android 13+ (API 33+): Runtime notification permission

## ❓ What if I'm on Xiaomi/Huawei/Samsung?

These manufacturers have aggressive battery optimization. You need to:

**Xiaomi (MIUI):**
- Settings → Apps → Manage apps → Task Manager
- Enable "Autostart"
- Battery saver → No restrictions

**Huawei (EMUI):**
- Settings → Battery → App launch
- Task Manager → Manage manually
- Enable all three toggles

**Samsung (One UI):**
- Settings → Apps → Task Manager → Battery
- Unrestricted
- Disable "Put app to sleep"

**OnePlus (OxygenOS):**
- Settings → Battery → Battery optimization
- Task Manager → Don't optimize

## ❓ Can I see scheduled notifications?

Not directly in the app, but you can check via ADB:
```bash
adb shell dumpsys alarm | grep taskmanager
```

## ❓ What if notifications are delayed?

**Possible causes:**
1. Battery optimization is enabled → Disable it
2. Device in deep sleep → Normal, notification will fire when device wakes
3. Exact alarm permission not granted → Grant in settings
4. Manufacturer restrictions → Check manufacturer-specific settings

## ❓ Are notifications secure?

- ✅ All data stored locally on device
- ✅ No data sent to external servers
- ✅ No internet connection required
- ✅ No tracking or analytics
- ✅ Notifications only visible to you

## ❓ Can I disable notifications?

Yes, multiple ways:
1. **In app:** Settings → Toggle "Task Reminders" off
2. **System:** Settings → Apps → Task Manager → Notifications → Disable
3. **Per channel:** Settings → Apps → Task Manager → Notifications → Task Reminders → Disable

## ❓ Will notifications work after app update?

**YES!** Android fires MY_PACKAGE_REPLACED broadcast when app is updated, and notifications are automatically rescheduled.

## ❓ What if I clear app data?

- ❌ All tasks are deleted
- ❌ All notifications are canceled
- ❌ You'll need to recreate your tasks
- ✅ App will work normally after recreating tasks

## ❓ Can I get notifications on my smartwatch?

If your smartwatch is connected to your phone and syncs notifications, then YES! The notifications will appear on your watch just like any other Android notification.

## 🆘 Still have questions?

Check these resources:
- [HOW_NOTIFICATIONS_WORK.md](HOW_NOTIFICATIONS_WORK.md) - Technical details
- [TESTING_NOTIFICATIONS.md](TESTING_NOTIFICATIONS.md) - Testing guide
- [TROUBLESHOOTING.md](TROUBLESHOOTING.md) - Common issues and solutions
