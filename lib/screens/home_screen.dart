import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/ontario_holidays.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _focusedDay = DateTime(2026, 1, 1);
  DateTime? _selectedDay;

  Map<DateTime, List<String>> holidays = {};
  Map<DateTime, List<String>> tasks = {};

  @override
  void initState() {
    super.initState();
    holidays = getOntarioHolidays(2026);
  }

  List<String> _getEventsForDay(DateTime day) {
    final holidayEvents =
        holidays[DateTime(day.year, day.month, day.day)] ?? [];
    final taskEvents = tasks[DateTime(day.year, day.month, day.day)] ?? [];
    return [...holidayEvents, ...taskEvents];
  }

  void _addTask() {
    final day = _selectedDay ?? _focusedDay;

    TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add Task"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Enter task"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              final taskDay =
                  DateTime(day.year, day.month, day.day);

              tasks[taskDay] = [...?tasks[taskDay], controller.text];

              setState(() {});
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _deleteTask(String task) {
    final day = _selectedDay ?? _focusedDay;

    final taskDay = DateTime(day.year, day.month, day.day);

    tasks[taskDay]?.remove(task);

    setState(() {});
  }

  void _logout() async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final day = _selectedDay ?? _focusedDay;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ontario 2026 Calendar"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTask,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime(2026, 1, 1),
            lastDay: DateTime(2026, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: CalendarFormat.month,
            selectedDayPredicate: (d) => isSameDay(_selectedDay, d),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            eventLoader: _getEventsForDay,
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                if (events.isNotEmpty) {
                  return const Positioned(
                    bottom: 1,
                    child: Icon(
                      Icons.event,
                      color: Colors.red,
                      size: 16,
                    ),
                  );
                }
                return null;
              },
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: ListView(
              children: _getEventsForDay(day)
                  .map(
                    (event) => ListTile(
                      title: Text(event),
                      trailing: tasks[
                                  DateTime(
                                      day.year, day.month, day.day)]
                              ?.contains(event) ==
                          true
                          ? IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.red),
                              onPressed: () => _deleteTask(event),
                            )
                          : null,
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}