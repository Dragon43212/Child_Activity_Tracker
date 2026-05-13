import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/activity.dart';
import 'package:hive/hive.dart';
import 'package:collection/collection.dart';

class ActivityTile extends StatelessWidget {
  final Activity activity;
  final VoidCallback? onDelete;

  const ActivityTile({super.key, required this.activity, this.onDelete});

  IconData _iconFor(ActivityType type) {
    switch (type) {
      case ActivityType.sleepStart: return Icons.nightlight_round;
      case ActivityType.sleepEnd: return Icons.wb_sunny;
      case ActivityType.walkStart: return Icons.directions_walk;
      case ActivityType.walkEnd: return Icons.home;
      case ActivityType.feedBreast: return Icons.baby_changing_station;
      case ActivityType.feedBottle: return Icons.local_drink;
      case ActivityType.toilet: return Icons.wc;
      case ActivityType.activityStart: return Icons.play_arrow;
      case ActivityType.activityEnd: return Icons.stop;
    }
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

  Future<void> _deleteActivity(BuildContext context) async {
    final box = await Hive.openBox('activities');
    final key = activity.dateTime.toIso8601String();
    final index = box.values.toList().indexWhere((e) =>
        Map<String, dynamic>.from(e)['dateTime'] == key);

    if (index != -1) {
      await box.deleteAt(index);

      // 🔁 Парне видалення — тільки якщо це "початок"
      final allActivities = box.values
          .map((e) => Activity.fromMap(Map<String, dynamic>.from(e)))
          .toList();

      ActivityType? pairType;
      bool isStart = false;

      if (activity.type == ActivityType.sleepStart) {
        pairType = ActivityType.sleepEnd;
        isStart = true;
      } else if (activity.type == ActivityType.walkStart) {
        pairType = ActivityType.walkEnd;
        isStart = true;
      } else if (activity.type == ActivityType.activityStart) {
        pairType = ActivityType.activityEnd;
        isStart = true;
      }

      if (pairType != null && isStart) {
        final pairActivity = allActivities
            .where((a) => a.type == pairType && a.dateTime.isAfter(activity.dateTime))
            .cast<Activity?>()
            .firstOrNull;

        if (pairActivity != null) {
          final pairKey = pairActivity.dateTime.toIso8601String();
          final pairIndex = box.values.toList().indexWhere((e) =>
              Map<String, dynamic>.from(e)['dateTime'] == pairKey);
          if (pairIndex != -1) {
            await box.deleteAt(pairIndex);
          }
        }
      }

      onDelete?.call();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Активність видалено')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(_iconFor(activity.type)),
      title: Text(_labelFor(activity.type)),
      subtitle: Text(DateFormat.Hm().format(activity.dateTime)),
      trailing: IconButton(
        icon: const Icon(Icons.delete, color: Colors.red),
        onPressed: () => _deleteActivity(context),
      ),
    );
  }
}
