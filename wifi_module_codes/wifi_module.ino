#include <ESP8266WiFi.h>
#include <ESP8266WebServer.h>
#include <SoftwareSerial.h>

// WiFi credentials
const char* ssid     = "Mnyama";
const char* password = "12121213";

// WiFi client and server
WiFiClient client;
ESP8266WebServer server(80);  // HTTP server on port 80

// Communication with ATmega
SoftwareSerial atmegaSerial(12, 14); // GPIO12 = RX, GPIO14 = TX

bool serverReady = false;

void setup() {
  Serial.begin(9600);
  atmegaSerial.begin(9600);

  // Connect to Wi-Fi
  WiFi.begin(ssid, password);
  Serial.print("Connecting WiFi...");
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("\n WiFi Connected.");
  Serial.print(" IP Address: ");
  Serial.println(WiFi.localIP());

  // Test connection to server
  Serial.println(" Testing connection to server...");
  if (client.connect("10.129.77.191", 5000)) {
    Serial.println(" Successfully connected to server.");
    serverReady = true;
    client.stop();
  } else {
    Serial.println(" Server not reachable.");
    serverReady = false;
  }
  Serial.println("----------------------------------");

  // Define /set_alarm endpoint
  server.on("/set_alarm", []() {
    if (server.hasArg("state")) {
      String state = server.arg("state");
      Serial.println(" Received alarm command: " + state);
      atmegaSerial.print("ALARM:" + state + "\n");
      server.send(200, "text/plain", "Alarm command sent: " + state);
    } else {
      server.send(400, "text/plain", "Missing 'state' parameter");
    }
  });

  server.begin();
  Serial.println(" HTTP server started.");
}

void loop() {
  server.handleClient();

  if (!serverReady) return;

  // Relay data from ATmega to server
  if (atmegaSerial.available()) {
    String data = atmegaSerial.readStringUntil('\n');
    data.trim();
    if (data.length() > 0) {
      Serial.println(" Raw data from ATmega: " + data);
      sendDataToServer(data);
    }
  }
}

void sendDataToServer(const String& rawData) {
  Serial.println(" Preparing to send clean data to server...");

  if (client.connect("10.129.77.191", 5000)) {
    Serial.println(" Connected to server!");

    // Parse and filter the incoming raw data
    String cleanQuery = "";
    int startIdx = 0;
    while (startIdx < rawData.length()) {
      int endIdx = rawData.indexOf('&', startIdx);
      if (endIdx == -1) endIdx = rawData.length();

      String pair = rawData.substring(startIdx, endIdx);
      if (pair.startsWith("PIR=") || pair.startsWith("VIB=") || pair.startsWith("IR=")) {
        if (cleanQuery.length() > 0) cleanQuery += "&";
        cleanQuery += pair;
      } else {
        Serial.println(" Discarded unknown pair: " + pair);
      }

      startIdx = endIdx + 1;
    }

    // Send only if valid data found
    if (cleanQuery.length() > 0) {
      String request = "GET /update?" + cleanQuery + " HTTP/1.1\r\n" +
                       "Host: 10.129.77.191\r\n" +
                       "Connection: close\r\n\r\n";

      client.print(request);
      Serial.println(" Sent clean request:");
      Serial.println(request);

      while (client.connected() || client.available()) {
        if (client.available()) {
          String response = client.readStringUntil('\n');
          Serial.println(" Response: " + response);
        }
      }
    } else {
      Serial.println(" No valid sensor data to send.");
    }

    Serial.println("----------------------------------");
    client.stop();
    Serial.println(" Disconnected from server.");
  } else {
    Serial.println(" Failed to connect to server.");
  }
}
