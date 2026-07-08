import 'package:flutter/material.dart';
import 'schedule_logic.dart';
import 'task_logic.dart';

class DataLogic {
  // Simpan data di memory saja (tanpa shared_preferences)
  List<Map<String, dynamic>> _schedulesCache = [];
  List<Map<String, dynamic>> _tasksCache = [];

  void saveSchedules(List<Schedule> schedules) {
    final List<Map<String, dynamic>> scheduleMaps = schedules.map((schedule) {
      return {
        'id': schedule.id,
        'courseName': schedule.courseName,
        'lecturer': schedule.lecturer,
        'room': schedule.room,
        'day': schedule.day,
        'type': schedule.type,
        'startTimeHour': schedule.startTime.hour,
        'startTimeMinute': schedule.startTime.minute,
        'endTimeHour': schedule.endTime.hour,
        'endTimeMinute': schedule.endTime.minute,
        'colorValue': schedule.color.value,
      };
    }).toList();

    _schedulesCache = scheduleMaps;
  }

  List<Schedule> loadSchedules() {
    final List<Schedule> schedules = [];

    for (var map in _schedulesCache) {
      schedules.add(Schedule(
        id: map['id'],
        courseName: map['courseName'],
        lecturer: map['lecturer'],
        room: map['room'],
        day: map['day'],
        type: map['type'],
        startTime: TimeOfDay(hour: map['startTimeHour'], minute: map['startTimeMinute']),
        endTime: TimeOfDay(hour: map['endTimeHour'], minute: map['endTimeMinute']),
        color: Color(map['colorValue']),
      ));
    }

    return schedules;
  }

  void saveTasks(List<Task> tasks) {
    final List<Map<String, dynamic>> taskMaps = tasks.map((task) {
      return {
        'id': task.id,
        'title': task.title,
        'deadline': task.deadline.toIso8601String(),
        'progress': task.progress,
      };
    }).toList();

    _tasksCache = taskMaps;
  }

  List<Task> loadTasks() {
    final List<Task> tasks = [];

    for (var map in _tasksCache) {
      tasks.add(Task(
        id: map['id'],
        title: map['title'],
        deadline: DateTime.parse(map['deadline']),
        progress: map['progress'],
      ));
    }

    return tasks;
  }
}