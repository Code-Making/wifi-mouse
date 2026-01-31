# 🖱️ WiFi Mouse – Flutter + Go

Turn your **Android/iOS smartphone into a wireless mouse and touchpad** for your Windows PC using Wi-Fi or hotspot.  
No cables. No drivers. Just install and connect.

Built with **Flutter (mobile app)** and **Go (native server)** using **WebSockets + mDNS discovery**.

---

## 🚀 Features

- 📱 Use phone as **touchpad**
- 🖱️ Mouse move, left/right click
- 🧭 Smooth scrolling & drag
- 🌐 Auto device discovery using **mDNS**
- 🔁 Fallback reconnect using last known IP
- 🔐 Works over:
  - Home Wi-Fi
  - Android hotspot
  - iPhone hotspot
- ⚡ Low latency via WebSocket
- 🖥️ Native Windows mouse control (RobotGo)

---

## 🏗️ Tech Stack

**Mobile App**
- Flutter
- GetX (state management)
- WebSocket
- mDNS discovery (`bonsoir`)
- Android & iOS support

**Desktop Server**
- Go
- Gorilla WebSocket
- Zeroconf (mDNS)
- RobotGo (mouse control)
- Cross-compiled Windows binary

---

## 📂 Project Structure

```

wifi-mouse/
├── flutter-app/        # Flutter mobile application
│   ├── android/
│   ├── ios/
│   ├── lib/
│   ├── pubspec.yaml
│   └── README.md
│
├── go-server/          # Go WebSocket + mDNS server
│   ├── main.go
│   ├── go.mod
│   └── README.md
│
├── releases/           # Binary releases (via GitHub Releases)
│
└── README.md           # This file

````

---

## 📦 Download (No Build Required)

Go to **GitHub → Releases** and download:

- 🖥️ **Windows Server** → `wifi-mouse-server.exe`
- 📱 **Android App** → `wifi-mouse.apk`

> iOS requires manual build due to Apple restrictions.

---

## 🖥️ How to Run (Windows)

### Option 1: Using Prebuilt EXE (Recommended)
```bash
1. Download wifi-mouse-server.exe
2. Double-click to run
3. Allow firewall access if prompted
4. Keep it running
````

### Option 2: Build from Source

```bash
cd go-server
go mod tidy
go run main.go
```

---

## 📱 How to Run (Flutter App)

### Using APK

1. Install `wifi-mouse.apk`
2. Grant required permissions
3. Open the app
4. Auto-connect to PC

<img width="370" height="802" alt="image" src="https://github.com/user-attachments/assets/bdf54c60-2149-4f44-9169-dc0ebb885aba" />

### Build Manually

```bash
cd flutter-app
flutter pub get
flutter run
```

---

## 🔍 How Connection Works

1. Go server advertises itself via **mDNS** `_touchpad._tcp.local`
2. Mobile app discovers server automatically
3. WebSocket connection is established
4. Mouse events are streamed in real time
5. If mDNS fails → app reconnects using last IP

✔ Works even when mDNS is blocked on some routers
✔ Tested on Android & iOS hotspots

---

## 🔐 Permissions

### Android

* Nearby Wi-Fi Devices
* Network access
* Vibration (haptic feedback)

### Windows

* Firewall access (first run only)

---

## 🧠 Why This Project Is Interesting

* Real-world networking (WebSockets + mDNS)
* Cross-platform system control
* Native Go + Flutter integration
* Handles hotspot / network edge cases
* Clean architecture & reconnection logic

This is **not a tutorial app** — it’s a **production-style system tool**.

---

## 🛠️ Future Improvements

* macOS & Linux server support
* Keyboard input
* Multi-monitor support
* Encryption (TLS)
* QR-based pairing
* iOS TestFlight build

---

## 👨‍💻 Author

**Sonu Shah**
Flutter Developer | Go | Android
📍 Gujarat, India

---

## 📜 License

MIT License
Free to use, modify, and distribute.
