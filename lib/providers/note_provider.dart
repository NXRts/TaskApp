import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/note_item.dart';
import '../services/storage_service.dart';

/// State manager for Sticky Notes & Quick Notes board (`NotesScreen`).
class NoteProvider with ChangeNotifier {
  final StorageService _storageService;
  List<NoteItem> _notes = [];

  String _searchQuery = '';
  String? _filterCategory; // null = all, or 'Disematkan', or category label
  bool _isGridView = true;

  NoteProvider(this._storageService) {
    loadNotes();
  }

  List<NoteItem> get allNotes => _notes;
  String get searchQuery => _searchQuery;
  String? get filterCategory => _filterCategory;
  bool get isGridView => _isGridView;

  int get totalCount => _notes.length;
  int get pinnedCount => _notes.where((n) => n.isPinned).length;

  void loadNotes() {
    _notes = _storageService.getNotes();
    _sortNotes();
    notifyListeners();
  }

  void _sortNotes() {
    _notes.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  void setFilterCategory(String? category) {
    _filterCategory = category;
    notifyListeners();
  }

  void toggleViewMode() {
    _isGridView = !_isGridView;
    notifyListeners();
  }

  List<NoteItem> get filteredNotes {
    return _notes.where((note) {
      if (_filterCategory == 'Disematkan' && !note.isPinned) {
        return false;
      } else if (_filterCategory != null &&
          _filterCategory != 'Disematkan' &&
          note.category != _filterCategory) {
        return false;
      }

      if (_searchQuery.isNotEmpty) {
        final inTitle = note.title.toLowerCase().contains(_searchQuery);
        final inContent = note.content.toLowerCase().contains(_searchQuery);
        final inCategory = note.category.toLowerCase().contains(_searchQuery);
        final inChecklist = note.checklist.any(
          (c) => c.text.toLowerCase().contains(_searchQuery),
        );
        if (!inTitle && !inContent && !inCategory && !inChecklist) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  Future<NoteItem> addNote({
    String title = '',
    String content = '',
    List<NoteChecklistItem> checklist = const [],
    String colorKey = 'amber',
    String category = 'Umum',
    String? subjectId,
    bool isPinned = false,
  }) async {
    final now = DateTime.now();
    final note = NoteItem(
      id: const Uuid().v4(),
      title: title.trim(),
      content: content.trimRight(),
      checklist: checklist,
      colorKey: colorKey,
      category: category,
      subjectId: subjectId,
      isPinned: isPinned,
      createdAt: now,
      updatedAt: now,
    );
    _notes.insert(0, note);
    _sortNotes();
    notifyListeners();
    await _storageService.saveNotes(_notes);
    return note;
  }

  Future<void> updateNote(NoteItem updated) async {
    final index = _notes.indexWhere((n) => n.id == updated.id);
    if (index == -1) return;
    _notes[index] = updated.copyWith(updatedAt: DateTime.now());
    _sortNotes();
    notifyListeners();
    await _storageService.saveNotes(_notes);
  }

  Future<NoteItem?> deleteNote(String id) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index == -1) return null;
    final removed = _notes.removeAt(index);
    notifyListeners();
    await _storageService.saveNotes(_notes);
    return removed;
  }

  Future<void> restoreNote(NoteItem note) async {
    if (_notes.any((n) => n.id == note.id)) return;
    _notes.add(note);
    _sortNotes();
    notifyListeners();
    await _storageService.saveNotes(_notes);
  }

  Future<void> togglePin(String id) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index == -1) return;
    final current = _notes[index];
    _notes[index] = current.copyWith(
      isPinned: !current.isPinned,
      updatedAt: DateTime.now(),
    );
    _sortNotes();
    notifyListeners();
    await _storageService.saveNotes(_notes);
  }

  Future<void> toggleChecklistItem(String noteId, String itemId) async {
    final index = _notes.indexWhere((n) => n.id == noteId);
    if (index == -1) return;
    final current = _notes[index];
    final updatedChecklist = current.checklist.map((item) {
      if (item.id == itemId) {
        return item.copyWith(isDone: !item.isDone);
      }
      return item;
    }).toList();

    _notes[index] = current.copyWith(
      checklist: updatedChecklist,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _storageService.saveNotes(_notes);
  }
}
