import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/activity.dart';

class AddEventScreen extends StatefulWidget {
  final DateTime date;

  const AddEventScreen({super.key, required this.date});

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  TimeOfDay _selectedTime = TimeOfDay.now();
  ActivityType? _selectedType;
  List<ActivityType> availableTypes = [];

  @override
  void initState() {
    super.initState();
    _loadAvailableTypes();
  }

  Future<void> _loadAvailableTypes() async {
    final box = await Hive.openBox('activities');
    final allActivities = box.values
        .map((e) => Activity.fromMap(Map<String, dynamic>.from(e)))
        .toList();

    bool hasUnfinishedSleep = allActivities.any((a) =>
      a.type == ActivityType.sleepStart &&
      !allActivities.any((b) => b.type == ActivityType.sleepEnd && b.dateTime.isAfter(a.dateTime)));

    bool hasUnfinishedWalk = allActivities.any((a) =>
      a.type == ActivityType.walkStart &&
      !allActivities.any((b) => b.type == ActivityType.walkEnd && b.dateTime.isAfter(a.dateTime)));

    bool hasUnfinishedActivity = allActivities.any((a) =>
      a.type == ActivityType.activityStart &&
      !allActivities.any((b) => b.type == ActivityType.activityEnd && b.dateTime.isAfter(a.dateTime)));

    setState(() {
      availableTypes = [
        if (!hasUnfinishedSleep) ActivityType.sleepStart,
        if (hasUnfinishedSleep) ActivityType.sleepEnd,
        if (!hasUnfinishedWalk) ActivityType.walkStart,
        if (hasUnfinishedWalk) ActivityType.walkEnd,
        if (!hasUnfinishedActivity) ActivityType.activityStart,
        if (hasUnfinishedActivity) ActivityType.activityEnd,
        ActivityType.feedBreast,
        ActivityType.feedBottle,
        ActivityType.toilet,
      ];
    });
  }

  void _saveActivity() async {
    if (_selectedType == null) return;

    final box = await Hive.openBox('activities');

    final dateTime = DateTime(
      widget.date.year,
      widget.date.month,
      widget.date.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    await box.add(Activity(dateTime: dateTime, type: _selectedType!).toMap());
    Navigator.pop(context);
  }

  String _labelFor(ActivityType type) {
    switch (type) {
      case ActivityType.sleepStart: return "Сон почався";
      case ActivityType.sleepEnd: return "Сон закінчився";
      case ActivityType.walkStart: return "Прогулянка почалась";
      case ActivityType.walkEnd: return "Прогулянка закінчилась";
      case ActivityType.feedBreast: return "Грудне годування";
      case ActivityType.feedBottle: return "Пляшка";
      case ActivityType.toilet: return "Туалет";
      case ActivityType.activityStart: return "Активність почалась";
      case ActivityType.activityEnd: return "Активність закінчилась";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Додати подію")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListTile(
              title: Text("Час: ${_selectedTime.format(context)}"),
              trailing: const Icon(Icons.access_time),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: _selectedTime,
                );
                if (time != null) setState(() => _selectedTime = time);
              },
            ),
            DropdownButton<ActivityType>(
              hint: const Text("Оберіть тип активності"),
              value: _selectedType,
              isExpanded: true,
              items: availableTypes.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(_labelFor(type)),
                );
              }).toList(),
              onChanged: (value) => setState(() => _selectedType = value),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveActivity,
              child: const Text("Зберегти"),
            ),
          ],
        ),
      ),
    );
  }
}
