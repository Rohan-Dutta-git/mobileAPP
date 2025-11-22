
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'attendance_model.dart';

class AttendanceCalendarPage extends StatefulWidget {
  const AttendanceCalendarPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _AttendanceCalendarPageState createState() => _AttendanceCalendarPageState();
}

class _AttendanceCalendarPageState extends State<AttendanceCalendarPage> {
  late final Box<Attendance> attendanceBox;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  late Map<DateTime, List<Attendance>> _events;

  @override
  void initState() {
    super.initState();
    attendanceBox = Hive.box<Attendance>('attendance');
    _loadAttendanceData();
    _selectedDay = _focusedDay;
    attendanceBox.listenable().addListener(_onHiveBoxChanged);
  }

  @override
  void dispose() {
    attendanceBox.listenable().removeListener(_onHiveBoxChanged);
    super.dispose();
  }

  void _onHiveBoxChanged() {
    if (mounted) {
      _loadAttendanceData();
    }
  }

  void _loadAttendanceData() {
    final Map<DateTime, List<Attendance>> events = {};
    for (var attendance in attendanceBox.values) {
      final date = DateTime.utc(attendance.date.year, attendance.date.month, attendance.date.day);
      if (events[date] == null) {
        events[date] = [];
      }
      events[date]!.add(attendance);
    }
    setState(() {
      _events = events;
    });
  }

  List<Attendance> _getEventsForDay(DateTime day) {
    return _events[DateTime.utc(day.year, day.month, day.day)] ?? [];
  }

  void _showAttendanceDetails(BuildContext context, DateTime day) {
    final events = _getEventsForDay(day);
    if (events.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No attendance recorded for ${DateFormat.yMMMd().format(day)}'),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    int presentCount = events.where((e) => e.isPresent).length;
    int absentCount = events.length - presentCount;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Attendance for ${DateFormat.yMMMd().format(day)}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Text('Present: $presentCount classes', style: TextStyle(color: Colors.green.shade700, fontSize: 16, fontWeight: FontWeight.bold)),
                Text('Absent: $absentCount classes', style: TextStyle(color: Colors.red.shade700, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    child: const Text('Close'),
                    onPressed: () => Navigator.pop(context),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLegend() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildLegendItem(Colors.green, 'Present'),
          _buildLegendItem(Colors.red, 'Absent'),
          _buildLegendItem(Colors.orange, 'Mixed'),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(text),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Calendar'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildLegend(),
            Card(
              margin: const EdgeInsets.all(8.0),
              elevation: 4.0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: TableCalendar<Attendance>(
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: TextStyle(fontSize: 18.0),
                ),
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                eventLoader: _getEventsForDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  if (!isSameDay(_selectedDay, selectedDay)) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                     _showAttendanceDetails(context, selectedDay);
                  }
                },
                onFormatChanged: (format) {
                  if (_calendarFormat != format) {
                    setState(() {
                      _calendarFormat = format;
                    });
                  }
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (context, day, focusedDay) {
                    final events = _getEventsForDay(day);
                    if (events.isNotEmpty) {
                      bool hasPresent = events.any((e) => e.isPresent);
                      bool hasAbsent = events.any((e) => !e.isPresent);
                      Color cellColor;
                      if (hasPresent && hasAbsent) {
                        cellColor = Colors.orange;
                      } else if (hasPresent) {
                        cellColor = Colors.green;
                      } else {
                        cellColor = Colors.red;
                      }
                      return Container(
                        margin: const EdgeInsets.all(4.0),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          // ignore: deprecated_member_use
                          color: cellColor.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Text(
                          '${day.day}',
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    }
                    return null;
                  },
                ),
                calendarStyle: CalendarStyle(
                   todayDecoration: BoxDecoration(
                      // ignore: deprecated_member_use
                      color: Colors.indigo.withOpacity(0.6),
                      shape: BoxShape.circle,
                   ),
                   selectedDecoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      shape: BoxShape.circle,
                   ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
