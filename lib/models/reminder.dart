import 'package:hive/hive.dart';

part 'reminder.g.dart';

@HiveType(typeId: 0)
class Reminder extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String audioPath;

  @HiveField(3)
  DateTime time;

  @HiveField(4)
  String repeat;

  Reminder({
    required this.id,
    required this.title,
    required this.audioPath,
    required this.time,
    required this.repeat,
  });
}
