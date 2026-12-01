import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../pages/dependencies.dart';
import 'month.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {

  Box? _box;

  late Future<Box> _boxFuture;

  String content = '';

  @override
  void initState() {
    super.initState();

    _boxFuture = Hive.openBox('tasks');
  }

  @override
  Widget build(BuildContext context) {

    DateTime today = DateTime.now();

    return Scaffold(

      backgroundColor: const Color(0xFFF8F7FC),

      appBar: AppBar(
        title: const Text(
          'Daily Planner',

          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF30234D),
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Text(
              'Hello, Welcome Back!',

              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Color(0xFF30234D),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              '${today.day} ${months()[today.month]}, ${today.year}',

              style: const TextStyle(
                color: Colors.grey,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 25),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: const Color(0xFF6C4AB6),
                borderRadius: BorderRadius.circular(18),
              ),

              child: FutureBuilder<Box>(
                future: _boxFuture,

                builder: (context, snapshot) {

                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator(
                      color: Colors.white,
                    );
                  }

                  Box box = snapshot.data!;

                  List tasks = box.values.toList();

                  int completed = tasks.where((task) {
                    return task['done'] == true;
                  }).length;

                  int total = tasks.length;

                  double progress = total == 0
                      ? 0
                      : completed / total;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      const Text(
                        'Your Daily Progress',

                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Text(
                        '$completed of $total tasks completed',

                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                      ),

                      const SizedBox(height: 12),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),

                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 9,
                          backgroundColor: Colors.white24,

                          valueColor:
                          const AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "Today's Tasks",

              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF30234D),
              ),
            ),

            const SizedBox(height: 15),

            Expanded(
              child: _tasksWidget(),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6C4AB6),

        onPressed: displayTaskPop,

        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }


  Widget _tasksWidget() {

    return FutureBuilder<Box>(
      future: _boxFuture,

      builder: (context, snapshot) {

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return const Center(
            child: Text('Unable to load tasks'),
          );
        }

        _box = snapshot.data;

        return _todoList();
      },
    );
  }


  Widget _todoList() {

    List tasks = _box!.values.toList();

    if (tasks.isEmpty) {

      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            Icon(
              Icons.event_note,
              size: 65,
              color: Colors.grey,
            ),

            SizedBox(height: 15),

            Text(
              'No tasks yet!',

              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 5),

            Text(
              'Tap the + button to add a new task.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(

      itemCount: tasks.length,

      itemBuilder: (context, index) {

        Task task = Task.fromMap(tasks[index]);

        return Container(

          margin: const EdgeInsets.only(bottom: 12),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),

          child: ListTile(

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 8,
            ),

            leading: GestureDetector(
              onTap: () {

                task.done = !task.done;

                _box!.putAt(index, task.toMap());

                setState(() {});
              },

              child: Icon(
                task.done
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,

                color: task.done
                    ? Colors.green
                    : const Color(0xFF6C4AB6),

                size: 27,
              ),
            ),

            title: Text(
              task.todo,

              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF30234D),

                decoration: task.done
                    ? TextDecoration.lineThrough
                    : null,
              ),
            ),

            subtitle: Text(
              '${task.timeStamp.day} ${months()[task.timeStamp.month]}, ${task.timeStamp.year}',

              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),

            trailing: const Icon(
              Icons.more_vert,
              color: Colors.grey,
            ),

            onLongPress: () {
              deleteTask(index);
            },
          ),
        );
      },
    );
  }


  void displayTaskPop() {

    content = '';

    showDialog(
      context: context,

      builder: (context) {

        return AlertDialog(

          backgroundColor: Colors.white,

          title: const Text(
            'Add New Task',

            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          content: TextField(
            autofocus: true,

            decoration: InputDecoration(
              hintText: 'Enter your task',

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),

            onChanged: (value) {
              content = value;
            },
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text('Cancel'),
            ),

            ElevatedButton(

              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C4AB6),
                foregroundColor: Colors.white,
              ),

              onPressed: () {

                if (content.trim().isNotEmpty) {

                  Task task = Task(
                    todo: content.trim(),
                    timeStamp: DateTime.now(),
                    done: false,
                  );

                  _box!.add(task.toMap());

                  setState(() {});

                  Navigator.pop(context);
                }
              },

              child: const Text('Add Task'),
            ),
          ],
        );
      },
    );
  }


  void deleteTask(int index) {

    showDialog(
      context: context,

      builder: (context) {

        return AlertDialog(

          title: const Text('Delete Task?'),

          content: const Text(
            'Are you sure you want to delete this task?',
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {

                _box!.deleteAt(index);

                setState(() {});

                Navigator.pop(context);
              },

              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}