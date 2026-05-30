# 🐄 Cattle Health Monitoring System (CHMS) using Wireless Sensor Networks (WSN)

An end-to-end, real-time Internet-of-Things (IoT) health tracking and safety system designed for modern livestock farming. By leveraging a low-power **Wireless Sensor Network (WSN)**, **ESP32 microcontroller nodes**, and **Firebase Cloud telemetry**, CHMS enables farmers to continuously monitor cattle vitals, detect environmental hazards, and analyze behavioral activities through a cross-platform mobile application.

---

## 📌 Project Architecture & Data Flow

```mermaid
graph TD
    subgraph WSN Cattle Node (Hardware)
        DHT11[DHT11 Sensor: Ambient Temp & Humidity]
        MAX30102[MAX30102 Sensor: Heart Rate & Body Temp]
        MPU6050[MPU6050 6-Axis IMU: Activity & Orientation]
        MQ135[MQ135 Sensor: Hazardous Gas]
        ESP32[ESP32 Master Controller]
        
        DHT11 --> ESP32
        MAX30102 --> ESP32
        MPU6050 --> ESP32
        MQ135 --> ESP32
    end

    subgraph Cloud Infrastructure
        Firebase[Firebase Realtime Database]
        ESP32 -- "Wi-Fi Secure Sync (JSON)" --> Firebase
    end

    subgraph Client Applications
        Flutter[Flutter Mobile App: CHMS Monitor]
        AppInv[MIT App Inventor Dashboard]
        
        Firebase -- "Real-Time Telemetry" --> Flutter
        Firebase -- "Real-Time Telemetry" --> AppInv
    end

    style WSN Cattle Node fill:#f9f9f9,stroke:#333,stroke-width:2px
    style Cloud Infrastructure fill:#e1f5fe,stroke:#0288d1,stroke-width:2px
    style Client Applications fill:#efebe9,stroke:#5d4037,stroke-width:2px
```

---

## ✨ Key Features

*   **❤️ Real-time Vitals Monitoring**: Tracks heart rate (BPM) and direct body temperature using an integrated photoplethysmogram (PPG) and thermal reading algorithm via a custom physical body contact system.
*   **🏃 Behavior & Activity Recognition**: Analyzes 3-axis acceleration and gyroscope inputs to determine cattle behavior states in real time:
    *   `Standing` (Standard posture)
    *   `Grazing` (Head down, feeding posture)
    *   `Loose Ear` (Specific head movement/shaking indicators)
    *   `Abnormal Orientation` (Fallen/inverted tag alerts)
*   **⚠️ Environmental Hazard Warning**: Continuous tracking of ambient temperature and humidity alongside air quality/hazardous gas levels via an MQ135 sensor. Triggers critical warnings if gas levels exceed safe limits.
*   **☁️ Secure Cloud Telemetry**: Real-time bidirectional streaming of nodes' parameters to a Firebase Realtime Database with high-frequency reconnection safety bounds.
*   **📱 Cross-Platform Monitoring**: Beautiful interactive dashboard displaying all metrics, sensor orientation logs, contact flags, and instant notifications.
*   **🎨 Custom Ergonomic Casing**: Includes lightweight, fully-modeled protective casing designs to comfortably attach to the cattle neck collar/ear tag.

---

## 🔌 Hardware Configurations & Pin Mapping

The central hub of the Cattle WSN Node is the **ESP32 Dev Module**. Below is the physical pin interface layout:

| Sensor Module | Parameter Tracked | Interface / Protocol | ESP32 GPIO Pin |
| :--- | :--- | :--- | :--- |
| **DHT11** | Ambient Temperature & Humidity | Single-Wire Digital | `GPIO 5` |
| **MAX30102 / 30105** | Heart Rate, Body Temperature, Contact Status | I2C (SDA, SCL) | `SDA (GPIO 21)`, `SCL (GPIO 22)` |
| **MPU6050** | 6-DOF Acceleration, Gyroscope & Behavior | I2C (SDA, SCL) | `SDA (GPIO 21)`, `SCL (GPIO 22)` |
| **MQ135** | Dangerous/Combustible Gases | Analog Input | `GPIO 32` |

> [!NOTE]
> The ESP32 utilizes a unified hardware I2C bus operating at standard `400 kHz Fast Mode` to query both the MAX30102 and MPU6050 sensors simultaneously without address collision.

---

## 📂 Repository Directory Layout

```bash
📂 Cattle-Health-Monitoring-WSN-CHMS
├── 📂 3D Design            # 🛠️ FreeCAD (.FCStd) & Blender (.blend) enclosure models
├── 📂 Application          # 📱 Mobile dashboards (Flutter App & MIT App Inventor)
│   ├── 📂 cattle_health_monitor   # Flutter mobile application codebase
│   └── CHMS_APP.apk        # Precompiled ready-to-install Android Application
├── 📂 Arduino              # 🔌 Arduino IDE versions of master and communication firmware
│   ├── 📂 CHMS_Master_FW   # Monolithic ESP32 master node source (.ino)
│   └── 📂 ESP32-Firebase   # Firebase communication test files
├── 📂 Documentation        # 📑 Research, evaluations, presentations, and reports
│   ├── CHMS_Final_Report.pdf  # Comprehensive project thesis & findings
│   └── CHMS_Flowchart.png  # Visual flowchart of the firmware state machine
├── 📂 Hardware             # 📐 Board schematics, component orders, and circuit diagrams
│   └── Schematic_FYP_CHMS_2023-01-08.pdf # Complete system wiring schematic
└── 📂 Software             # 💻 PlatformIO environment for advanced C++ firmware compile
    └── 📂 Firmware         # PlatformIO modular source code configuration
```

---

## 🚀 Setup & Installation Guide

### 1. ESP32 Node Firmware (PlatformIO or Arduino IDE)
To build and flash the micro-controller firmware:

*   **PlatformIO Option (Recommended)**:
    1. Open VS Code and install the **PlatformIO IDE** extension.
    2. Open the directory `Software/Firmware/CHMS-Master-Firmware`.
    3. Modify wireless credentials in `src/main.cpp` (or `CHMS-Master-FW.ino`):
       ```cpp
       #define WIFI_SSID "YOUR_WIFI_NAME"
       #define WIFI_PASSWORD "YOUR_WIFI_PASSWORD"
       #define API_KEY "YOUR_FIREBASE_API_KEY"
       #define DATABASE_URL "YOUR_FIREBASE_RTDB_URL"
       ```
    4. Click **Build** and then **Upload** to flash the code onto your ESP32.

*   **Arduino IDE Option**:
    1. Install ESP32 board support via the Boards Manager.
    2. Install the necessary libraries:
       - `DHT sensor library` by Adafruit
       - `Adafruit MPU6050` & `Adafruit Unified Sensor`
       - `SparkFun MAX3010x Pulse and Proximity`
       - `Firebase ESP32 Client` by Mobizt
    3. Open `Arduino/CHMS-Master-FW/CHMS-Master-FW/CHMS-Master-FW.ino` and upload.

### 2. Companion Mobile App (Flutter)
The app displays real-time telemetry from Firebase:
1. Ensure you have the **Flutter SDK** installed.
2. Navigate to `Application/cattle_health_monitor`.
3. Open `lib/firebase_options.dart` and update the configurations to match your Firebase project details.
4. Run standard commands to get dependencies and start the app:
   ```bash
   flutter pub get
   flutter run
   ```
5. *(Optional)* For quick installation, download and install the pre-compiled `Application/CHMS_APP.apk` directly on any Android device.

### 3. Enclosure 3D Printing
1. Install **FreeCAD** or **Blender**.
2. Open `3D Design/CHMS_Body.FCStd` and `3D Design/CHMS_Body_LID.FCStd` to inspect the collar mounting shell.
3. Export files as `.STL` or `.3MF` for slicing, configure your DFM check, and print utilizing resilient filaments (e.g., PETG or ABS for outdoor durability).

---

## 📊 Development Roadmap & Milestones

*   [x] **Information Gathering**: Research paper reviews, WSN design templates, Firebase host setup.
*   [x] **Hardware Prototyping**: Component verification, schematic layout, breadboard bringing-up.
*   [x] **Firmware & Cloud Setup**: Modular unit testing, reliable RTDB sync loops, master calibration algorithms.
*   [x] **3D Modeling & Printing**: Collar tag physical housing modeling, manufacturing, assembly.
*   [x] **Mobile Dashboard**: Flutter UI design, real-time socket connections, custom alerts.
*   [x] **Deployment**: Field trials, sensor accuracy testing, project report compiling.

---

## 👥 Contributors & Academic Context
*   **Lead Developers**: Muhammad Aitesam & Team
*   **Project Context**: Final Year Project (FYP) for WSN Bio-Sensor Integration.
*   **Academic Supervision**: Dr. Iqbal (Advisory on Cattle Bio-Sensor Network Design).

---
*Developed as a highly-available, low-cost bio-telemetry WSN architecture to safeguard livestock health globally.* 🐄
