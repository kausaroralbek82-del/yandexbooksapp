import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../auth/data/auth_service.dart';
import '../data/task_repository.dart';
import '../domain/task_model.dart';
import 'task_editor_screen.dart';
import 'widgets/task_badges.dart';
import 'widgets/task_stats_bar.dart';

enum TaskFilter { all, active, done }

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    AuthService? authService,
    TaskRepository? taskRepository,
  }) : _authService = authService,
       _taskRepository = taskRepository;

  final AuthService? _authService;
  final TaskRepository? _taskRepository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AuthService _authService = widget._authService ?? AuthService();
  late final TaskRepository _taskRepository =
      widget._taskRepository ?? TaskRepository();

  TaskFilter _filter = TaskFilter.all;

  User get _currentUser => _authService.currentUser!;

  List<TaskModel> _filteredTasks(List<TaskModel> tasks) {
    return switch (_filter) {
      TaskFilter.all => tasks,
      TaskFilter.active => tasks.where((task) => !task.isCompleted).toList(),
      TaskFilter.done => tasks.where((task) => task.isCompleted).toList(),
    };
  }

  Future<void> _logout() async {
    await _authService.signOut();
  }

  Future<void> _deleteTask(String id) async {
    await _taskRepository.deleteTask(_currentUser.uid, id);
  }

  Future<void> _toggleTask(TaskModel task) async {
    await _taskRepository.updateCompletion(
      uid: _currentUser.uid,
      taskId: task.id,
      isCompleted: !task.isCompleted,
    );
  }

  void _openTaskEditor() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const TaskEditorScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppConstants.fullName,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              'ID: ${AppConstants.iin}',
              style: TextStyle(fontSize: 10, letterSpacing: 0.5),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: StreamBuilder<List<TaskModel>>(
        stream: _taskRepository.watchTasks(_currentUser.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final error = snapshot.error;
            final message = error is FirebaseException
                ? _firestoreErrorMessage(error)
                : 'Could not load saved tasks.';
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red.shade700),
                ),
              ),
            );
          }

          final tasks = snapshot.data ?? [];
          final filteredTasks = _filteredTasks(tasks);
          final doneCount = tasks.where((task) => task.isCompleted).length;

          return Column(
            children: [
              TaskStatsBar(total: tasks.length, done: doneCount),
              _FilterChips(
                selectedFilter: _filter,
                onSelected: (filter) => setState(() => _filter = filter),
              ),
              Expanded(
                child: filteredTasks.isEmpty
                    ? _EmptyState(filter: _filter)
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
                        itemCount: filteredTasks.length,
                        itemBuilder: (context, index) {
                          final task = filteredTasks[index];
                          return _TaskTile(
                            task: task,
                            onToggle: () => _toggleTask(task),
                            onDelete: () => _deleteTask(task.id),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openTaskEditor,
        icon: const Icon(Icons.add_task),
        label: const Text(
          'Add Task',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  String _firestoreErrorMessage(FirebaseException error) {
    if (error.code == 'permission-denied') {
      return 'Firestore permission denied. Check that your rules allow signed-in users to read and write their own tasks.';
    }

    if (error.code == 'failed-precondition') {
      return 'Firestore needs an index for this query. Open the Firebase Console link from the debug log to create it.';
    }

    return error.message ?? 'Could not load saved tasks.';
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selectedFilter, required this.onSelected});

  final TaskFilter selectedFilter;
  final ValueChanged<TaskFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: TaskFilter.values.map((filter) {
          final selected = selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(_label(filter)),
              selected: selected,
              selectedColor: AppConstants.primaryColor,
              labelStyle: TextStyle(
                color: selected ? Colors.white : null,
                fontWeight: selected ? FontWeight.bold : null,
              ),
              onSelected: (_) => onSelected(filter),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _label(TaskFilter filter) {
    return switch (filter) {
      TaskFilter.all => 'All',
      TaskFilter.active => 'Active',
      TaskFilter.done => 'Done',
    };
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  final TaskModel task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_sweep, color: Colors.white, size: 28),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 1,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 2,
          ),
          leading: Checkbox(
            value: task.isCompleted,
            onChanged: (_) => onToggle(),
          ),
          title: Text(
            task.title,
            style: TextStyle(
              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              color: task.isCompleted ? Colors.grey : null,
              fontWeight: task.isCompleted ? null : FontWeight.w500,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                PriorityBadge(task.priority),
                CategoryBadge(task.category),
              ],
            ),
          ),
          trailing: IconButton(
            icon: Icon(
              Icons.delete_outline,
              color: Colors.red.shade300,
              size: 20,
            ),
            onPressed: onDelete,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filter});

  final TaskFilter filter;

  @override
  Widget build(BuildContext context) {
    final label = switch (filter) {
      TaskFilter.all => 'tasks',
      TaskFilter.active => 'active tasks',
      TaskFilter.done => 'done tasks',
    };

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 8),
          Text('No $label', style: TextStyle(color: Colors.grey.shade500)),
        ],
      ),
    );
  }
}
