import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:hive/hive.dart';
import '../models/activity.dart';
import 'add_event_screen.dart';
import 'activity_list_screen.dart';
import '../widgets/daily_stats.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  bool showTitle = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        showTitle = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Box>(
      future: Hive.openBox('activities'),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('Помилка при відкритті box: ${snapshot.error}')),
          );
        }

        final box = snapshot.data!;
        final allActivities = box.values
            .map((e) => Activity.fromMap(Map<String, dynamic>.from(e)))
            .toList();

        return Scaffold(
          appBar: showTitle
              ? AppBar(title: const Text('Активності дитини'))
              : PreferredSize(
                  preferredSize: const Size.fromHeight(0),
                  child: Container(),
                ),

          body: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Expanded(
                  flex: 5,
                  child: TableCalendar(
                    locale: 'uk', // 🇺🇦 Українська локалізація
                    firstDay: DateTime.utc(2023, 1, 1),
                    lastDay: DateTime.utc(2030, 12, 31),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                    onDaySelected: (selected, focused) {
                      setState(() {
                        _selectedDay = selected;
                        _focusedDay = focused;
                      });
                    },
                    calendarStyle: const CalendarStyle(
                      todayDecoration: BoxDecoration(
                        color: Colors.teal,
                        shape: BoxShape.circle,
                      ),
                      selectedDecoration: BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                      weekendTextStyle: TextStyle(color: Colors.redAccent),
                    ),
                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  flex: 4,
                  child: DailyStats(
                    allActivities: allActivities,
                    selectedDate: _selectedDay,
                  ),
                ),
              ],
            ),
          ),

          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.list),
              label: const Text("Активності дня"),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ActivityListScreen(date: _selectedDay),
                  ),
                );
                setState(() {});
              },
            ),
          ),

          floatingActionButton: FloatingActionButton(
            tooltip: 'Додати активність',
            child: const Icon(Icons.add),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEventScreen(date: _selectedDay),
                ),
              );
              setState(() {});
            },
          ),
        );
      },
    );
  }
}
