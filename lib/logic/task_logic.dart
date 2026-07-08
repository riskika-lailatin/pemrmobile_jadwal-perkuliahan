import 'data_logic.dart';

class Task {
  final String id;
  final String title;
  final DateTime deadline;
  int progress;

  Task({
    required this.id,
    required this.title,
    required this.deadline,
    this.progress = 0,
  });
}

class TaskLogic {
  List<Task> _tasks = [];
  final DataLogic _dataLogic = DataLogic();

  TaskLogic() {
    _loadTasks();
  }

  void _loadTasks() {
    _tasks = _dataLogic.loadTasks();
    if (_tasks.isEmpty) {
      _addSampleData();
    }
  }

  void _addSampleData() {
    _tasks = [
      Task(
        id: '1',
        title: 'Projek Akhir Basis Data',
        deadline: DateTime.now().add(const Duration(days: 1)),
        progress: 75,
      ),
      Task(
        id: '2',
        title: 'Laporan Praktikum',
        deadline: DateTime.now().add(const Duration(days: 2)),
        progress: 30,
      ),
      Task(
        id: '3',
        title: 'Kuis Kalkulus',
        deadline: DateTime.now().add(const Duration(days: 5)),
        progress: 0,
      ),
      Task(
        id: '4',
        title: 'Tugas Algoritma',
        deadline: DateTime.now().add(const Duration(days: 7)),
        progress: 50,
      ),
    ];
    _dataLogic.saveTasks(_tasks);
  }

  List<Task> getAllTasks() {
    return List.from(_tasks)
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
  }

  List<Task> getUrgentTasks() {
    return _tasks
        .where((task) => getDaysRemaining(task.deadline) <= 2 && task.progress < 100)
        .toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
  }

  List<Task> getUpcomingTasks() {
    return _tasks
        .where((task) => task.deadline.isAfter(DateTime.now()) && task.progress < 100)
        .toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
  }

  List<Task> getThisWeekTasks() {
    final endOfWeek = DateTime.now().add(const Duration(days: 7));
    return _tasks
        .where((task) => task.deadline.isBefore(endOfWeek) && task.progress < 100)
        .toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
  }

  List<Task> getThisMonthTasks() {
    final endOfMonth = DateTime.now().add(const Duration(days: 30));
    return _tasks
        .where((task) => task.deadline.isBefore(endOfMonth))
        .toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
  }

  int getDaysRemaining(DateTime deadline) {
    final now = DateTime.now();
    final difference = deadline.difference(now).inDays;
    return difference < 0 ? 0 : difference;
  }

  void addTask(String title, DateTime deadline) {
    final newTask = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      deadline: deadline,
      progress: 0,
    );
    _tasks.add(newTask);
    _dataLogic.saveTasks(_tasks);
  }

  void updateTaskProgress(String id, int progress) {
    final task = _tasks.firstWhere((t) => t.id == id);
    task.progress = progress;
    _dataLogic.saveTasks(_tasks);
  }

  void deleteTask(String id) {
    _tasks.removeWhere((task) => task.id == id);
    _dataLogic.saveTasks(_tasks);
  }
}