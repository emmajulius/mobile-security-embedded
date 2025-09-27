import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/sensor_chart.dart';
import 'package:fl_chart/fl_chart.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic> sensorData = {
    'pir': 0,
    'vib': 0,
    'ir': 0,
  };

  List<FlSpot> pirSpots = [];
  List<FlSpot> vibSpots = [];
  List<FlSpot> irSpots = [];

  int timeIndex = 0;
  Timer? dataTimer;

  @override
  void initState() {
    super.initState();
    fetchData();
    dataTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      fetchData();
    });
  }

  @override
  void dispose() {
    dataTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchData() async {
    try {
      final data = await ApiService.fetchSensorData();
      setState(() {
        sensorData = data;

        const maxPoints = 30;
        if (pirSpots.length >= maxPoints) pirSpots.removeAt(0);
        if (vibSpots.length >= maxPoints) vibSpots.removeAt(0);
        if (irSpots.length >= maxPoints) irSpots.removeAt(0);

        pirSpots.add(FlSpot(timeIndex.toDouble(), (data['pir'] ?? 0).toDouble()));
        vibSpots.add(FlSpot(timeIndex.toDouble(), (data['vib'] ?? 0).toDouble()));
        irSpots.add(FlSpot(timeIndex.toDouble(), (data['ir'] ?? 0).toDouble()));

        timeIndex++;
      });
    } catch (e) {
      print('Failed to fetch data: $e');
    }
  }

  Future<void> toggleAlarm(bool turnOn) async {
    try {
      await ApiService.toggleAlarm(turnOn ? 1 : 0);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Alarm ${turnOn ? 'ON' : 'OFF'}')),
      );
    } catch (e) {
      print('Failed to toggle alarm: $e');
    }
  }

  String getSensorValue(String key) {
    final value = sensorData[key];
    return value != null ? value.toString() : 'N/A';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: const Text('Smart Security Dashboard'),
          backgroundColor: Colors.teal,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: fetchData,
            )
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sensor status cards
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sensorCard('PIR Sensor', getSensorValue('pir'), Icons.sensors, Colors.orange),
                  const SizedBox(width: 10),
                  _sensorCard('Vibration Sensor', getSensorValue('vib'), Icons.vibration, Colors.blue),
                  const SizedBox(width: 10),
                  _sensorCard('IR Sensor', getSensorValue('ir'), Icons.sensor_door, Colors.purple),
                ],
              ),

              const SizedBox(height: 20),

              // Alarm toggle buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.alarm_on),
                    label: const Text('Turn ON Alarm'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                    onPressed: () => toggleAlarm(true),
                  ),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.alarm_off),
                    label: const Text('Turn OFF Alarm'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    onPressed: () => toggleAlarm(false),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              const Text(
                'Live Sensor Data Chart',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.teal),
              ),

              const SizedBox(height: 10),

              SizedBox(
                height: 320, // Increased from 300 to avoid overflow
                child: SensorChart(
                  pirData: pirSpots,
                  vibData: vibSpots,
                  irData: irSpots,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sensorCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          child: Column(
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 10),
              Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Text(value,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}