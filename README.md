# Enhanced Security System

A complete **IoT-based enhanced security system** using embedded hardware, a Flask backend, and a Flutter dashboard. The system monitors PIR, vibration, and IR sensors, triggers alarms, logs events, and allows remote monitoring and control via a mobile app.

---

## Features

- **Real-time sensor monitoring**: PIR, vibration, and IR sensors
- **Alarm control**: Buzzer and LEDs for local alerts, remote ON/OFF via Flutter app
- **Event logging**: Records sensor triggers for review
- **Live dashboard**: Flutter app shows sensor values and real-time charts
- **Remote control**: Toggle alarm from the app
- **ESP8266 Wi-Fi bridge**: Connects ATmega sensors to Flask backend

---

## Hardware Components

- ATmega328 / Arduino Uno
- ESP8266 (Wi-Fi module)
- PIR motion sensor
- Vibration sensor
- Optional IR sensor
- Buzzer
- LEDs (Red & Green)
- I2C LCD (16x2)

---

## Software Components

- **Flutter**: Frontend dashboard
- **Flask (Python)**: Backend API + event logging
- **ESP8266 firmware**: Wi-Fi bridge + alarm endpoint
- **Arduino firmware**: Sensor reading + local alarms

---

## Project Structure

project-root/
│
├── flutter_app/ # Flutter frontend
├── flask_backend/ # Flask backend
│ ├── app.py
│ ├── requirements.txt
│ └── ...
├── esp8266/ # ESP8266 firmware
│ └── esp8266_main.ino
├── arduino/ # ATmega firmware
│ └── atmega_main.ino
└── .gitignore
└── README.md

yaml
Copy code

---

## Setup

### 1. Backend (Flask)
```bash
cd flask_backend
python -m venv venv
source venv/bin/activate  # Linux/macOS
venv\Scripts\activate     # Windows
pip install -r requirements.txt
python app.py
2. ESP8266
Update Wi-Fi credentials and Flask server IP.

Upload esp8266_main.ino via Arduino IDE.

3. Arduino / ATmega
Connect sensors, LEDs, buzzer, and LCD.

Upload atmega_main.ino.

4. Flutter App
bash
Copy code
cd flutter_app
flutter pub get
flutter run
Usage
Launch the Flask server.

Connect ESP8266 to Wi-Fi.

Run Flutter dashboard on a mobile device or emulator.

Monitor sensors in real-time and toggle alarms remotely.