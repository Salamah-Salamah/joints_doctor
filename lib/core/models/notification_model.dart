import 'package:hive/hive.dart';

//part 'notification_model.g.dart';

@HiveType(typeId: 0)
class NotificationModel {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String body;

  @HiveField(3)
  final int hour;

  @HiveField(4)
  final int minute;

  @HiveField(5)
  final DateTime scheduledDate;
  
  @HiveField(6)
  final List<bool> weekdays;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.hour,
    required this.minute,
    required this.scheduledDate,
    this.weekdays = const [false, false, false, false, false, false, false],
  });

  String get formattedTime {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    final isAm = hour < 12;
    final hour12 = (hour % 12 == 0) ? 12 : hour % 12;
    return '$hour12:$m ${isAm ? 'AM' : 'PM'}';
  }
  
  List<String> get selectedDaysInArabic {
    final List<String> arabicDays = ['أحد', 'إثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت'];
    List<String> selected = [];
    
    for (int i = 0; i < weekdays.length; i++) {
      if (weekdays[i]) {
        selected.add(arabicDays[i]);
      }
    }
    
    return selected;
  }
  
  NotificationModel copyWith({
    int? id,
    String? title,
    String? body,
    int? hour,
    int? minute,
    DateTime? scheduledDate,
    List<bool>? weekdays,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      weekdays: weekdays ?? List.from(this.weekdays),
    );
  }
}