import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://192.168.47.191:5000';

  static Future<Map<String, dynamic>> fetchSensorData() async {
    final response = await http.get(Uri.parse('$baseUrl/data'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to fetch sensor data');
    }
  }

  static Future<List<dynamic>> fetchEventLogs() async {
    final response = await http.get(Uri.parse('$baseUrl/events'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to fetch event logs');
    }
  }

  static Future<void> toggleAlarm(int state) async {
    final response = await http.post(
      Uri.parse('$baseUrl/toggle_alarm'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'state': state}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to toggle alarm');
    }
  }
}
