import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  const TaskModel({
    required this.id,
    required this.title,
    required this.priority,
    required this.category,
    required this.isCompleted,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String priority;
  final String category;
  final bool isCompleted;
  final DateTime createdAt;

  factory TaskModel.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final timestamp = data['createdAt'];

    return TaskModel(
      id: document.id,
      title: (data['title'] as String?) ?? '',
      priority: (data['priority'] as String?) ?? 'Medium',
      category: (data['category'] as String?) ?? 'Personal',
      isCompleted:
          (data['done'] as bool?) ?? (data['isCompleted'] as bool?) ?? false,
      createdAt: timestamp is Timestamp ? timestamp.toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'priority': priority,
      'category': category,
      'done': isCompleted,
      'isCompleted': isCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
