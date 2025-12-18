import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:tanusha_chat/theme/app_theme.dart';

class CalendarScreen extends StatefulWidget {
  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<String>> _events = {};

  final TextEditingController _eventController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  // Load events from SharedPreferences
  Future<void> _loadEvents() async {
    final prefs = await SharedPreferences.getInstance();
    String? eventsString = prefs.getString('calendar_events');
    if (eventsString != null) {
      Map<String, dynamic> jsonMap = json.decode(eventsString);
      setState(() {
        _events = jsonMap.map((key, value) {
          return MapEntry(DateTime.parse(key), List<String>.from(value));
        });
      });
    }
  }

  // Save events to SharedPreferences
  Future<void> _saveEvents() async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> jsonMap = _events.map((key, value) {
      return MapEntry(key.toIso8601String(), value);
    });
    await prefs.setString('calendar_events', json.encode(jsonMap));
  }

  List<String> _getEventsForDay(DateTime day) {
    // Standardize to midnight for key matching
    final dateKey = DateTime(day.year, day.month, day.day); 
    // We need to find the key in _events that matches 'dateKey'
    // Since DateTime map keys can be tricky with time components, we iterate or use normalized keys
    // Simplified approach: Linear search for demo or exact match after verify
    
    // Better: Normalized keys in _events map
    return _events[dateKey] ?? [];
  }

  void _addEvent() {
    if (_eventController.text.isEmpty || _selectedDay == null) return;
    
    setState(() {
      DateTime key = DateTime(_selectedDay!.year, _selectedDay!.month, _selectedDay!.day);
      if (_events[key] != null) {
        _events[key]!.add(_eventController.text);
      } else {
        _events[key] = [_eventController.text];
      }
    });
    _saveEvents();
    _eventController.clear();
    Navigator.pop(context); // Close dialog
  }

  void _showAddEventDialog() {
    if (_selectedDay == null) _selectedDay = DateTime.now();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text("Add Event", style: TextStyle(color: AppTheme.primaryColor)),
        content: TextField(
          controller: _eventController,
          style: TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Enter event details...",
            hintStyle: TextStyle(color: Colors.white54),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.accentColor)),
          ),
        ),
        actions: [
          TextButton(
             child: Text("Cancel", style: TextStyle(color: Colors.white70)),
             onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentColor),
            child: Text("Save", style: TextStyle(color: Colors.black)),
            onPressed: _addEvent,
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, 
      appBar: AppBar(
        title: Text("Tanusha Calendar"),
        backgroundColor: AppTheme.surface.withOpacity(0.8),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
             image: AssetImage("assets/background.png"),
             fit: BoxFit.cover,
             colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.4), BlendMode.darken),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              TableCalendar(
                firstDay: DateTime.utc(2020, 10, 16),
                lastDay: DateTime.utc(2030, 3, 14),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                eventLoader: _getEventsForDay,
                
                // Styling
                calendarStyle: CalendarStyle(
                  defaultTextStyle: TextStyle(color: Colors.white),
                  weekendTextStyle: TextStyle(color: Colors.pinkAccent),
                  outsideTextStyle: TextStyle(color: Colors.white30),
                  todayDecoration: BoxDecoration(
                    color: AppTheme.accentColor.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: HeaderStyle(
                  titleCentered: true,
                  formatButtonVisible: false,
                  titleTextStyle: TextStyle(color: AppTheme.accentColor, fontSize: 18, fontWeight: FontWeight.bold),
                  leftChevronIcon: Icon(Icons.chevron_left, color: Colors.white),
                  rightChevronIcon: Icon(Icons.chevron_right, color: Colors.white),
                ),
                
                selectedDayPredicate: (day) {
                  return isSameDay(_selectedDay, day);
                },
                onDaySelected: (selectedDay, focusedDay) {
                   setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay; 
                  });
                },
                onFormatChanged: (format) {
                  if (_calendarFormat != format) {
                    setState(() {
                      _calendarFormat = format;
                    });
                  }
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
              ),
              const SizedBox(height: 8.0),
              Divider(color: Colors.white24),
              Expanded(
                child: _selectedDay == null 
                  ? Center(child: Text("Select a day", style: TextStyle(color: Colors.white54)))
                  : ListView(
                      children: _getEventsForDay(_selectedDay!)
                          .map((event) => ListTile(
                                leading: Icon(Icons.event_note, color: AppTheme.accentColor),
                                title: Text(event, style: TextStyle(color: Colors.white)),
                                trailing: IconButton(
                                  icon: Icon(Icons.delete, color: Colors.redAccent, size: 20),
                                  onPressed: () {
                                     setState(() {
                                        DateTime key = DateTime(_selectedDay!.year, _selectedDay!.month, _selectedDay!.day);
                                        _events[key]?.remove(event);
                                        _saveEvents();
                                     });
                                  },
                                ),
                              ))
                          .toList(),
                    ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddEventDialog,
        backgroundColor: AppTheme.primaryColor,
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
