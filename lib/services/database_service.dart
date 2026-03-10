// lib/services/database_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/todo_model.dart';

class DatabaseServiceException implements Exception {
  final String message;
  const DatabaseServiceException(this.message);

  @override
  String toString() => message;
}

class DatabaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw const DatabaseServiceException('Please sign in to access tasks.');
    }
    return uid;
  }

  DatabaseReference get _todosRef => _db.ref('users/$_uid/todos');

  Never _throwFirebaseError(FirebaseException e, String action) {
    if (e.code == 'permission-denied') {
      throw const DatabaseServiceException(
        'Permission denied. Update Realtime Database rules to allow each signed-in user to access /users/{uid}/todos.',
      );
    }
    if (e.code == 'network-error' || e.code == 'unavailable') {
      throw const DatabaseServiceException(
        'Network error. Check your internet connection.',
      );
    }

    final details = (e.message == null || e.message!.trim().isEmpty)
        ? e.code
        : e.message!.trim();
    throw DatabaseServiceException('$action failed: $details');
  }

  Future<List<TodoItem>> fetchTasks() async {
    try {
      final snapshot = await _todosRef.get();
      if (!snapshot.exists || snapshot.value == null) {
        return [];
      }

      if (snapshot.value is! Map) {
        return [];
      }

      final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
      final List<TodoItem> tasks = [];
      data.forEach((key, value) {
        if (value is Map) {
          tasks.add(
            TodoItem.fromJson(
              key.toString(),
              Map<dynamic, dynamic>.from(value),
            ),
          );
        }
      });

      tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return tasks;
    } on FirebaseException catch (e) {
      _throwFirebaseError(e, 'Load tasks');
    }
  }

  Future<TodoItem> addTask(TodoItem task) async {
    try {
      await _todosRef.child(task.id).set(task.toJson());
      return task;
    } on FirebaseException catch (e) {
      _throwFirebaseError(e, 'Add task');
    }
  }

  Future<void> updateTask(TodoItem task) async {
    try {
      await _todosRef.child(task.id).update(task.toJson());
    } on FirebaseException catch (e) {
      _throwFirebaseError(e, 'Update task');
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await _todosRef.child(taskId).remove();
    } on FirebaseException catch (e) {
      _throwFirebaseError(e, 'Delete task');
    }
  }

  Future<void> toggleTaskCompletion(TodoItem task) async {
    try {
      await _todosRef.child(task.id).update({'isCompleted': task.isCompleted});
    } on FirebaseException catch (e) {
      _throwFirebaseError(e, 'Update task status');
    }
  }
}
