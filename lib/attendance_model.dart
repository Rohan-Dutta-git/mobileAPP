
import 'package:hive/hive.dart';

part 'attendance_model.g.dart';

@HiveType(typeId: 1)
class Attendance extends HiveObject {
  @HiveField(0)
  late String subjectName;

  @HiveField(1)
  late DateTime date;

  @HiveField(2)
  late bool isPresent;
}
