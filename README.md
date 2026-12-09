# NyraSafe — Smart Invisible Shield

> **AI-Augmented, Offline-Resilient Women's Safety & Forensic Evidence System**  
> Final Year Engineering Project (Review 1) • **Team HackSheld** (Omkar Madkar, Pruthviraj, Sam, Ridhima) — AISSMS

NyraSafe (`smart_invisible_shield`) is a discreet Android personal protection application designed to detect violent physical distress even when the phone is locked or the app is swiped closed, send cellular SOS alerts with live GPS coordinates without requiring mobile data, and silently capture encrypted photo, audio, and PDF forensic evidence locally.

---

## Aim & Vision

- **Aim:** Provide a zero-friction, background-capable emergency shield that requires no unlocking or manual dialing during a confrontation, dispatches cellular SMS with location offline, and preserves tamper-evident local forensics.
- **Vision:** Evolve from a smartphone-only safety app into an integrated personal protection ecosystem combining on-device edge AI, offline mesh/cellular resilience, wearable IoT panic hardware, and legally structured incident reporting accessible on budget Android phones with zero cloud billing.

---

## Core Architecture & SOS Pipeline

```text
[Trigger Layer]
  ├── Foreground Shake (> 35.0 m/s², 5 hits in 2.0s)
  ├── Background / Closed-App Shake (> 26.0 m/s², 5 hits in 2.5s @ SensorInterval.gameInterval)
  └── Manual Map / Emergency SOS Button
          │
          ▼
[Native Bridge: plugins/sos_native_bridge]
  ├── isAppInForeground (Application.ActivityLifecycleCallbacks + PowerManager + KeyguardManager)
  ├── bringToForeground (wakes UI if permitted)
  └── sendSMS (Android SmsManager.sendMultipartTextMessage)
          │
          ▼
[Alert & Forensics Pipeline]
  ├── UI Open/Alive ──► 5s Countdown Dialog (Cancel / Send Now)
  ├── UI Closed/Locked ► Full-Screen Notification (ID 911) + Direct Background SMS after 6s
  └── Silent Evidence Capture (No black camera overlay):
        ├── Rear Photo ─(700ms + 300ms HW release)─► Front Photo (Gallery: NyraSafe Alerts)
        ├── Concurrent 35s AAC-LC Audio (44.1 kHz, .m4a)
        ├── Offline-First A4 PDF Emergency Incident Report
        ├── Public Export ─► Downloads/NyraSafe/ (Android MediaStore)
        └── Encrypted Vault ─► AES-256-CBC (.enc, PIN: 1234) + Firestore Metadata (Spark Plan)
```

---

## Implemented Features

| Category | Feature | Implementation Details |
|---|---|---|
| **SOS Triggers** | Foreground Violent Shake | `ShakeDetectorService` detects 5+ peaks `> 35.0 m/s²` in 2s (or single impact `I > 0.8`) and launches a 5s countdown dialog. |
| **Background Protection** | Closed-App & Lock-Screen SOS | `flutter_background_service` (`NyraSafe Active`, ID `888`) + custom `sos_native_bridge` Kotlin plugin detects shakes even when minimized, swiped away, or screen-locked (`12s` cooldown), firing high-priority notification `911` and background SMS after `6s` if unacknowledged. |
| **Emergency Dispatch** | Direct Cellular SMS & Email | `com.smartshield/sms` dispatches multipart SMS via Android `SmsManager` without opening the SMS app; optional `mailto:` SOS Email composer via `sos_email_helper.dart`. |
| **Trusted Contacts** | Persistent Contact Manager | Add, edit, and delete contacts (`Name`, `Phone`, optional `Email/Gmail`) persisted via `SharedPreferences` across both UI and background isolates. |
| **Silent Camera** | Invisible Dual-Lens Capture | `CameraService` captures Rear (`600ms` stabilize) → `700ms` wait / `300ms` controller release → Front (`600ms` stabilize) silently without pushing a black camera screen. |
| **Audio Evidence** | Concurrent 35s Recording | `AudioCaptureService` records 35s mono AAC-LC (`44.1 kHz`, `128 kbps`) concurrently without blocking SMS, photos, or PDF creation. |
| **PDF Proof** | Offline-First Incident Report | `EvidenceService` generates an A4 PDF with user profile, timestamp, GPS coordinates, Google Maps link, and rear+front photos before any network call. |
| **Forensic Storage** | MediaStore + AES-256 Vault | `MainActivity.kt` (`com.smartshield/media`) saves PDF/Audio to `Downloads/NyraSafe/`; `EncryptionService` encrypts Vault copies (`.enc`) with AES-256-CBC (`PIN: 1234`), playable/shareable in-app (`just_audio`, `open_filex`, `share_plus`). |
| **Maps & Community** | Live Map, Safe Zones & Helplines | `NavigateScreen` (Google Maps with Safe/Danger zones & SOS view), `CommunityScreen` (incident feed + map location picker + 112 / 1091 quick-dial), `CheckInScreen`, and `FakeCallScreen` UI. |
| **Cloud Sync** | Firebase Spark Plan (No Billing) | Anonymous Firebase Auth + Cloud Firestore `sos_alerts` collection (`local_only` / `background_sms`) with offline SQLite queueing; Firebase Storage intentionally omitted. |

---

## Connectivity & Offline Resilience

| Network State | SMS Alert | GPS & Address | PDF / Photos / 35s Audio / Vault | Cloud Firestore |
|---|---|---|---|---|
| **Mobile Data / Wi-Fi + Signal** | Sent immediately | GPS + reverse-geocoded street address | Generated & encrypted locally | Synced in real time |
| **No Mobile Data (Cellular Signal Only)** | **Sent immediately** via carrier SMS | **Satellite GPS works** (falls back to `Lat, Lng`) | **100% functional offline** | Queued locally; syncs on reconnect |
| **Dead Zone (No Data & No Signal)** | Queued/blocked by tower absence | Satellite GPS works outdoors | **100% functional locally** | Queued locally |

---

## Tech Stack & Android Compatibility

- **Framework:** Flutter `3.35.7` (Stable) • Dart `3.9.2` (`sdk: ^3.7.0`)
- **Native Android:** Kotlin `2.3.10`, Java `17`, AGP `8.9.1`, Gradle `8.12`, NDK `27.0.12077973`
- **Custom Plugin:** `smart_invisible_shield/plugins/sos_native_bridge` (`com.smartshield/sos` & `com.smartshield/sms` registered across both main and background `FlutterEngine`s)
- **Key Packages:** `flutter_background_service`, `flutter_local_notifications`, `sensors_plus`, `camera`, `record`, `just_audio`, `geolocator`, `geocoding`, `google_maps_flutter`, `pdf`, `encrypt`, `gal`, `firebase_core`, `firebase_auth`, `cloud_firestore`, `tflite_flutter`, `permission_handler`, `shared_preferences`, `share_plus`, `open_filex`, `url_launcher`
- **Backend Reference (`backend/`):** Node.js, Express, Socket.IO, Helmet, CORS, `firebase-admin` (optional server component)
- **Android SDK Range:** `minSdk = 24` (**Android 7.0 Nougat**) to `targetSdk = 36` (**Android 16**); optimal on **Android 10–15**; verified on physical **Android 13 (API 33)**.

---

## Mathematical & ML Components

- **3-Axis Shake Magnitude:**  
  $$\|\vec{a}\| = \sqrt{a_x^2 + a_y^2 + a_z^2}$$
  - Background (`SensorInterval.gameInterval`): `> 26.0 m/s²`, `5` hits in `2500 ms`, `12 s` cooldown.
  - Foreground: `> 35.0 m/s²`, `5` hits in `2000 ms`, normalized intensity $I = \text{clamp}((\|\vec{a}\| - 35.0)/35.0, 0, 1)$.
- **Composite Danger Score (`DangerScoringService`, 0–100):**  
  $$S = \text{round}\big(\text{clamp}(100 \times (0.30\,s_{\text{shake}} + 0.25\,s_{\text{audio}} + 0.20\,s_{\text{loc}} + 0.10\,s_{\text{time}} + 0.10\,s_{\text{iso}} + 0.05\,s_{\text{speed}}),\, 0,\, 100)\big)$$
- **On-Device ML Asset (Review-2 Activation):** Bundled `assets/ml/yamnet.tflite` (4.13 MB, 521-class AudioSet CNN) with ZCR harmonicity filtering and 128-D L2-normalized voice embedding (`cosineSimilarity > 0.94`). Currently disabled in Review 1 (`_isFeatureHardDisabled = true` in `voice_service.dart`) to avoid microphone contention with the 35-second SOS audio recorder.

---

## Repository Structure

```text
.
├── README.md
├── backend/                          # Reference Node.js + Express + Socket.IO server
└── smart_invisible_shield/           # Active Flutter Android Application
    ├── android/                      # Manifest, Gradle, MainActivity (MediaStore)
    ├── assets/ml/yamnet.tflite       # Bundled TensorFlow Lite audio event model
    ├── lib/
    │   ├── app.dart                  # Lifecycle, permissions, SOS UI & silent orchestration
    │   ├── data/                     # Models & SharedPreferences persistence
    │   ├── features/                 # Home, Navigate, Community, Check-In, Alerts, Profile/Vault
    │   └── services/                 # Background service, Camera, Audio, PDF, Encryption, SMS, ML
    ├── plugins/sos_native_bridge/    # Local Kotlin FlutterPlugin for UI + Background engines
    └── test/widget_test.dart         # Flutter widget smoke test
```

---

## Getting Started (Local Build & Testing)

1. **Prerequisites:** Flutter SDK `3.35+`, Java 17, Android SDK, and a physical Android device with SIM card (recommended Android 10–15).
2. **Install dependencies & run:**
   ```bash
   cd smart_invisible_shield
   flutter pub get
   flutter analyze
   flutter test
   flutter run
   ```
3. **Important Android Device Permissions for Background / Closed-App SOS:**
   - Grant **Location (Allow all the time)**, **Notifications**, **SMS**, **Camera**, **Microphone**, and **Display over other apps**.
   - Allow **Ignore battery optimizations** when prompted (and enable **Allow background activity / auto-launch** on OnePlus/Xiaomi/Realme ROMs) so the OS does not terminate `BackgroundService` after swiping the app away.

---

## Pending Roadmap & Future IoT Expansion

- **Software & Cloud (Review 2):** Multi-user Firebase Auth + profiles, live YAMNet + multi-sensor Danger Score fusion, automated Check-In ETA SOS trigger, Keystore-backed AES keys + biometric Vault unlock, and cloud push/SMS/email relay.
- **IoT Hardware Integration:**
  1. **BLE Wearable Panic Button / Smart Ring (`nRF52` / `ESP32-C3`)** via `flutter_blue_plus`.
  2. **Smartwatch PPG Heart-Rate + IMU Struggle Telemetry** feeding `DangerScoringService`.
  3. **Standalone GSM/GPS Keychain (`ESP32 + SIM800L + NEO-6M`)** for phone-loss/destruction failover.
  4. **Campus / Dead-Zone BLE & LoRa Mesh Relay (`BluetoothMeshService` + `SX1278`)**.
