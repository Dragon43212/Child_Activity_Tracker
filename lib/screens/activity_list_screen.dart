import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/activity.dart';
import '../widgets/activity_tile.dart';

class ActivityListScreen extends StatelessWidget {
  final DateTime date;

  const ActivityListScreen({Key? key, required this.date}) : super(key: key);

  Future<List<Activity>> _loadActivities() async {
    final box = await Hive.openBox('activities');
    return box.values
        .map((e) => Activity.fromMap(Map<String, dynamic>.from(e)))
        .where((a) =>
            a.dateTime.year == date.year &&
            a.dateTime.month == date.month &&
            a.dateTime.day == date.day)
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Активності за день")),
      body: FutureBuilder<List<Activity>>(
        future: _loadActivities(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final activities = snapshot.data!;
          if (activities.isEmpty) {
            return const Center(child: Text("Немає активностей за цей день"));
          }

          return ListView.builder(
            itemCount: activities.length,
            itemBuilder: (context, index) => ActivityTile(
              activity: activities[index],
              onDelete: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ActivityListScreen(date: date),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
