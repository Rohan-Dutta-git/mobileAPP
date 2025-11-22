
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:myapp/subject_model.dart';
import 'package:myapp/attendance_model.dart';
import 'package:intl/intl.dart';
import 'package:myapp/attendance_calendar_page.dart';
import 'package:myapp/notification_service.dart';
import 'package:myapp/settings_page.dart';
import 'package:myapp/theme_provider.dart';
import 'package:provider/provider.dart';

void main() {
  // Run the app immediately and handle initialization concurrently.
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

// A dedicated widget to handle the app's initialization process.
class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  _AppInitializerState createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  // A future that represents the completion of all initialization tasks.
  late final Future<void> _initialization;

  @override
  void initState() {
    super.initState();
    // Start the initialization when this widget is first created.
    _initialization = _initializeApp();
  }

  // This method contains all the async startup logic.
  Future<void> _initializeApp() async {
    // WidgetsFlutterBinding.ensureInitialized() is needed before using plugins.
    WidgetsFlutterBinding.ensureInitialized();
    // Initialize Hive and open boxes.
    await Hive.initFlutter();
    Hive.registerAdapter(SubjectAdapter());
    Hive.registerAdapter(AttendanceAdapter());
    await Hive.openBox<Subject>('subjects');
    await Hive.openBox<Attendance>('attendance');
    // Initialize the notification service.
    await NotificationService().init();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initialization,
      builder: (context, snapshot) {
        // While initialization is running, show a loading screen.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingScreen();
        }

        // If an error occurs during initialization, show an error screen.
        if (snapshot.hasError) {
          return ErrorScreen(error: snapshot.error);
        }

        // Once initialization is complete, show the main application.
        return const MainScreen();
      },
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const MaterialColor primarySeedColor = Colors.deepPurple;
    final TextTheme appTextTheme = TextTheme(
      displayLarge: GoogleFonts.oswald(fontSize: 57, fontWeight: FontWeight.bold),
      titleLarge: GoogleFonts.roboto(fontSize: 22, fontWeight: FontWeight.w500),
      bodyMedium: GoogleFonts.openSans(fontSize: 14),
    );

    final ThemeData lightTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primarySeedColor,
        brightness: Brightness.light,
      ),
      textTheme: appTextTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: primarySeedColor,
        foregroundColor: Colors.white,
        titleTextStyle: GoogleFonts.oswald(fontSize: 24, fontWeight: FontWeight.bold),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: primarySeedColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),
    );

    final ThemeData darkTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primarySeedColor,
        brightness: Brightness.dark,
      ),
      textTheme: appTextTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.grey[900],
        foregroundColor: Colors.white,
        titleTextStyle: GoogleFonts.oswald(fontSize: 24, fontWeight: FontWeight.bold),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.black,
          backgroundColor: primarySeedColor.shade200,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),
    );
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Subject Manager',
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: themeProvider.themeMode,
          debugShowCheckedModeBanner: false,
          home: const AppInitializer(),
        );
      },
    );
  }
}

// A simple loading screen to provide immediate user feedback.
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text('Loading your data...'),
          ],
        ),
      ),
    );
  }
}

// A screen to display if a startup error occurs.
class ErrorScreen extends StatelessWidget {
  final Object? error;
  const ErrorScreen({super.key, this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error, size: 50),
              const SizedBox(height: 20),
              const Text(
                'An error occurred during startup.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                error.toString(),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final List<Widget> _screens = [const SubjectScreen(), const DashboardScreen(), const AttendanceCalendarPage(), const SettingsPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.subject),
            label: 'Subjects',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class SubjectScreen extends StatefulWidget {
  const SubjectScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SubjectScreenState createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {
  final _subjectNameController = TextEditingController();
  final List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final List<bool> _selectedDays = List.generate(7, (index) => false);
  final Map<String, List<TimeOfDay>> _dayTimes = {};
  late Box<Subject> _subjectBox;
  late Box<Attendance> _attendanceBox;
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _subjectBox = Hive.box<Subject>('subjects');
    _attendanceBox = Hive.box<Attendance>('attendance');
  }

  Future<void> _selectTime(BuildContext context, String day, bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        if (_dayTimes[day] == null) {
          _dayTimes[day] = [TimeOfDay.now(), TimeOfDay.now()];
        }
        _dayTimes[day]![isStartTime ? 0 : 1] = picked;
      });
    }
  }

  void _saveSubject() async {
    final subjectName = _subjectNameController.text;
    if (subjectName.isEmpty) {
      return;
    }
    final selectedDays = <String>[];
    for (int i = 0; i < _selectedDays.length; i++) {
      if (_selectedDays[i]) {
        selectedDays.add(_days[i]);
      }
    }

    final times = <String, List<String>>{};
    for (var day in selectedDays) {
      if (_dayTimes[day] != null) {
        times[day] = [_dayTimes[day]![0].format(context), _dayTimes[day]![1].format(context)];
      } else {
        times[day] = [TimeOfDay.now().format(context), TimeOfDay.now().format(context)];
      }
    }

    final subject = Subject()
      ..name = subjectName
      ..days = selectedDays
      ..times = times;
    await _subjectBox.add(subject);

    await _notificationService.scheduleNotificationsForSubject(subject);

    _subjectNameController.clear();
    setState(() {
      for (int i = 0; i < _selectedDays.length; i++) {
        _selectedDays[i] = false;
      }
      _dayTimes.clear();
    });
  }

  void _deleteSubject(int index) async {
    final subject = _subjectBox.getAt(index);
    if (subject != null) {
      await _notificationService.cancelNotificationsForSubject(subject);
      final subjectName = subject.name;
      final attendanceKeysToDelete = _attendanceBox.keys.where((key) {
        final attendance = _attendanceBox.get(key);
        return attendance != null && attendance.subjectName == subjectName;
      }).toList();

      if (attendanceKeysToDelete.isNotEmpty) {
        await _attendanceBox.deleteAll(attendanceKeysToDelete);
      }

      await _subjectBox.deleteAt(index);

      if (_subjectBox.isEmpty) {
        await _attendanceBox.clear();
      }
    }
  }

  void _editSubject(int index) {
    final subject = _subjectBox.getAt(index);
    if (subject == null) return;

    _subjectNameController.text = subject.name;
    for (int i = 0; i < _days.length; i++) {
      _selectedDays[i] = subject.days.contains(_days[i]);
    }
    _dayTimes.clear();
    if (subject.times != null) {
      subject.times!.forEach((day, times) {
        final timeFormat = DateFormat.jm();
        // Sanitize the time strings before parsing to remove the narrow no-break space.
        final sanitizedStartTime = times[0].replaceAll(' ', ' ');
        final sanitizedEndTime = times[1].replaceAll(' ', ' ');

        _dayTimes[day] = [
          TimeOfDay.fromDateTime(timeFormat.parse(sanitizedStartTime)),
          TimeOfDay.fromDateTime(timeFormat.parse(sanitizedEndTime))
        ];
      });
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Subject'),
          content: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _subjectNameController,
                      decoration: const InputDecoration(labelText: 'Subject Name'),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8.0,
                      children: List.generate(_days.length, (index) {
                        return FilterChip(
                          label: Text(_days[index]),
                          selected: _selectedDays[index],
                          onSelected: (selected) {
                            setState(() {
                              _selectedDays[index] = selected;
                              if (!selected) {
                                _dayTimes.remove(_days[index]);
                              }
                            });
                          },
                        );
                      }),
                    ),
                    ..._days.where((day) => _selectedDays[_days.indexOf(day)]).map((day) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(day, style: const TextStyle(fontWeight: FontWeight.bold)),
                          Row(
                            children: [
                              Expanded(
                                child: Text('Start: ${_dayTimes[day]?[0].format(context) ?? 'Not set'}'),
                              ),
                              TextButton(
                                child: const Text('Select'),
                                onPressed: () async {
                                  final TimeOfDay? picked = await showTimePicker(
                                    context: context,
                                    initialTime: _dayTimes[day]?[0] ?? TimeOfDay.now(),
                                  );
                                  if (picked != null) {
                                    setState(() {
                                      if (_dayTimes[day] == null) {
                                        _dayTimes[day] = [picked, TimeOfDay.now()];
                                      } else {
                                        _dayTimes[day]![0] = picked;
                                      }
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Text('End: ${_dayTimes[day]?[1].format(context) ?? 'Not set'}'),
                              ),
                              TextButton(
                                child: const Text('Select'),
                                onPressed: () async {
                                  final TimeOfDay? picked = await showTimePicker(
                                    context: context,
                                    initialTime: _dayTimes[day]?[1] ?? TimeOfDay.now(),
                                  );
                                  if (picked != null) {
                                    setState(() {
                                      if (_dayTimes[day] == null) {
                                        _dayTimes[day] = [TimeOfDay.now(), picked];
                                      } else {
                                        _dayTimes[day]![1] = picked;
                                      }
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      );
                    }),
                  ],
                );
              },
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                final newName = _subjectNameController.text;
                if (newName.isEmpty) return;

                final newSelectedDays = <String>[];
                for (int i = 0; i < _selectedDays.length; i++) {
                  if (_selectedDays[i]) {
                    newSelectedDays.add(_days[i]);
                  }
                }

                final newTimes = <String, List<String>>{};
                for (var day in newSelectedDays) {
                  if (_dayTimes[day] != null) {
                    newTimes[day] = [_dayTimes[day]![0].format(context), _dayTimes[day]![1].format(context)];
                  }
                }

                await _notificationService.cancelNotificationsForSubject(subject);
                subject.name = newName;
                subject.days = newSelectedDays;
                subject.times = newTimes;
                await subject.save();
                await _notificationService.scheduleNotificationsForSubject(subject);

                // ignore: use_build_context_synchronously
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _subjectNameController,
              decoration: const InputDecoration(
                labelText: 'Subject Name',
              ),
            ),
            const SizedBox(height: 16.0),
            Wrap(
              spacing: 8.0,
              children: List.generate(_days.length, (index) {
                return FilterChip(
                  label: Text(_days[index]),
                  selected: _selectedDays[index],
                  onSelected: (selected) {
                    setState(() {
                      _selectedDays[index] = selected;
                      if (!selected) {
                        _dayTimes.remove(_days[index]);
                      }
                    });
                  },
                );
              }),
            ),
            ..._days.where((day) => _selectedDays[_days.indexOf(day)]).map((day) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(day, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Start: ${_dayTimes[day]?[0].format(context) ?? 'Not set'}'),
                      ),
                      TextButton(
                        child: const Text('Select'),
                        onPressed: () => _selectTime(context, day, true),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text('End: ${_dayTimes[day]?[1].format(context) ?? 'Not set'}'),
                      ),
                      TextButton(
                        child: const Text('Select'),
                        onPressed: () => _selectTime(context, day, false),
                      ),
                    ],
                  ),
                ],
              );
            }),
            const SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _saveSubject,
              child: const Text('Save Subject'),
            ),
            const SizedBox(height: 16.0),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: _subjectBox.listenable(),
                builder: (context, Box<Subject> box, _) {
                  if (box.values.isEmpty) {
                    return const Center(
                      child: Text('No subjects saved yet.'),
                    );
                  }
                  return ListView.builder(
                    itemCount: box.length,
                    itemBuilder: (context, index) {
                      final subject = box.getAt(index);
                      return Card(
                        child: ListTile(
                          title: Text(subject!.name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(subject.days.join(', ')),
                              if (subject.times != null)
                                ...subject.times!.entries.map((entry) {
                                  return Text('${entry.key}: ${entry.value[0]} - ${entry.value[1]}');
                                }),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(icon: const Icon(Icons.edit), onPressed: () => _editSubject(index)),
                              IconButton(icon: const Icon(Icons.delete), onPressed: () => _deleteSubject(index)),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Box<Subject> _subjectBox;
  late Box<Attendance> _attendanceBox;

  @override
  void initState() {
    super.initState();
    _subjectBox = Hive.box<Subject>('subjects');
    _attendanceBox = Hive.box<Attendance>('attendance');
  }

  void _markAttendance(Subject subject, bool isPresent, DateTime date) {
    final attendance = Attendance()
      ..subjectName = subject.name
      ..date = date
      ..isPresent = isPresent;
    _attendanceBox.add(attendance);
  }

  double _calculateTotalAttendancePercentage() {
    if (_subjectBox.isEmpty || _attendanceBox.isEmpty) {
      return 0.0;
    }
    final presentCount = _attendanceBox.values.where((a) => a.isPresent).length;
    return (presentCount / _attendanceBox.length) * 100;
  }

  double _calculateSubjectAttendancePercentage(String subjectName) {
    final subjectAttendance = _attendanceBox.values.where((a) => a.subjectName == subjectName);
    if (subjectAttendance.isEmpty) {
      return 0.0;
    }
    final presentCount = subjectAttendance.where((a) => a.isPresent).length;
    return (presentCount / subjectAttendance.length) * 100;
  }

  String _getFormattedDate(DateTime date) {
    return DateFormat.yMMMEd().format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      body: ValueListenableBuilder(
        valueListenable: _subjectBox.listenable(),
        builder: (context, Box<Subject> subjectBox, _) {
          return ValueListenableBuilder(
            valueListenable: _attendanceBox.listenable(),
            builder: (context, Box<Attendance> attendanceBox, _) {
              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        'Total Attendance: ${_calculateTotalAttendancePercentage().toStringAsFixed(2)}%',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 16.0),
                      if (subjectBox.values.isEmpty)
                        const Center(
                          child: Text('No subjects available. Please add subjects first.'),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: subjectBox.length,
                          itemBuilder: (context, index) {
                            final subject = subjectBox.getAt(index);
                            final today = DateTime.now();
                            final tomorrow = today.add(const Duration(days: 1));
                            final todayDay = DateFormat.E().format(today);
                            final tomorrowDay = DateFormat.E().format(tomorrow);

                            bool isTodayClass = subject!.days.contains(todayDay);
                            bool isTomorrowClass = subject.days.contains(tomorrowDay);
                            bool canMarkToday = isTodayClass && !attendanceBox.values.any((a) => a.subjectName == subject.name && a.date.day == today.day && a.date.month == today.month && a.date.year == today.year);
                            bool canMarkTomorrow = isTomorrowClass && !attendanceBox.values.any((a) => a.subjectName == subject.name && a.date.day == tomorrow.day && a.date.month == tomorrow.month && a.date.year == tomorrow.year);

                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  children: [
                                    Text(
                                      subject.name,
                                      style: Theme.of(context).textTheme.titleLarge,
                                    ),
                                    const SizedBox(height: 8.0),
                                    Text(
                                      'Attendance: ${_calculateSubjectAttendancePercentage(subject.name).toStringAsFixed(2)}%',
                                    ),
                                    const SizedBox(height: 8.0),
                                    if (canMarkToday || canMarkTomorrow)
                                      Text('Mark attendance for: ${canMarkToday ? _getFormattedDate(today) : _getFormattedDate(tomorrow)}'),
                                    const SizedBox(height: 8.0),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        ElevatedButton(
                                          onPressed: (canMarkToday || canMarkTomorrow)
                                              ? () => _markAttendance(subject, true, canMarkToday ? today : tomorrow)
                                              : null,
                                          child: const Text('Present'),
                                        ),
                                        ElevatedButton(
                                          onPressed: (canMarkToday || canMarkTomorrow)
                                              ? () => _markAttendance(subject, false, canMarkToday ? today : tomorrow)
                                              : null,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Theme.of(context).colorScheme.error,
                                          ),

                                          child: const Text('Absent'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
