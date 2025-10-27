class WorkSchedule {
  final Map<int, DaySchedule> days;
  final DateTime createdAt;
  final DateTime updatedAt;

  WorkSchedule({required this.days, required this.createdAt, required this.updatedAt});

  Map<String, dynamic> toJson() => {
    'days': days.map((key, value) => MapEntry(key.toString(), value.toJson())),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory WorkSchedule.fromJson(Map<String, dynamic> json) {
    final daysMap = <int, DaySchedule>{};
    if (json['days'] != null) {
      (json['days'] as Map<String, dynamic>).forEach((key, value) {
        daysMap[int.parse(key)] = DaySchedule.fromJson(value as Map<String, dynamic>);
      });
    }
    return WorkSchedule(
      days: daysMap,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  WorkSchedule copyWith({Map<int, DaySchedule>? days, DateTime? createdAt, DateTime? updatedAt}) => WorkSchedule(
    days: days ?? this.days,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  List<int> getActiveDays() => days.keys.toList()..sort();

  bool hasScheduleForDay(int day) => days.containsKey(day);
}

class DaySchedule {
  final String entryTime;
  final String exitTime;

  DaySchedule({required this.entryTime, required this.exitTime});

  Map<String, dynamic> toJson() => {'entryTime': entryTime, 'exitTime': exitTime};

  factory DaySchedule.fromJson(Map<String, dynamic> json) => DaySchedule(
    entryTime: json['entryTime'] as String,
    exitTime: json['exitTime'] as String,
  );

  DaySchedule copyWith({String? entryTime, String? exitTime}) => DaySchedule(
    entryTime: entryTime ?? this.entryTime,
    exitTime: exitTime ?? this.exitTime,
  );
}
