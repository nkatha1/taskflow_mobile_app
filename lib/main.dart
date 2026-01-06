import 'package:flutter/material.dart';

void main() {
  runApp(const TaskFlowApp());
}

/// Root app widget
class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const TaskListScreen(),
    );
  }
}

/// ----------------------------
/// MODEL
/// ----------------------------
class Task {
  final String title;
  final String description;
  bool isDone;

  Task({
    required this.title,
    required this.description,
    this.isDone = false,
  });
}

/// ----------------------------
/// MOCK API (SIMULATED BACKEND)
/// ----------------------------
Future<List<Task>> fetchTasks() async {
  await Future.delayed(const Duration(seconds: 1)); // simulate network delay
  return [
    Task(
      title: 'Fix Login Bug',
      description: 'Users are unable to log in using Google authentication.',
    ),
    Task(
      title: 'Update Dashboard UI',
      description: 'Improve spacing, colors, and responsiveness.',
    ),
    Task(
      title: 'API Integration',
      description: 'Connect mobile app to backend REST API.',
    ),
  ];
}

/// ----------------------------
/// TASK LIST SCREEN
/// ----------------------------
class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  late Future<List<Task>> futureTasks;

  @override
  void initState() {
    super.initState();
    futureTasks = fetchTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Service Tasks')),
      body: FutureBuilder<List<Task>>(
        future: futureTasks,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No tasks available'));
          }

          final tasks = snapshot.data!;

          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];

              return ListTile(
                title: Text(task.title),
                subtitle: Text(task.isDone ? 'Completed' : 'Pending'),
                trailing: Icon(
                  task.isDone ? Icons.check_circle : Icons.pending,
                  color: task.isDone ? Colors.green : Colors.orange,
                ),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TaskDetailScreen(task: task),
                    ),
                  );
                  setState(() {});
                },
              );
            },
          );
        },
      ),
    );
  }
}

/// ----------------------------
/// TASK DETAIL SCREEN
/// ----------------------------
class TaskDetailScreen extends StatefulWidget {
  final Task task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Task Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.task.title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(widget.task.description),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: widget.task.isDone
                  ? null
                  : () {
                      setState(() {
                        widget.task.isDone = true;
                      });
                    },
              child: const Text('Mark as Done'),
            ),
          ],
        ),
      ),
    );
  }
}