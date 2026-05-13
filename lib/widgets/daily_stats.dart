import 'package:flutter/material.dart';
import '../models/activity.dart';

class DailyStats extends StatelessWidget {
  final List<Activity> allActivities;
  final DateTime selectedDate;

  const DailyStats({
    super.key,
    required this.allActivities,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    Duration sleepTotal = Duration.zero;
    Duration walkTotal = Duration.zero;
    Duration activeTotal = Duration.zero;
    int sleepPeriods = 0;
    int walkPeriods = 0;
    int activePeriods = 0;
    int feedBreastCount = 0;
    int feedBottleCount = 0;
    int toiletCount = 0;

    final selectedDay = DateTime(selectedDate.year, selectedDate.month, selectedDate.day);

    final sorted = allActivities.toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

    for (int i = 0; i < sorted.length; i++) {
      final a = sorted[i];
      final aDay = DateTime(a.dateTime.year, a.dateTime.month, a.dateTime.day);

      if (a.type == ActivityType.sleepEnd && aDay == selectedDay) {
        final start = _findLastBefore(sorted, i, ActivityType.sleepStart, a.dateTime);
        if (start != null) {
          final duration = a.dateTime.difference(start.dateTime);
          if (duration.inMinutes > 0) {
            sleepTotal += duration;
            sleepPeriods++;
          }
        }
      }

      if (a.type == ActivityType.walkEnd && aDay == selectedDay) {
        final start = _findLastBefore(sorted, i, ActivityType.walkStart, a.dateTime);
        if (start != null) {
          final duration = a.dateTime.difference(start.dateTime);
          if (duration.inMinutes > 0) {
            walkTotal += duration;
            walkPeriods++;
          }
        }
      }

      if (a.type == ActivityType.activityEnd && aDay == selectedDay) {
        final start = _findLastBefore(sorted, i, ActivityType.activityStart, a.dateTime);
        if (start != null) {
          final duration = a.dateTime.difference(start.dateTime);
          if (duration.inMinutes > 0) {
            activeTotal += duration;
            activePeriods++;
          }
        }
      }

      if (a.type == ActivityType.feedBreast && aDay == selectedDay) feedBreastCount++;
      if (a.type == ActivityType.feedBottle && aDay == selectedDay) feedBottleCount++;
      if (a.type == ActivityType.toilet && aDay == selectedDay) toiletCount++;
    }

    String formatDuration(Duration d) =>
        "${d.inHours}г ${d.inMinutes.remainder(60)}хв";

    return Card(
      margin: const EdgeInsets.all(12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text("📊 Статистика дня", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statItem(Icons.nightlight_round, "Сон", formatDuration(sleepTotal), "$sleepPeriods періодів"),
                _statItem(Icons.directions_walk, "Прогулянка", formatDuration(walkTotal), "$walkPeriods періодів"),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statItem(Icons.child_care, "Активність", formatDuration(activeTotal), "$activePeriods періодів"),
                _statItem(
                  Icons.local_drink,
                  "Харчування",
                  "${feedBreastCount + feedBottleCount} разів",
                  "Грудне: $feedBreastCount, Пляшка: $feedBottleCount",
                ),
                _statItem(Icons.wc, "Туалет", "$toiletCount разів", ""),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Activity? _findLastBefore(List<Activity> list, int endIndex, ActivityType type, DateTime before) {
    for (int i = endIndex - 1; i >= 0; i--) {
      final a = list[i];
      if (a.type == type && a.dateTime.isBefore(before)) {
        return a;
      }
    }
    return null;
  }

  Widget _statItem(IconData icon, String label, String value, String subtext) {
    return Column(
      children: [
        Icon(icon, size: 28),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        Text(value, style: const TextStyle(fontSize: 14)),
        if (subtext.isNotEmpty)
          Text(subtext, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
