
import 'package:hive/hive.dart';

part 'subject_model.g.dart';

@HiveType(typeId: 0)
class Subject extends HiveObject {
  @HiveField(0)
  late String name;

  @HiveField(1)
  late List<String> days;

  @HiveField(2)
  Map<String, List<String>>? times;
}
