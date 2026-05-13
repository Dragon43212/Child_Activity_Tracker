enum ActivityType {
  sleepStart,
  sleepEnd,
  walkStart,
  walkEnd,
  feedBreast,
  feedBottle,
  toilet,
  activityStart, 
  activityEnd,   
}


class Activity {
  DateTime dateTime;
  ActivityType type;

  Activity({required this.dateTime, required this.type});

  Map<String, dynamic> toMap() => {
    'dateTime': dateTime.toIso8601String(),
    'type': type.index,
  };

  factory Activity.fromMap(Map<String, dynamic> map) => Activity(
    dateTime: DateTime.parse(map['dateTime']),
    type: ActivityType.values[map['type']],
  );
}
