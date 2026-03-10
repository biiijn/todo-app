// lib/controllers/task_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/todo_model.dart';
import '../services/database_service.dart';
import 'package:uuid/uuid.dart';

enum TaskFilter { all, active, completed }

class TaskController extends GetxController {
  final DatabaseService _dbService = DatabaseService();
  final _uuid = const Uuid();

  final RxList<TodoItem> _allTasks = <TodoItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final Rx<TaskFilter> currentFilter = TaskFilter.all.obs;

  List<TodoItem> get filteredTasks {
    switch (currentFilter.value) {
      case TaskFilter.active:
        return _allTasks.where((t) => !t.isCompleted).toList();
      case TaskFilter.completed:
        return _allTasks.where((t) => t.isCompleted).toList();
      case TaskFilter.all:
        return _allTasks.toList();
    }
  }

  int get totalCount => _allTasks.length;
  int get activeCount => _allTasks.where((t) => !t.isCompleted).length;
  int get completedCount => _allTasks.where((t) => t.isCompleted).length;

  void setFilter(TaskFilter filter) {
    currentFilter.value = filter;
  }

  Future<void> fetchTasks() async {
    try {
      isLoading.value = true;
      final tasks = await _dbService.fetchTasks();
      _allTasks.assignAll(tasks);
    } catch (e) {
      final message = e is DatabaseServiceException
          ? e.message
          : 'Failed to load tasks. Please try again.';
      Get.snackbar(
        'Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addTask({
    required String title,
    String description = '',
    String priority = 'medium',
  }) async {
    if (title.trim().isEmpty) return;
    try {
      isSubmitting.value = true;
      final task = TodoItem(
        id: _uuid.v4(),
        title: title.trim(),
        description: description.trim(),
        createdAt: DateTime.now(),
        priority: priority,
      );
      final savedTask = await _dbService.addTask(task);
      _allTasks.insert(0, savedTask);
      Get.back(); // Close the bottom sheet
      Get.snackbar(
        '✓ Task Added',
        '"${savedTask.title}" added successfully.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      final message = e is DatabaseServiceException
          ? e.message
          : 'Failed to add task. Please try again.';
      Get.snackbar(
        'Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> updateTask(TodoItem updatedTask) async {
    try {
      isSubmitting.value = true;
      await _dbService.updateTask(updatedTask);
      final index = _allTasks.indexWhere((t) => t.id == updatedTask.id);
      if (index != -1) {
        _allTasks[index] = updatedTask;
        _allTasks.refresh();
      }
      Get.back(); // Close the bottom sheet
      Get.snackbar(
        '✓ Task Updated',
        '"${updatedTask.title}" updated successfully.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      final message = e is DatabaseServiceException
          ? e.message
          : 'Failed to update task. Please try again.';
      Get.snackbar(
        'Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> toggleComplete(TodoItem task) async {
    final index = _allTasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;

    // Optimistic update
    _allTasks[index] = task.copyWith(isCompleted: !task.isCompleted);
    _allTasks.refresh();

    try {
      await _dbService.toggleTaskCompletion(_allTasks[index]);
    } catch (e) {
      // Revert on failure
      _allTasks[index] = task;
      _allTasks.refresh();
      final message = e is DatabaseServiceException
          ? e.message
          : 'Failed to update task status.';
      Get.snackbar(
        'Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> deleteTask(String taskId) async {
    final index = _allTasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;

    final removedTask = _allTasks[index];
    // Optimistic removal
    _allTasks.removeAt(index);

    try {
      await _dbService.deleteTask(taskId);
      Get.snackbar(
        'Task Deleted',
        '"${removedTask.title}" was removed.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        mainButton: TextButton(
          onPressed: () {
            // Undo: re-add the task
            _allTasks.insert(index, removedTask);
            _dbService.addTask(removedTask);
          },
          child: const Text('UNDO', style: TextStyle(color: Colors.white)),
        ),
      );
    } catch (e) {
      // Revert on failure
      _allTasks.insert(index, removedTask);
      final message = e is DatabaseServiceException
          ? e.message
          : 'Failed to delete task. Please try again.';
      Get.snackbar(
        'Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void clearTasks() {
    _allTasks.clear();
  }
}
