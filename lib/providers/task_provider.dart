import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../data/static_data.dart';

class TaskProvider extends ChangeNotifier {
  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  String _searchQuery = '';
  TaskStatus? _statusFilter;
  String? _assigneeFilter;

  List<TaskModel> get tasks => _filteredTasks;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  TaskStatus? get statusFilter => _statusFilter;
  String? get assigneeFilter => _assigneeFilter;

  List<TaskModel> get _filteredTasks {
    return _tasks.where((task) {
      final matchesSearch = _searchQuery.isEmpty ||
          task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          task.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          task.assigneeName.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesStatus = _statusFilter == null || task.status == _statusFilter;
      final matchesAssignee = _assigneeFilter == null || task.assigneeId == _assigneeFilter;

      return matchesSearch && matchesStatus && matchesAssignee;
    }).toList();
  }

  List<TaskModel> get myTasks => _tasks.where((t) => t.assigneeId == 'dev_1').toList();

  int get todoCount => _tasks.where((t) => t.status == TaskStatus.todo).length;
  int get inProgressCount => _tasks.where((t) => t.status == TaskStatus.inProgress).length;
  int get doneCount => _tasks.where((t) => t.status == TaskStatus.done).length;

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _tasks = List.from(StaticData.tasks);
    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(TaskStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setAssigneeFilter(String? assigneeId) {
    _assigneeFilter = assigneeId;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _statusFilter = null;
    _assigneeFilter = null;
    notifyListeners();
  }

  Future<void> addTask(TaskModel task) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _tasks.add(task);
    StaticData.tasks.add(task);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateTask(TaskModel task) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      final staticIndex = StaticData.tasks.indexWhere((t) => t.id == task.id);
      if (staticIndex != -1) {
        StaticData.tasks[staticIndex] = task;
      }
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteTask(String taskId) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _tasks.removeWhere((t) => t.id == taskId);
    StaticData.tasks.removeWhere((t) => t.id == taskId);
    _isLoading = false;
    notifyListeners();
  }

  TaskModel? getTaskById(String id) {
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }
}