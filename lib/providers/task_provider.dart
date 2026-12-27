import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../models/subtask.dart';
import '../services/storage_service.dart';
import '../services/task_reminder_service.dart';
import '../services/task_attachment_service.dart';

enum TaskFilterStatus { all, today, upcoming, overdue, completed }

enum TaskSortOption { deadlineAsc, priorityDesc, titleAsc, newest }

class TaskProvider with ChangeNotifier {
  final StorageService _storageService;
  List<TaskItem> _tasks = [];
  
  TaskFilterStatus _filterStatus = TaskFilterStatus.all;
  TaskSortOption _sortOption = TaskSortOption.deadlineAsc;
  TaskCategory? _filterCategory; // null = all
  String? _selectedSubjectId;
  TaskType? _filterTaskType; // null = all
  String _searchQuery = '';
  String? _pendingFocusTaskId;

  TaskProvider(this._storageService) {
    loadTasks();
    syncReminders();
  }

  List<TaskItem> get allTasks => _tasks;
  TaskFilterStatus get filterStatus => _filterStatus;
  TaskSortOption get sortOption => _sortOption;
  TaskCategory? get filterCategory => _filterCategory;
  String? get selectedSubjectId => _selectedSubjectId;
  TaskType? get filterTaskType => _filterTaskType;
  String get searchQuery => _searchQuery;
  String? get pendingFocusTaskId => _pendingFocusTaskId;

  bool get hasActiveContextualFilters =>
      _selectedSubjectId != null || _filterTaskType != null;

  /// Sets a task ID to be preselected in the Pomodoro Focus tab and notifies listeners.
  void requestFocusOnTask(String taskId) {
    _pendingFocusTaskId = taskId;
    notifyListeners();
  }

  /// Consumes and clears any pending focus task ID.
  String? consumePendingFocusTaskId() {
    final id = _pendingFocusTaskId;
    _pendingFocusTaskId = null;
    return id;
  }

  void loadTasks() {
    _tasks = _storageService.getTasks();
    notifyListeners();
  }

  TaskItem? getTaskById(String? id) {
    if (id == null) return null;
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  // --- FILTERS & SEARCH ---
  void setFilterStatus(TaskFilterStatus status) {
    _filterStatus = status;
    notifyListeners();
  }

  void setSortOption(TaskSortOption sort) {
    _sortOption = sort;
    notifyListeners();
  }

  void setFilterCategory(TaskCategory? category) {
    _filterCategory = category;
    if (category == TaskCategory.personal) {
      _selectedSubjectId = null;
      _filterTaskType = null;
    }
    notifyListeners();
  }

  void setSelectedSubjectId(String? subjectId) {
    _selectedSubjectId = subjectId;
    notifyListeners();
  }

  void setFilterTaskType(TaskType? taskType) {
    _filterTaskType = taskType;
    notifyListeners();
  }

  void clearContextualFilters() {
    if (_selectedSubjectId == null && _filterTaskType == null) return;
    _selectedSubjectId = null;
    _filterTaskType = null;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.toLowerCase().trim();
    notifyListeners();
  }

  bool _matchesStatusAndSearch(
    TaskItem task,
    DateTime todayStart,
    DateTime todayEnd,
  ) {
    if (_filterCategory != null && task.category != _filterCategory) {
      return false;
    }

    if (_searchQuery.isNotEmpty) {
      final titleMatch = task.title.toLowerCase().contains(_searchQuery);
      final descMatch = task.description.toLowerCase().contains(_searchQuery);
      if (!titleMatch && !descMatch) return false;
    }

    switch (_filterStatus) {
      case TaskFilterStatus.all:
        return true;
      case TaskFilterStatus.today:
        return !task.isCompleted &&
            task.dueDate.isAfter(todayStart.subtract(const Duration(seconds: 1))) &&
            task.dueDate.isBefore(todayEnd.add(const Duration(seconds: 1)));
      case TaskFilterStatus.upcoming:
        return !task.isCompleted && task.dueDate.isAfter(todayEnd);
      case TaskFilterStatus.overdue:
        return task.isOverdue;
      case TaskFilterStatus.completed:
        return task.isCompleted;
    }
  }

  /// Counts tasks matching [subjectId] (or all subjects when `null`) while
  /// respecting active category, search query, status tab, and selected TaskType.
  int countTasksForSubjectOption(String? subjectId) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return _tasks.where((task) {
      if (subjectId != null && task.subjectId != subjectId) return false;
      if (_filterTaskType != null && task.taskType != _filterTaskType) {
        return false;
      }
      return _matchesStatusAndSearch(task, todayStart, todayEnd);
    }).length;
  }

  /// Counts tasks matching [taskType] (or all types when `null`) while
  /// respecting active category, search query, status tab, and selected Subject.
  int countTasksForTaskTypeOption(TaskType? taskType) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return _tasks.where((task) {
      if (_selectedSubjectId != null && task.subjectId != _selectedSubjectId) {
        return false;
      }
      if (taskType != null && task.taskType != taskType) return false;
      return _matchesStatusAndSearch(task, todayStart, todayEnd);
    }).length;
  }

  List<TaskItem> get filteredTasks {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final filtered = _tasks.where((task) {
      // Subject filter
      if (_selectedSubjectId != null && task.subjectId != _selectedSubjectId) {
        return false;
      }

      // TaskType filter
      if (_filterTaskType != null && task.taskType != _filterTaskType) {
        return false;
      }

      return _matchesStatusAndSearch(task, todayStart, todayEnd);
    }).toList();

    // Apply sorting
    filtered.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      switch (_sortOption) {
        case TaskSortOption.deadlineAsc:
          return a.dueDate.compareTo(b.dueDate);
        case TaskSortOption.priorityDesc:
          return b.priority.index.compareTo(a.priority.index);
        case TaskSortOption.titleAsc:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case TaskSortOption.newest:
          return b.createdAt.compareTo(a.createdAt);
      }
    });

    return filtered;
  }

  // --- METRICS / STATS ---
  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get pendingCount => _tasks.where((t) => !t.isCompleted).length;
  int get overdueCount => _tasks.where((t) => t.isOverdue).length;
  int get dueTodayCount => _tasks.where((t) => t.isDueToday).length;

  double get completionRate {
    if (_tasks.isEmpty) return 0.0;
    return completedCount / totalCount;
  }

  List<TaskItem> get criticalDeadlines {
    final now = DateTime.now();
    final threshold = now.add(const Duration(hours: 24));
    return _tasks.where((t) => !t.isCompleted && t.dueDate.isBefore(threshold)).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }

  List<TaskItem> getTasksForSubject(String subjectId) {
    return _tasks.where((t) => t.subjectId == subjectId).toList();
  }

  List<TaskItem> getTasksForDate(DateTime date) {
    return _tasks.where((t) {
      return t.dueDate.year == date.year &&
          t.dueDate.month == date.month &&
          t.dueDate.day == date.day;
    }).toList();
  }

  String? _getSubjectName(String? subjectId) {
    if (subjectId == null) return null;
    final subjects = _storageService.getSubjects();
    try {
      return subjects.firstWhere((s) => s.id == subjectId).name;
    } catch (_) {
      return null;
    }
  }

  Future<void> syncReminders() async {
    final subjects = _storageService.getSubjects();
    final subjectMap = {for (var s in subjects) s.id: s.name};
    await TaskReminderService.instance.syncAllTaskReminders(_tasks, subjectMap);
  }

  // --- CRUD ACTIONS ---
  Future<void> addTask(TaskItem task) async {
    _tasks.add(task);
    await _storageService.saveTask(task);
    await TaskReminderService.instance.scheduleTaskReminders(
      task,
      subjectName: _getSubjectName(task.subjectId),
    );
    loadTasks();
  }

  Future<void> updateTask(TaskItem task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      await _storageService.saveTask(task);
      await TaskReminderService.instance.scheduleTaskReminders(
        task,
        subjectName: _getSubjectName(task.subjectId),
      );
      loadTasks();
    }
  }

  /// Reschedules a task's deadline to [newDueDate] and refreshes its deadline alarms.
  Future<void> rescheduleTask(String id, DateTime newDueDate) async {
    final task = getTaskById(id);
    if (task == null) return;
    await updateTask(task.copyWith(dueDate: newDueDate));
  }

  Future<void> deleteTask(String id) async {
    final task = getTaskById(id);
    if (task != null) {
      for (final att in task.attachments) {
        await TaskAttachmentService.deleteAttachment(att);
      }
    }
    _tasks.removeWhere((t) => t.id == id);
    await _storageService.deleteTask(id);
    await TaskReminderService.instance.cancelTaskReminders(id);
    notifyListeners();
  }

  Future<void> addAttachmentToTask(String taskId, String attachmentPath) async {
    final task = getTaskById(taskId);
    if (task != null && !task.attachments.contains(attachmentPath)) {
      final updatedAttachments = List<String>.from(task.attachments)..add(attachmentPath);
      final updated = task.copyWith(attachments: updatedAttachments);
      await updateTask(updated);
    }
  }

  Future<void> removeAttachmentFromTask(String taskId, String attachmentPath) async {
    final task = getTaskById(taskId);
    if (task != null && task.attachments.contains(attachmentPath)) {
      final updatedAttachments = List<String>.from(task.attachments)..remove(attachmentPath);
      final updated = task.copyWith(attachments: updatedAttachments);
      await updateTask(updated);
      await TaskAttachmentService.deleteAttachment(attachmentPath);
    }
  }

  Future<void> toggleTaskStatus(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final task = _tasks[index];
      final newStatus = !task.isCompleted;
      task.isCompleted = newStatus;
      task.completedAt = newStatus ? DateTime.now() : null;
      
      // If completed, mark all subtasks completed too
      if (newStatus) {
        for (var sub in task.subtasks) {
          sub.isCompleted = true;
        }
        await TaskReminderService.instance.cancelTaskReminders(id);
      } else {
        await TaskReminderService.instance.scheduleTaskReminders(
          task,
          subjectName: _getSubjectName(task.subjectId),
        );
      }

      await _storageService.saveTask(task);
      loadTasks();
    }
  }

  Future<void> toggleSubTask(String taskId, String subTaskId) async {
    final taskIndex = _tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex != -1) {
      final task = _tasks[taskIndex];
      final subIndex = task.subtasks.indexWhere((s) => s.id == subTaskId);
      if (subIndex != -1) {
        task.subtasks[subIndex].isCompleted = !task.subtasks[subIndex].isCompleted;
        
        // Auto mark parent task completed if all subtasks are checked
        if (task.subtasks.isNotEmpty &&
            task.subtasks.every((s) => s.isCompleted)) {
          task.isCompleted = true;
          task.completedAt = DateTime.now();
        } else if (task.isCompleted &&
            task.subtasks.any((s) => !s.isCompleted)) {
          task.isCompleted = false;
          task.completedAt = null;
        }

        await _storageService.saveTask(task);
        loadTasks();
      }
    }
  }

  Future<void> addSubTask(String taskId, String title) async {
    if (title.trim().isEmpty) return;
    final taskIndex = _tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex != -1) {
      final task = _tasks[taskIndex];
      final newSub = SubTask(
        id: const Uuid().v4(),
        title: title.trim(),
        isCompleted: false,
      );
      task.subtasks.add(newSub);
      task.isCompleted = false;
      task.completedAt = null;
      await _storageService.saveTask(task);
      loadTasks();
    }
  }

  Future<void> deleteSubTask(String taskId, String subTaskId) async {
    final taskIndex = _tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex != -1) {
      final task = _tasks[taskIndex];
      task.subtasks.removeWhere((s) => s.id == subTaskId);
      await _storageService.saveTask(task);
      loadTasks();
    }
  }
}

