import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/task_options.dart';
import '../../auth/data/auth_service.dart';
import '../data/task_repository.dart';
import '../domain/task_model.dart';

class TaskEditorScreen extends StatefulWidget {
  const TaskEditorScreen({
    super.key,
    AuthService? authService,
    TaskRepository? taskRepository,
  }) : _authService = authService,
       _taskRepository = taskRepository;

  final AuthService? _authService;
  final TaskRepository? _taskRepository;

  @override
  State<TaskEditorScreen> createState() => _TaskEditorScreenState();
}

class _TaskEditorScreenState extends State<TaskEditorScreen> {
  final _titleController = TextEditingController();

  late final AuthService _authService = widget._authService ?? AuthService();
  late final TaskRepository _taskRepository =
      widget._taskRepository ?? TaskRepository();

  String _priority = 'Medium';
  String _category = 'Personal';
  bool _loading = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _saveTask() async {
    final title = _titleController.text.trim();
    final user = _authService.currentUser;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    if (title.isEmpty) {
      _showSnackBar(messenger, 'Enter a task title.', isError: true);
      return;
    }

    if (user == null) {
      _showSnackBar(
        messenger,
        'Sign in again before adding tasks.',
        isError: true,
      );
      return;
    }

    setState(() => _loading = true);

    try {
      await _taskRepository.addTask(
        user.uid,
        TaskModel(
          id: '',
          title: title,
          priority: _priority,
          category: _category,
          isCompleted: false,
          createdAt: DateTime.now(),
        ),
      );

      if (mounted) {
        navigator.pop();
        _showSnackBar(messenger, 'Task added.');
      }
    } catch (_) {
      if (mounted) {
        _showSnackBar(
          messenger,
          'Could not add the task. Please try again.',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSnackBar(
    ScaffoldMessengerState messenger,
    String message, {
    bool isError = false,
  }) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Task')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _titleController,
            minLines: 1,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (!_loading) _saveTask();
            },
            decoration: const InputDecoration(
              labelText: 'Task title',
              hintText: 'Example: Review lecture notes',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          Text('Priority', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: TaskOptions.priorities.map((priority) {
              return ButtonSegment<String>(
                value: priority,
                label: Text(priority),
                icon: Icon(_priorityIcon(priority)),
              );
            }).toList(),
            selected: {_priority},
            onSelectionChanged: (selection) {
              setState(() => _priority = selection.first);
            },
          ),
          const SizedBox(height: 24),
          Text('Category', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: TaskOptions.categories.map((category) {
              final selected = _category == category;
              return ChoiceChip(
                label: Text(category),
                avatar: Icon(_categoryIcon(category), size: 18),
                selected: selected,
                selectedColor: AppConstants.primaryColor.withValues(
                  alpha: 0.16,
                ),
                onSelected: (_) => setState(() => _category = category),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _loading ? null : _saveTask,
              icon: _loading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_task),
              label: Text(_loading ? 'Adding...' : 'Add Task'),
            ),
          ),
        ],
      ),
    );
  }

  IconData _priorityIcon(String priority) {
    return switch (priority) {
      'High' => Icons.keyboard_arrow_up_rounded,
      'Low' => Icons.keyboard_arrow_down_rounded,
      _ => Icons.remove_rounded,
    };
  }

  IconData _categoryIcon(String category) {
    return switch (category) {
      'Study' => Icons.menu_book_rounded,
      'Personal' => Icons.person_rounded,
      'Work' => Icons.work_rounded,
      'College' => Icons.school_rounded,
      _ => Icons.label_rounded,
    };
  }
}
