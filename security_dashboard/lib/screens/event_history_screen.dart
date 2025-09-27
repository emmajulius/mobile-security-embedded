import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_service.dart';

class EventHistoryScreen extends StatefulWidget {
  @override
  _EventHistoryScreenState createState() => _EventHistoryScreenState();
}

class _EventHistoryScreenState extends State<EventHistoryScreen> {
  List<dynamic> events = [];
  List<FlSpot> spots = [];

  @override
  void initState() {
    super.initState();
    fetchEvents();
  }

  void fetchEvents() async {
    try {
      final logs = await ApiService.fetchEventLogs();
      setState(() {
        events = logs;
        spots = convertEventsToSpots(events);
      });
    } catch (e) {
      print(e);
    }
  }

  // Convert "HH:mm:ss" string to seconds from start of day
  int timeToSeconds(String timeStr) {
    final parts = timeStr.split(':');
    final h = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    final s = int.parse(parts[2]);
    return h * 3600 + m * 60 + s;
  }

  // Convert event list to FlSpot list for the chart
  List<FlSpot> convertEventsToSpots(List<dynamic> events) {
    // Sort events by time ascending
    List<dynamic> sorted = List.from(events);
    sorted.sort((a, b) => timeToSeconds(a['time']).compareTo(timeToSeconds(b['time'])));

    return sorted.map((event) {
      final x = timeToSeconds(event['time']).toDouble();
      final y = (event['value'] as num).toDouble();
      return FlSpot(x, y);
    }).toList();
  }

  // Format seconds back to HH:mm for bottom axis labels
  String formatSeconds(double seconds) {
    final int sec = seconds.toInt();
    final h = sec ~/ 3600;
    final m = (sec % 3600) ~/ 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Event History')),
      body: Column(
        children: [
          Container(
            height: 250,
            padding: EdgeInsets.all(12),
            child: spots.isEmpty
                ? Center(child: Text("No data to display"))
                : LineChart(
                    LineChartData(
                      minX: spots.first.x,
                      maxX: spots.last.x,
                      minY: 0,
                      maxY: 1.5, // Assuming max sensor value ~1, adjust if needed
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          barWidth: 3,
                          colors: [Colors.blue],
                          dotData: FlDotData(show: true),
                        ),
                      ],
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: (spots.last.x - spots.first.x) / 5,
                            getTitlesWidget: (value, meta) {
                              return Text(formatSeconds(value), style: TextStyle(fontSize: 10));
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              return Text(value.toInt().toString(), style: TextStyle(fontSize: 12));
                            },
                          ),
                        ),
                        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: FlGridData(show: true),
                      borderData: FlBorderData(show: true),
                    ),
                  ),
          ),
          Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[events.length - index - 1];
                return ListTile(
                  leading: Icon(Icons.event),
                  title: Text('${event['sensor']} activated'),
                  subtitle: Text(event['time']),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
