import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/task_model.dart';

class TaskRepository {
  TaskRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _tasksRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('tasks');
  }

  Stream<List<TaskModel>> watchTasks(String uid) {
    return _tasksRef(
      uid,
    ).orderBy('createdAt', descending: false).snapshots().map((snapshot) {
      return snapshot.docs.map(TaskModel.fromDocument).toList();
    });
  }

  Future<void> addTask(String uid, TaskModel task) async {
    await _tasksRef(uid).add(task.toFirestore());
  }

  Future<void> updateCompletion({
    required String uid,
    required String taskId,
    required bool isCompleted,
  }) async {
    await _tasksRef(
      uid,
    ).doc(taskId).update({'done': isCompleted, 'isCompleted': isCompleted});
  }

  Future<void> deleteTask(String uid, String taskId) async {
    await _tasksRef(uid).doc(taskId).delete();
  }

  Future<bool> hasAnyTasks(String uid) async {
    final snapshot = await _tasksRef(uid).limit(1).get();
    return snapshot.docs.isNotEmpty;
  }

  Future<void> createStarterTasks(String uid) async {
    final batch = _firestore.batch();
    for (final task in _starterTasks()) {
      batch.set(_tasksRef(uid).doc(), task.toFirestore());
    }
    await batch.commit();
  }

  static List<TaskModel> _starterTasks() {
    final now = DateTime.now();
    return [
      TaskModel(
        id: '',
        title: 'Morning exercise',
        priority: 'High',
        category: 'Personal',
        isCompleted: false,
        createdAt: now,
      ),
      TaskModel(
        id: '',
        title: 'Review lecture notes',
        priority: 'Medium',
        category: 'Study',
        isCompleted: false,
        createdAt: now.add(const Duration(milliseconds: 1)),
      ),
      TaskModel(
        id: '',
        title: 'Complete assignment',
        priority: 'High',
        category: 'College',
        isCompleted: false,
        createdAt: now.add(const Duration(milliseconds: 2)),
      ),
    ];
  }
}
