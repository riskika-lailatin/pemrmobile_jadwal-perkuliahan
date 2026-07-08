import 'package:flutter/material.dart';
import '../logic/task_logic.dart';

class TasksPage extends StatefulWidget {
  final TaskLogic taskLogic;

  const TasksPage({super.key, required this.taskLogic});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  int _selectedFilter = 0;
  final List<String> _filters = ['Semua', 'Mendesak', 'Minggu Ini', 'Bulan Ini'];

  @override
  Widget build(BuildContext context) {
    List<Task> tasks = [];
    switch (_selectedFilter) {
      case 1:
        tasks = widget.taskLogic.getUrgentTasks();
        break;
      case 2:
        tasks = widget.taskLogic.getThisWeekTasks();
        break;
      case 3:
        tasks = widget.taskLogic.getThisMonthTasks();
        break;
      default:
        tasks = widget.taskLogic.getAllTasks();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddTaskDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedFilter = index;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: _selectedFilter == index ? Colors.blue : Colors.grey[200],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _filters[index],
                      style: TextStyle(
                        color: _selectedFilter == index ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.task_alt, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada tugas',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                final daysRemaining = widget.taskLogic.getDaysRemaining(task.deadline);
                final isUrgent = daysRemaining <= 1 && task.progress < 100;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: isUrgent ? Border.all(color: Colors.red, width: 2) : null,
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: Checkbox(
                            value: task.progress == 100,
                            onChanged: (value) {
                              widget.taskLogic.updateTaskProgress(task.id, value! ? 100 : 0);
                              setState(() {});
                            },
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              decoration: task.progress == 100 ? TextDecoration.lineThrough : null,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Tenggat: ${_formatDate(task.deadline)}'),
                              if (daysRemaining <= 3 && task.progress < 100)
                                Text(
                                  '$daysRemaining hari lagi',
                                  style: const TextStyle(color: Colors.orange),
                                ),
                            ],
                          ),
                          trailing: isUrgent
                              ? const Icon(Icons.warning, color: Colors.red)
                              : PopupMenuButton(
                            itemBuilder: (context) => [
                              const PopupMenuItem(value: 'edit', child: Text('Edit')),
                              const PopupMenuItem(value: 'delete', child: Text('Hapus')),
                            ],
                            onSelected: (value) {
                              if (value == 'delete') {
                                _showDeleteDialog(context, task.id);
                              }
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              LinearProgressIndicator(
                                value: task.progress / 100,
                                backgroundColor: Colors.grey[300],
                                color: task.progress == 100 ? Colors.green : Colors.blue,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${task.progress}% Selesai'),
                                  if (task.progress < 100 && task.progress > 0)
                                    TextButton(
                                      onPressed: () => _showProgressDialog(context, task),
                                      child: const Text('Update Progress'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 7));

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Tambah Tugas Baru'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Tugas',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Tenggat Waktu'),
                  subtitle: Text(_formatDate(selectedDate)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() {
                        selectedDate = date;
                      });
                    }
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (titleController.text.isNotEmpty) {
                    widget.taskLogic.addTask(
                      titleController.text,
                      selectedDate,
                    );
                    Navigator.pop(context);
                    setState(() {});
                  }
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showProgressDialog(BuildContext context, Task task) {
    double progress = task.progress.toDouble();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Update Progress'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${task.title}'),
                const SizedBox(height: 16),
                Slider(
                  value: progress,
                  min: 0,
                  max: 100,
                  divisions: 10,
                  label: '${progress.round()}%',
                  onChanged: (value) {
                    setState(() {
                      progress = value;
                    });
                  },
                ),
                Text('${progress.round()}% Selesai'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  widget.taskLogic.updateTaskProgress(task.id, progress.round());
                  Navigator.pop(context);
                  setState(() {});
                },
                child: const Text('Update'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Tugas'),
        content: const Text('Apakah Anda yakin ingin menghapus tugas ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              widget.taskLogic.deleteTask(id);
              Navigator.pop(context);
              setState(() {});
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}