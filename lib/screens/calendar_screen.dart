import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/task.dart';

class CalendarScreen extends StatefulWidget {
  final Map<DateTime, List<String>> holidays;
  final List<Task> tasks;

  const CalendarScreen({super.key, required this.holidays, required this.tasks});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime selectedDay = DateTime.now();
  DateTime focusedDay = DateTime.now();

  List<String> getEventsForDay(DateTime day) {
    List<String> events = [];
    events.addAll(widget.holidays[DateTime(day.year, day.month, day.day)] ?? []);
    events.addAll(widget.tasks.where((t) => t.date == day).map((t) => t.title));
    return events;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Full Calendar")),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: focusedDay,
            selectedDayPredicate: (day) => isSameDay(day, selectedDay),
            onDaySelected: (selected, focused) {
              setState(() {
                selectedDay = selected;
                focusedDay = focused;
              });
            },
            eventLoader: getEventsForDay,
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focusedDay) {
                if (widget.holidays.containsKey(DateTime(day.year, day.month, day.day))) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.red.shade200,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text('${day.day}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  );
                }
                return null;
              },
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                ...?getEventsForDay(selectedDay).map((event) => ListTile(title: Text(event))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}