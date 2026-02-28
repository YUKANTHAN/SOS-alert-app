# How to Run SheGuard Women's Safety App

This guide will help you run both the backend server and the Flutter mobile app.

## Prerequisites

Before running the project, ensure you have:
- **Node.js** installed (for backend)
- **Flutter SDK** installed (for mobile app)
- An **Android Emulator** or **physical device** for testing

---

## Step 1: Install Backend Dependencies

1. Open a terminal/command prompt
2. Navigate to the backend folder:
   ```bash
   cd c:\Users\jagan\my_project\backend
   ```
3. Install the required Node.js packages:
   ```bash
   npm install
   ```

---

## Step 2: Start the Backend Server

In the same terminal (still in the `backend` folder), run:
```bash
node server.js
```

You should see:
```
Server running on port 3000
```

**Keep this terminal window open** - the server needs to keep running while you use the app.

---

## Step 3: Run the Flutter App

1. Open a **new terminal** (don't close the backend one!)
2. Navigate to the project root:
   ```bash
   cd c:\Users\jagan\my_project
   ```
3. Get Flutter dependencies:
   ```bash
   flutter pub get
   ```
4. Connect your Android device or start an emulator
5. Run the app:
   ```bash
   flutter run
   ```

---

## Testing on Different Devices

### Android Emulator
- The app is pre-configured to use `http://10.0.2.2:3000` (which maps to localhost on your computer)
- No changes needed!

### Physical Android Device
1. Make sure your phone and computer are on the **same Wi-Fi network**
2. Find your computer's IP address:
   - Open Command Prompt and run: `ipconfig`
   - Look for "IPv4 Address" (e.g., `192.168.1.5`)
3. Update `lib/config.dart`:
   ```dart
   static String get baseUrl {
     if (Platform.isAndroid) {
       return 'http://YOUR_COMPUTER_IP:3000'; // e.g., http://192.168.1.5:3000
     } else {
       return 'http://localhost:3000';
     }
   }
   ```

### iOS Simulator
- The default `http://localhost:3000` should work
- No changes needed!

---

## Testing the App

1. **Grant Permissions**: When the app launches, allow location permissions
2. **Check Tracking**: You should see "Tracking Started..." and your current coordinates
3. **Test SOS**: Tap the big red SOS button
4. **Verify Backend**: Check `backend/sos_alerts.txt` to see the logged alert

---

## Troubleshooting

### "Connection refused" or "Failed to send location"
- Make sure the backend server is running
- Check that you're using the correct IP address for physical devices
- Verify your firewall isn't blocking port 3000

### "Location permissions denied"
- Go to your phone's Settings → Apps → SheGuard → Permissions
- Enable Location permissions

### Backend not starting
- Make sure Node.js is installed: `node --version`
- Try reinstalling dependencies: `npm install`

---

## Quick Reference

| Action | Command |
|--------|---------|
| Start Backend | `cd backend && node server.js` |
| Run Flutter App | `flutter run` |
| View Backend Logs | Check terminal where `node server.js` is running |
| View Location History | Open `backend/locations.txt` |
| View SOS Alerts | Open `backend/sos_alerts.txt` |
