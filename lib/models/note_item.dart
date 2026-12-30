import 'package:flutter/material.dart';

/// Individual checklist item embedded inside a [NoteItem].
class NoteChecklistItem {
  final String id;
  final String text;
  final bool isDone;

  const NoteChecklistItem({
    required this.id,
    required this.text,
    this.isDone = false,
  });

  NoteChecklistItem copyWith({
    String? id,
    String? text,
    bool? isDone,
  }) {
    return NoteChecklistItem(
      id: id ?? this.id,
      text: text ?? this.text,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'isDone': isDone,
    };
  }

  factory NoteChecklistItem.fromMap(Map<dynamic, dynamic> map) {
    return NoteChecklistItem(
      id: map['id']?.toString() ?? '',
      text: map['text']?.toString() ?? '',
      isDone: map['isDone'] == true,
    );
  }
}

/// Editorial Sticky Note / Quick Note color preset.
class NoteColorPalette {
  final String key;
  final String label;
  final Color accent;
  final Color darkSurface;
  final Color lightSurface;

  const NoteColorPalette({
    required this.key,
    required this.label,
    required this.accent,
    required this.darkSurface,
    required this.lightSurface,
  });

  static const List<NoteColorPalette> presets = [
    NoteColorPalette(
      key: 'amber',
      label: 'Kuning Hangat',
      accent: Color(0xFFF59E0B),
      darkSurface: Color(0xFF241E12),
      lightSurface: Color(0xFFFEF9E7),
    ),
    NoteColorPalette(
      key: 'cobalt',
      label: 'Biru Fokus',
      accent: Color(0xFF3B82F6),
      darkSurface: Color(0xFF141D2D),
      lightSurface: Color(0xFFEFF6FF),
    ),
    NoteColorPalette(
      key: 'sage',
      label: 'Hijau Tenang',
      accent: Color(0xFF10B981),
      darkSurface: Color(0xFF12231E),
      lightSurface: Color(0xFFECFDF5),
    ),
    NoteColorPalette(
      key: 'rose',
      label: 'Merah Muda',
      accent: Color(0xFFF43F5E),
      darkSurface: Color(0xFF28161C),
      lightSurface: Color(0xFFFFF1F2),
    ),
    NoteColorPalette(
      key: 'violet',
      label: 'Ungu Ide',
      accent: Color(0xFF8B5CF6),
      darkSurface: Color(0xFF1D182B),
      lightSurface: Color(0xFFF5F3FF),
    ),
    NoteColorPalette(
      key: 'slate',
      label: 'Netral',
      accent: Color(0xFF64748B),
      darkSurface: Color(0xFF1B1D24),
      lightSurface: Color(0xFFF8FAFC),
    ),
  ];

  static NoteColorPalette resolve(String key) {
    for (final preset in presets) {
      if (preset.key == key) return preset;
    }
    return presets.first;
  }
}

/// Offline-first Sticky Note / Quick Note model supporting freeform text,
/// interactive checklists, subject tagging, color palettes, and pinning.
class NoteItem {
  static const List<String> defaultCategories = [
    'Umum',
    'Kuliah',
    'Ide',
    'Daftar',
  ];

  final String id;
  final String title;
  final String content;
  final List<NoteChecklistItem> checklist;
  final String colorKey;
  final String category;
  final String? subjectId;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime updatedAt;

  const NoteItem({
    required this.id,
    this.title = '',
    this.content = '',
    this.checklist = const [],
    this.colorKey = 'amber',
    this.category = 'Umum',
    this.subjectId,
    this.isPinned = false,
    required this.createdAt,
    required this.updatedAt,
  });

  NoteColorPalette get palette => NoteColorPalette.resolve(colorKey);

  bool get hasChecklist => checklist.isNotEmpty;

  int get completedChecklistCount =>
      checklist.where((item) => item.isDone).length;

  NoteItem copyWith({
    String? id,
    String? title,
    String? content,
    List<NoteChecklistItem>? checklist,
    String? colorKey,
    String? category,
    String? subjectId,
    bool clearSubjectId = false,
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NoteItem(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      checklist: checklist ?? this.checklist,
      colorKey: colorKey ?? this.colorKey,
      category: category ?? this.category,
      subjectId: clearSubjectId ? null : (subjectId ?? this.subjectId),
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'checklist': checklist.map((c) => c.toMap()).toList(),
      'colorKey': colorKey,
      'category': category,
      'subjectId': subjectId,
      'isPinned': isPinned,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory NoteItem.fromMap(Map<dynamic, dynamic> map) {
    final rawChecklist = map['checklist'];
    final checklistItems = <NoteChecklistItem>[];
    if (rawChecklist is List) {
      for (final entry in rawChecklist) {
        if (entry is Map) {
          checklistItems.add(NoteChecklistItem.fromMap(entry));
        }
      }
    }

    final now = DateTime.now();
    return NoteItem(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      content: map['content']?.toString() ?? '',
      checklist: checklistItems,
      colorKey: map['colorKey']?.toString() ?? 'amber',
      category: map['category']?.toString() ?? 'Umum',
      subjectId: map['subjectId']?.toString(),
      isPinned: map['isPinned'] == true,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? now
          : now,
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'].toString()) ?? now
          : now,
    );
  }
}
