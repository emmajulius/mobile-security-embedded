from flask import Flask, jsonify, request
from flask_cors import CORS
import serial
import threading
import time
import requests

app = Flask(__name__)
CORS(app)  # Enable CORS for all routes

sensor_data = {"pir": 0, "vib": 0, "ir": 0, "alarm": 0}
event_log = []

# Serial connection to ATmega (for PC dashboard/testing only — optional)
try:
    ser = serial.Serial('COM3', 9600, timeout=1)
except Exception as e:
    print("Serial error:", e)
    ser = None

# Read from ATmega if connected (PC use only)
def read_serial():
    global sensor_data
    while True:
        if not ser:
            time.sleep(1)  # Avoid busy loop if no serial connection
            continue
        try:
            line = ser.readline().decode().strip()
            if "PIR" in line:
                parts = line.split(',')
                for part in parts:
                    key, val = part.split(':')
                    val = int(val)
                    key = key.lower()
                    sensor_data[key] = val

                    if val:
                        event_log.append({
                            "sensor": key.upper(),
                            "value": val,
                            "time": time.strftime("%H:%M:%S")
                        })
        except Exception as e:
            print("Serial read error:", e)

# API: Get sensor data (Flutter app polls this)
@app.route('/data')
def data():
    return jsonify(sensor_data)

# API: Toggle alarm — ESP8266 listens for this to control hardware
@app.route('/toggle_alarm', methods=['POST'])
def toggle_alarm():
    state = request.json.get('state', 0)
    sensor_data['alarm'] = state
    try:
        esp_ip = "192.168.47.145"  # ESP8266 IP Address
        response = requests.get(f'http://{esp_ip}/set_alarm?state={state}')
        print(f"Sent alarm command to ESP8266: {response.text}")
    except Exception as e:
        print("Failed to send alarm command to ESP8266:", e)
    return jsonify(success=True)

# API: Get latest 20 event logs
@app.route('/events')
def events():
    return jsonify(event_log[-20:])

# API: Update sensor data from ESP8266
@app.route('/update')
def update_from_esp():
    pir = request.args.get('PIR', default=0, type=int)
    vib = request.args.get('VIB', default=0, type=int)
    ir  = request.args.get('IR', default=0, type=int)

    sensor_data['pir'] = pir
    sensor_data['vib'] = vib
    sensor_data['ir']  = ir

    if pir or vib or ir:
        if pir:
            event_log.append({"sensor": "PIR", "value": pir, "time": time.strftime("%H:%M:%S")})
        if vib:
            event_log.append({"sensor": "VIB", "value": vib, "time": time.strftime("%H:%M:%S")})
        if ir:
            event_log.append({"sensor": "IR",  "value": ir,  "time": time.strftime("%H:%M:%S")})

    return jsonify(success=True)

if __name__ == '__main__':
    threading.Thread(target=read_serial, daemon=True).start()  # Optional
    app.run(debug=True, host="0.0.0.0", port=5000)
