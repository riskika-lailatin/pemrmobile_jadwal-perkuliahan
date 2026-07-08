import 'package:flutter/material.dart';
import 'data_logic.dart';

class Schedule {
  final String id;
  final String courseName;
  final String lecturer;
  final String room;
  final String day;
  final String type;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final Color color;

  Schedule({
    required this.id,
    required this.courseName,
    required this.lecturer,
    required this.room,
    required this.day,
    required this.type,
    required this.startTime,
    required this.endTime,
    required this.color,
  });
}

class ScheduleLogic {
  List<Schedule> _schedules = [];
  final DataLogic _dataLogic = DataLogic();

  ScheduleLogic() {
    _loadSchedules();
  }

  void _loadSchedules() {
    _schedules = _dataLogic.loadSchedules();
    if (_schedules.isEmpty) {
      _addSampleData();
    }
  }

  void _addSampleData() {
    _schedules = [
      Schedule(
        id: '1',
        courseName: 'Advanced Algorithms',
        lecturer: 'Prof. Sarah Jenkins',
        room: 'Room 402, Engineering Block',
        day: 'Senin',
        type: 'Lecture',
        startTime: const TimeOfDay(hour: 8, minute: 0),
        endTime: const TimeOfDay(hour: 10, minute: 0),
        color: Colors.blue,
      ),
      Schedule(
        id: '2',
        courseName: 'Software Architecture',
        lecturer: 'Dr. Michael Chen',
        room: 'Lecture Hall B',
        day: 'Selasa',
        type: 'Lecture',
        startTime: const TimeOfDay(hour: 11, minute: 0),
        endTime: const TimeOfDay(hour: 13, minute: 0),
        color: Colors.green,
      ),
      Schedule(
        id: '3',
        courseName: 'Database Management',
        lecturer: 'Prof. Emily Rivera',
        room: 'Lab Center 3',
        day: 'Rabu',
        type: 'Lab',
        startTime: const TimeOfDay(hour: 14, minute: 30),
        endTime: const TimeOfDay(hour: 16, minute: 0),
        color: Colors.orange,
      ),
      Schedule(
        id: '4',
        courseName: 'Algoritma',
        lecturer: 'Dr. Budi Santoso',
        room: 'Gedung D, R.302',
        day: 'Rabu',
        type: 'Lecture',
        startTime: const TimeOfDay(hour: 8, minute: 0),
        endTime: const TimeOfDay(hour: 10, minute: 0),
        color: Colors.purple,
      ),
      Schedule(
        id: '5',
        courseName: 'Pemrograman Mobile',
        lecturer: 'Dr. Andi Pratama',
        room: 'Lab Komputer 1',
        day: 'Kamis',
        type: 'Praktikum',
        startTime: const TimeOfDay(hour: 9, minute: 0),
        endTime: const TimeOfDay(hour: 11, minute: 0),
        color: Colors.red,
      ),
      Schedule(
        id: '6',
        courseName: 'Kecerdasan Buatan',
        lecturer: 'Prof. Rina Wulandari',
        room: 'Gedung E, R.205',
        day: 'Kamis',
        type: 'Lecture',
        startTime: const TimeOfDay(hour: 13, minute: 0),
        endTime: const TimeOfDay(hour: 15, minute: 0),
        color: Colors.teal,
      ),
      Schedule(
        id: '7',
        courseName: 'Jaringan Komputer',
        lecturer: 'Dr. Ahmad Fauzi',
        room: 'Lab Jaringan',
        day: 'Jumat',
        type: 'Praktikum',
        startTime: const TimeOfDay(hour: 8, minute: 0),
        endTime: const TimeOfDay(hour: 10, minute: 0),
        color: Colors.indigo,
      ),
      Schedule(
        id: '8',
        courseName: 'Sistem Operasi',
        lecturer: 'Prof. Dewi Lestari',
        room: 'Gedung C, R.101',
        day: 'Jumat',
        type: 'Lecture',
        startTime: const TimeOfDay(hour: 13, minute: 30),
        endTime: const TimeOfDay(hour: 15, minute: 30),
        color: Colors.brown,
      ),
    ];
    _dataLogic.saveSchedules(_schedules);
  }

  List<Schedule> getSchedulesForDate(DateTime date) {
    final dayName = _getDayName(date.weekday);
    final now = TimeOfDay.fromDateTime(date);

    return _schedules.where((schedule) {
      if (schedule.day != dayName) return false;

      final scheduleEnd = schedule.endTime;
      final nowMinutes = now.hour * 60 + now.minute;
      final endMinutes = scheduleEnd.hour * 60 + scheduleEnd.minute;

      return nowMinutes <= endMinutes;
    }).toList();
  }

  List<Schedule> getSchedulesForWeekday(int weekday) {
    final dayName = _getDayName(weekday);
    return _schedules
        .where((schedule) => schedule.day == dayName)
        .toList()
      ..sort((a, b) {
        final aMinutes = a.startTime.hour * 60 + a.startTime.minute;
        final bMinutes = b.startTime.hour * 60 + b.startTime.minute;
        return aMinutes.compareTo(bMinutes);
      });
  }

  List<Schedule> getAllSchedules() {
    return List.from(_schedules);
  }

  void addSchedule({
    required String courseName,
    required String lecturer,
    required String room,
    required String day,
    required String type,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
    required Color color,
  }) {
    final newSchedule = Schedule(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      courseName: courseName,
      lecturer: lecturer,
      room: room,
      day: day,
      type: type,
      startTime: startTime,
      endTime: endTime,
      color: color,
    );
    _schedules.add(newSchedule);
    _dataLogic.saveSchedules(_schedules);
  }

  void deleteSchedule(String id) {
    _schedules.removeWhere((schedule) => schedule.id == id);
    _dataLogic.saveSchedules(_schedules);
  }

  void updateSchedule(Schedule updatedSchedule) {
    final index = _schedules.indexWhere((s) => s.id == updatedSchedule.id);
    if (index != -1) {
      _schedules[index] = updatedSchedule;
      _dataLogic.saveSchedules(_schedules);
    }
  }

  String _getDayName(int weekday) {
    const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    return days[weekday - 1];
  }
}