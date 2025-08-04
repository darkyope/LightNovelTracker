import 'package:flutter/material.dart';
import 'package:light_novel_tracker/screens/release_detail.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/release.dart'; // Make sure this path matches your project structure

class CalendarView extends StatefulWidget {
  @override
  _CalendarViewState createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  List<Release> _selectedEvents = [];
  List<Release> _allReleases = [];

  Map<DateTime, List<Release>> _events = {};

  @override
  void initState() {
    super.initState();
    loadReleaseData();
  }

  Future<void> loadReleaseData() async {
    final String jsonString = await rootBundle.loadString(
      'assets/data/releases.json',
    );
    final List<dynamic> jsonData = json.decode(jsonString);
    final List<Release> releases = jsonData
        .map((item) => Release.fromJson(item))
        .toList();

    setState(() {
      _allReleases = releases;
      _events = {};
      for (var release in releases) {
        final date = normalizeDate(release.releaseDate);
        _events.putIfAbsent(date, () => []).add(release);
      }
      _selectedEvents = _events[normalizeDate(_focusedDay)] ?? [];
    });
  }

  DateTime normalizeDate(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Release Calendar')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TableCalendar<Release>(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                  _selectedEvents = _events[normalizeDate(selectedDay)] ?? [];
                });
              },
              eventLoader: (day) => _events[normalizeDate(day)] ?? [],
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: Colors.indigo,
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: Colors.deepPurple,
                  shape: BoxShape.circle,
                ),
                markerDecoration: BoxDecoration(
                  color: Colors.blueAccent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Releases on ${_selectedDay?.year}-${_selectedDay?.month.toString().padLeft(2, '0')}-${_selectedDay?.day.toString().padLeft(2, '0')}',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Expanded(
              child: _selectedEvents.isEmpty
                  ? Center(child: Text('No releases on this day'))
                  : Scrollbar(
                child: ListView.builder(
                  itemCount: _selectedEvents.length,
                  itemBuilder: (context, index) {
                    final release = _selectedEvents[index];
                    return Card(
                      margin: EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        leading: Image.network(
                          release.coverUrl,
                          width: 50,
                          height: 70,
                          fit: BoxFit.cover,
                        ),
                        title: Text(release.title),
                        subtitle: Text(
                          '${release.releaseDate.year}-${release.releaseDate.month.toString().padLeft(2, '0')}-${release.releaseDate.day.toString().padLeft(2, '0')}',
                        ),
                        trailing: Icon(
                          release.isRead
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: release.isRead ? Colors.green : Colors.grey,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ReleaseDetailPage(release: release),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
