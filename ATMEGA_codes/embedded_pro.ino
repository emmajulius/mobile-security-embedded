#include <Wire.h>
#include <LiquidCrystal_I2C.h>

// Sensor Pins
const int pirPin = 4;
const int vibPin = 5;

// Actuator Pins
const int buzzerPin   = 8;
const int redLedPin   = A0;
const int greenLedPin = A2;

// LCD
LiquidCrystal_I2C lcd(0x27, 16, 2);

// Remote alarm state from ESP
int remoteAlarmState = 0;

void setup() {
  Serial.begin(9600);

  pinMode(pirPin, INPUT);
  pinMode(vibPin, INPUT);

  pinMode(buzzerPin, OUTPUT);
  pinMode(redLedPin, OUTPUT);
  pinMode(greenLedPin, OUTPUT);

  lcd.init();
  lcd.backlight();
  lcd.setCursor(0, 0);
  lcd.print("System Ready");
  delay(2000);
  lcd.clear();
}

void loop() {
  // Check for incoming alarm command
  if (Serial.available()) {
    String command = Serial.readStringUntil('\n');
    command.trim();
    if (command.startsWith("ALARM:")) {
      remoteAlarmState = command.substring(6).toInt();
      Serial.println("Received ALARM: " + String(remoteAlarmState));
    }
  }

  // Read sensors
  int pir = digitalRead(pirPin);
  int vib = digitalRead(vibPin);
  int ir  = 0; // Always zero

  // Show sensor values (top row)
  lcd.setCursor(0, 0);
  lcd.print("P:");  lcd.print(pir);
  lcd.print(" V:"); lcd.print(vib);
  lcd.print(" I:"); lcd.print(ir);

  // If intruder detected or remote alarm ON
  if (pir || vib || remoteAlarmState) {
    digitalWrite(buzzerPin, HIGH);
    digitalWrite(redLedPin, HIGH);
    digitalWrite(greenLedPin, LOW);

    // Toggle between ALERT and MESSAGE SENT continuously
    static bool toggle = false;
    lcd.setCursor(0, 1);
    if (toggle) {
      lcd.print("ALERT: Intrusion! ");
    } else {
      lcd.print("Message Sent      ");
    }
    toggle = !toggle;

  } else {
    digitalWrite(buzzerPin, LOW);
    digitalWrite(redLedPin, LOW);
    digitalWrite(greenLedPin, HIGH);

    lcd.setCursor(0, 1);
    lcd.print("Status: Secure    ");
  }

  // Send data to ESP8266
  String data = "PIR=" + String(pir) + "&VIB=" + String(vib) + "&IR=0\n";
  Serial.print(data);

  delay(1000); // Wait 1 sec before next loop
}
