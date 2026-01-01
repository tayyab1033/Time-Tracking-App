import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';

class TimeEntryProvider extends ChangeNotifier {
  final LocalStorage storage = LocalStorage('time_tracking_app.json');

  List<Project> _projects = [];
  List<Task> _tasks = [];
  List<TimeEntry> _timeEntries = [];

  List<Project> get projects => _projects;
  List<Task> get tasks => _tasks;
  List<TimeEntry> get timeEntries => _timeEntries;

  bool _initialized = false;
  bool get initialized => _initialized;

  Future<void> init() async {
    await storage.ready;
    _loadFromStorage();
    _initialized = true;
    notifyListeners();
  }

  void _loadFromStorage() {
    var projectsJson = storage.getItem('projects');
    if (projectsJson != null) {
      _projects = List<Project>.from(
        (projectsJson as List).map((item) => Project.fromJson(item)),
      );
    }

    var tasksJson = storage.getItem('tasks');
    if (tasksJson != null) {
      _tasks = List<Task>.from(
        (tasksJson as List).map((item) => Task.fromJson(item)),
      );
    }

    var entriesJson = storage.getItem('timeEntries');
    if (entriesJson != null) {
      _timeEntries = List<TimeEntry>.from(
        (entriesJson as List).map((item) => TimeEntry.fromJson(item)),
      );
    }
  }

  void _saveToStorage() {
    storage.setItem('projects', _projects.map((e) => e.toJson()).toList());
    storage.setItem('tasks', _tasks.map((e) => e.toJson()).toList());
    storage.setItem('timeEntries', _timeEntries.map((e) => e.toJson()).toList());
  }

  void addProject(Project project) {
    _projects.add(project);
    _saveToStorage();
    notifyListeners();
  }

  void deleteProject(String projectId) {
    _projects.removeWhere((p) => p.id == projectId);
    _tasks.removeWhere((t) => t.projectId == projectId); // Cascade delete tasks
    // Optional: cascade delete time entries or keep them? Keeping them might be safer but orphaned.
    // Let's safe delete orphaned entries for consistency.
    _timeEntries.removeWhere((e) => e.projectId == projectId);
    _saveToStorage();
    notifyListeners();
  }

  void addTask(Task task) {
    _tasks.add(task);
    _saveToStorage();
    notifyListeners();
  }

  void deleteTask(String taskId) {
    _tasks.removeWhere((t) => t.id == taskId);
    _timeEntries.removeWhere((e) => e.taskId == taskId);
    _saveToStorage();
    notifyListeners();
  }

  void addTimeEntry(TimeEntry entry) {
    _timeEntries.add(entry);
    _saveToStorage();
    notifyListeners();
  }

  void deleteTimeEntry(String entryId) {
    _timeEntries.removeWhere((e) => e.id == entryId);
    _saveToStorage();
    notifyListeners();
  }
  
  // Helper to get Project by ID
  Project? getProjectById(String id) {
    try {
      return _projects.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  // Helper to get Task by ID
  Task? getTaskById(String id) {
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }
}
