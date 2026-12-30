import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/note_item.dart';
import '../models/subject.dart';
import '../providers/note_provider.dart';
import '../providers/subject_provider.dart';
import '../utils/app_theme.dart';

/// Modern Editorial Bottom Sheet for creating or editing a Sticky Note / Quick Note.
class NoteEditorModal extends StatefulWidget {
  final NoteItem? initialNote;

  const NoteEditorModal({super.key, this.initialNote});

  static Future<void> show(BuildContext context, {NoteItem? initialNote}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NoteEditorModal(initialNote: initialNote),
    );
  }

  @override
  State<NoteEditorModal> createState() => _NoteEditorModalState();
}

class _NoteEditorModalState extends State<NoteEditorModal> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  final TextEditingController _checklistInputController =
      TextEditingController();

  late String _colorKey;
  late String _category;
  String? _subjectId;
  late bool _isPinned;
  late List<NoteChecklistItem> _checklist;

  @override
  void initState() {
    super.initState();
    final note = widget.initialNote;
    if (note != null) {
      _titleController = TextEditingController(text: note.title);
      _contentController = TextEditingController(text: note.content);
      _colorKey = note.colorKey;
      _category = note.category;
      _subjectId = note.subjectId;
      _isPinned = note.isPinned;
      _checklist = List<NoteChecklistItem>.from(note.checklist);
    } else {
      _titleController = TextEditingController();
      _contentController = TextEditingController();
      _colorKey = 'amber';
      _category = 'Umum';
      _subjectId = null;
      _isPinned = false;
      _checklist = [];
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _checklistInputController.dispose();
    super.dispose();
  }

  void _addChecklistItem() {
    final text = _checklistInputController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _checklist.add(
        NoteChecklistItem(
          id: const Uuid().v4(),
          text: text,
        ),
      );
      _checklistInputController.clear();
    });
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trimRight();

    if (title.isEmpty && content.trim().isEmpty && _checklist.isEmpty) {
      AppTheme.showEditorialSnackBar(
        context,
        message: 'Isi judul, catatan, atau minimal 1 item checklist.',
      );
      return;
    }

    final noteProvider = Provider.of<NoteProvider>(context, listen: false);
    if (widget.initialNote != null) {
      await noteProvider.updateNote(
        widget.initialNote!.copyWith(
          title: title,
          content: content,
          checklist: _checklist,
          colorKey: _colorKey,
          category: _category,
          subjectId: _subjectId,
          clearSubjectId: _subjectId == null,
          isPinned: _isPinned,
        ),
      );
    } else {
      await noteProvider.addNote(
        title: title,
        content: content,
        checklist: _checklist,
        colorKey: _colorKey,
        category: _category,
        subjectId: _subjectId,
        isPinned: _isPinned,
      );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol = isDark ? const Color(0xFF15171E) : AppTheme.lightSurface;
    final borderCol = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    final textPrimary =
        isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textSecondary =
        isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;

    final palette = NoteColorPalette.resolve(_colorKey);
    final noteBg = isDark ? palette.darkSurface : palette.lightSurface;
    final accent = palette.accent;

    List<Subject> subjects = const [];
    try {
      subjects = Provider.of<SubjectProvider>(context).subjects;
    } catch (_) {}

    final screenHeight = MediaQuery.sizeOf(context).height;
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomSafeInset = AppTheme.bottomSystemAndKeyboardInset(context);
    final maxModalHeight =
        (screenHeight - topPadding - 28).clamp(0.0, screenHeight * 0.92);

    return Material(
      color: Colors.transparent,
      child: SafeArea(
        top: true,
        bottom: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxModalHeight),
          child: Container(
            decoration: BoxDecoration(
              color: bgCol,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(22)),
              border: Border(
                top: BorderSide(color: borderCol, width: 1),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.15),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            padding: EdgeInsets.only(
              top: 10,
              left: 16,
              right: 16,
              bottom: bottomSafeInset,
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag Handle
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: textSecondary.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Header Row
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(
                          Icons.sticky_note_2_rounded,
                          size: 18,
                          color: accent,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.initialNote != null
                              ? 'Edit Sticky Note'
                              : 'Sticky Note Baru',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: _isPinned ? 'Lepas Sematan' : 'Sematkan',
                        onPressed: () => setState(() => _isPinned = !_isPinned),
                        icon: Icon(
                          _isPinned
                              ? Icons.push_pin_rounded
                              : Icons.push_pin_outlined,
                          size: 19,
                          color: _isPinned ? accent : textSecondary,
                        ),
                      ),
                      if (widget.initialNote != null)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Hapus Catatan',
                          onPressed: () async {
                            final noteProv = Provider.of<NoteProvider>(
                              context,
                              listen: false,
                            );
                            final navigator = Navigator.of(context);
                            final parentContext = navigator.context;
                            final removed = await noteProv
                                .deleteNote(widget.initialNote!.id);
                            if (!mounted) return;
                            navigator.pop();
                            if (removed != null && parentContext.mounted) {
                              AppTheme.showEditorialSnackBar(
                                parentContext,
                                message: '🗑️ Catatan dihapus',
                                actionLabel: 'Urungkan',
                                onAction: () => noteProv.restoreNote(removed),
                              );
                            }
                          },
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 19,
                            color: AppTheme.urgentRose,
                          ),
                        ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close, size: 19, color: textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Tinted Sticky Note Canvas (Title + Freeform Note Content)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                    decoration: BoxDecoration(
                      color: noteBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: accent.withValues(alpha: isDark ? 0.35 : 0.45),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _titleController,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            hintText: 'Judul singkat (opsional)...',
                            hintStyle: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: textSecondary.withValues(alpha: 0.7),
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 4),
                          ),
                        ),
                        Divider(
                          color: accent.withValues(alpha: 0.18),
                          height: 10,
                        ),
                        TextField(
                          controller: _contentController,
                          minLines: 3,
                          maxLines: 7,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            color: textPrimary,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            hintText:
                                'Tulis catatan cepat, pengumuman dosen, ide, atau pengingat...',
                            hintStyle: TextStyle(
                              fontSize: 13,
                              color: textSecondary.withValues(alpha: 0.7),
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 4),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Color Palette Picker Row
                  Row(
                    children: [
                      Text(
                        'WARNA KERTAS',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.9,
                          color: textSecondary,
                        ),
                      ),
                      const Spacer(),
                      ...NoteColorPalette.presets.map((preset) {
                        final isSelected = preset.key == _colorKey;
                        return GestureDetector(
                          onTap: () => setState(() => _colorKey = preset.key),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            margin: const EdgeInsets.only(left: 7),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: preset.accent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? textPrimary
                                    : Colors.transparent,
                                width: 2,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color:
                                            preset.accent.withValues(alpha: 0.4),
                                        blurRadius: 6,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        );
                      }),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Category & Subject Row
                  Text(
                    'KATEGORI',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                      color: textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: NoteItem.defaultCategories.map((cat) {
                      final isSelected = _category == cat;
                      return GestureDetector(
                        onTap: () => setState(() => _category = cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? accent.withValues(alpha: isDark ? 0.22 : 0.14)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: isSelected ? accent : borderCol,
                              width: isSelected ? 1.1 : 0.8,
                            ),
                          ),
                          child: Text(
                            cat,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected ? accent : textSecondary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  if (subjects.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String?>(
                      isExpanded: true,
                      value: subjects.any((s) => s.id == _subjectId)
                          ? _subjectId
                          : null,
                      style: TextStyle(fontSize: 12.5, color: textPrimary),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: isDark
                            ? AppTheme.darkSurfaceElevated
                            : AppTheme.lightBorderSubtle,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                          borderSide: BorderSide(color: borderCol, width: 0.8),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                          borderSide: BorderSide(color: borderCol, width: 0.8),
                        ),
                      ),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(
                            'Tanpa Mata Kuliah (Catatan Umum)',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: textSecondary,
                            ),
                          ),
                        ),
                        ...subjects.map(
                          (sub) => DropdownMenuItem<String?>(
                            value: sub.id,
                            child: Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: sub.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    sub.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) => setState(() => _subjectId = val),
                    ),
                  ],

                  const SizedBox(height: 12),

                  // Optional Checklist Section
                  Text(
                    'CHECKLIST CEPAT (OPSIONAL)',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                      color: textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (_checklist.isNotEmpty) ...[
                    Column(
                      children: _checklist.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final item = entry.value;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppTheme.darkSurfaceElevated
                                : AppTheme.lightBorderSubtle,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _checklist[idx] =
                                        item.copyWith(isDone: !item.isDone);
                                  });
                                },
                                child: Icon(
                                  item.isDone
                                      ? Icons.check_box_rounded
                                      : Icons.check_box_outline_blank_rounded,
                                  size: 17,
                                  color: item.isDone ? accent : textSecondary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item.text,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: item.isDone
                                        ? textSecondary
                                        : textPrimary,
                                    decoration: item.isDone
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () =>
                                    setState(() => _checklist.removeAt(idx)),
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 15,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _checklistInputController,
                          style: TextStyle(fontSize: 12.5, color: textPrimary),
                          decoration: InputDecoration(
                            isDense: true,
                            filled: true,
                            fillColor: isDark
                                ? AppTheme.darkSurfaceElevated
                                : AppTheme.lightBorderSubtle,
                            hintText: '+ Tambah item checklist (mis: Bawa KTM)',
                            hintStyle: TextStyle(
                              fontSize: 12,
                              color: textSecondary,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(9),
                              borderSide:
                                  BorderSide(color: borderCol, width: 0.8),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(9),
                              borderSide:
                                  BorderSide(color: borderCol, width: 0.8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 9,
                            ),
                          ),
                          onSubmitted: (_) => _addChecklistItem(),
                        ),
                      ),
                      const SizedBox(width: 6),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          side: BorderSide(color: borderCol),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        onPressed: _addChecklistItem,
                        child: const Text(
                          'Tambah',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Save CTA Button
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      child: Text(
                        widget.initialNote != null
                            ? 'Simpan Perubahan'
                            : 'Tempel Sticky Note',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
