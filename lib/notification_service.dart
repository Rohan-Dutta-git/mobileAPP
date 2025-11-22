
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:myapp/attendance_model.dart';
import 'package:myapp/subject_model.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/material.dart';
import 'dart:developer' as developer;


const String presentActionId = 'present_action';
const String absentActionId = 'absent_action';

class NotificationService {
  static final NotificationService _notificationService = NotificationService._internal();

  factory NotificationService() {
    return _notificationService;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // 1. Define the high-priority channel
  static const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'high_importance_channel', // id
    'High Importance Notifications', // title
    description: 'This channel is used for important notifications.', // description
    importance: Importance.max,
  );


  Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: onDidReceiveBackgroundNotificationResponse,
    );

    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
       // 2. Create the channel on the device
      await androidImplementation.createNotificationChannel(channel);
      await androidImplementation.requestNotificationsPermission();
      await androidImplementation.requestExactAlarmsPermission();
    }
  }

  Future<void> scheduleNotificationsForSubject(Subject subject) async {
    final now = tz.TZDateTime.now(tz.local);

    for (var day in subject.days) {
      final int dayIndex = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'].indexOf(day) + 1;
      
      if (subject.times != null && subject.times![day] != null) {
        final timeParts = subject.times![day]![0].split(' ');
        final time = timeParts[0].split(':');
        final hour = int.parse(time[0]);
        final minute = int.parse(time[1]);
        final ampm = timeParts[1];

        int finalHour = hour;
        if (ampm == 'PM' && hour != 12) {
          finalHour += 12;
        }
        if (ampm == 'AM' && hour == 12) {
          finalHour = 0;
        }

        tz.TZDateTime scheduledDate = _nextInstanceOfTime(now, dayIndex, finalHour, minute);

        if (scheduledDate.isBefore(now)) {
            scheduledDate = scheduledDate.add(const Duration(days: 7));
        }

        // 3. Use the high-priority channel ID for all notifications
        final AndroidNotificationDetails androidNotificationDetails =
            AndroidNotificationDetails(
          channel.id, // Use the channel ID
          channel.name, // Use the channel name
          channelDescription: channel.description, // Use the channel description
          importance: Importance.max,
          priority: Priority.high,
          actions: const <AndroidNotificationAction>[
            AndroidNotificationAction(
              presentActionId,
              'Present',
              titleColor: Colors.green,
            ),
            AndroidNotificationAction(
              absentActionId,
              'Absent',
              titleColor: Colors.red,
            ),
          ],
        );

        final NotificationDetails notificationDetails =
            NotificationDetails(android: androidNotificationDetails);

        await flutterLocalNotificationsPlugin.zonedSchedule(
          subject.key.hashCode + dayIndex,
          'Attendance for ${subject.name}',
          'Time for your ${subject.name} class. Mark your attendance.',
          scheduledDate,
          notificationDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          payload: '${subject.name}|${scheduledDate.toIso8601String()}',
        );
         developer.log('Scheduled notification for ${subject.name} on $day at $finalHour:$minute');
      }
    }
  }

  tz.TZDateTime _nextInstanceOfTime(tz.TZDateTime now, int dayOfWeek, int hour, int minute) {
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    while (scheduledDate.weekday != dayOfWeek) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  Future<void> cancelNotificationsForSubject(Subject subject) async {
    for (var day in subject.days) {
       final int dayIndex = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'].indexOf(day) + 1;
      await flutterLocalNotificationsPlugin.cancel(subject.key.hashCode + dayIndex);
    }
  }
}

void onDidReceiveNotificationResponse(NotificationResponse notificationResponse) {
  _handleNotificationResponse(notificationResponse);
}

@pragma('vm:entry-point')
void onDidReceiveBackgroundNotificationResponse(NotificationResponse notificationResponse) {
_handleNotificationResponse(notificationResponse);
}


Future<void> _handleNotificationResponse(NotificationResponse notificationResponse) async {
  if (notificationResponse.payload == null) return;
  developer.log('Handling notification response: ${notificationResponse.actionId}');

  final payloadParts = notificationResponse.payload!.split('|');
  final subjectName = payloadParts[0];
  final date = DateTime.parse(payloadParts[1]);
  final isPresent = notificationResponse.actionId == presentActionId;

  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(AttendanceAdapter().typeId)) {
    Hive.registerAdapter(AttendanceAdapter());
  }
   if (!Hive.isAdapterRegistered(SubjectAdapter().typeId)) {
    Hive.registerAdapter(SubjectAdapter());
  }

  final attendanceBox = await Hive.openBox<Attendance>('attendance');
  final attendance = Attendance()
    ..subjectName = subjectName
    ..date = date
    ..isPresent = isPresent;

  await attendanceBox.add(attendance);
  developer.log('Attendance marked for $subjectName on $date as ${isPresent ? 'Present' : 'Absent'}');
  await attendanceBox.close();
}
