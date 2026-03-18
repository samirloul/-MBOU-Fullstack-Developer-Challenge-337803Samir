import 'package:task_app/models/category.dart';

class Task {
  final int id;
  final String title;
  final String? description;
  final String status;
  final Category? category;

  Task({
    required this.id,
    required this.title,
    this.description,
    required this.status,
    this.category,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      status: json['status'],
      category: json['category'] != null ? Category.fromJson(json['category']) : null,
    );
  }
}
