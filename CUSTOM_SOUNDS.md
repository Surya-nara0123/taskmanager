# Custom Notification Sounds Guide

## Adding a Custom Deadline Sound

The app uses different sounds for different types of notifications:
- **Reminder notifications**: Default system notification sound
- **Deadline notifications**: Custom urgent sound (or default if not provided)

### How to Add a Custom Sound

1. **Get a sound file**:
   - Format: MP3, OGG, or WAV
   - Duration: 2-5 seconds recommended
   - Find free sounds at:
     - https://notificationsounds.com/
     - https://freesound.org/
     - https://zapsplat.com/

2. **Prepare the file**:
   - Rename to: `deadline_sound.mp3` (or `.ogg`, `.wav`)
   - File name must be lowercase with no spaces or special characters

3. **Add to project**:
   ```bash
   # Place the file in:
   android/app/src/main/res/raw/deadline_sound.mp3
   ```

4. **Rebuild the app**:
   ```bash
   flutter clean
   flutter build apk
   ```

5. **Test**:
   - Install the app
   - Create a task with a 2-minute deadline
   - Wait for the deadline notification
   - You should hear your custom sound!

## Notification Differences

### Reminder Notifications (Before Deadline)
- Channel: "Task Reminders"
- Sound: Default system notification sound
- Vibration: Single pattern (short)
- Priority: High
- LED: Default

### Deadline Notifications (At Deadline)
- Channel: "Task Deadlines"
- Sound: Custom `deadline_sound` (if present) or default
- Vibration: Triple pattern (more urgent)
- Priority: Maximum
- LED: Red color
- Title: "⏰ Task Deadline!"

## Troubleshooting

### Sound not playing?
1. Check file is named exactly: `deadline_sound.mp3` (lowercase, no spaces)
2. Check file is in: `android/app/src/main/res/raw/`
3. Rebuild the app completely: `flutter clean && flutter build apk`
4. Check device volume is not muted
5. Check Do Not Disturb is off

### Still using default sound?
- If the custom sound file is not found, Android will use the default notification sound
- This is normal behavior and the app will still work fine

## Recommended Sounds

For deadline notifications, use:
- ✅ Urgent/alert tones
- ✅ Distinctive sounds (different from regular notifications)
- ✅ Short duration (2-5 seconds)
- ❌ Avoid very long sounds
- ❌ Avoid copyrighted music

## Example Sound Files

Good choices for deadline sounds:
- Alarm clock sounds
- Alert tones
- Urgent beeps
- Chimes
- Bell sounds

The key is to make it noticeably different from regular reminder notifications!
