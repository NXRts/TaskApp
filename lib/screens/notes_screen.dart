import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/note_item.dart';
import '../models/subject.dart';
import '../providers/note_provider.dart';
import '../providers/subject_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/add_task_modal.dart';
import '../widgets/note_editor_modal.dart';

/// Dedicated "Catatan & Sticky Notes" Board Screen with 2-Column Tactile Sticky
/// Notes Grid, List View, Pinning, Checklists, Search, Categories & 1-Tap
/// conversion into formal Tasks.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _copyNoteToClipboard(BuildContext context, NoteItem note) {
    final buffer = StringBuffer();
    if (note.title.isNotEmpty) {
      buffer.writeln(note.title);
    }
    if (note.content.isNotEmpty) {
      buffer.writeln(note.content);
    }
    for (final item in note.checklist) {
      buffer.writeln('${item.isDone ? "[x]" : "[ ]"} ${item.text}');
    }
    Clipboard.setData(ClipboardData(text: buffer.toString().trim()));
    AppTheme.showEditorialSnackBar(
      context,
      message: '📋 Catatan disalin ke clipboard',
    );
  }

  void _convertNoteToTask(BuildContext context, NoteItem note) {
    final derivedTitle = note.title.trim().isNotEmpty
        ? note.title.trim()
        : (note.content.trim().isNotEmpty
            ? note.content.trim().split('\n').first
            : 'Tugas dari Catatan');
    final derivedDesc = note.title.trim().isNotEmpty
        ? note.content.trim()
        : (note.content.trim().split('\n').length > 1
            ? note.content.trim().split('\n').skip(1).join('\n').trim()
            : '');
    final derivedSubtasks = note.checklist
        .where((c) => c.text.trim().isNotEmpty)
        .map((c) => c.text.trim())
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTaskModal(
        initialTitle: derivedTitle,
        initialDescription: derivedDesc,
        initialSubjectId: note.subjectId,
        initialSubtasks: derivedSubtasks,
      ),
    );
  }

  Future<void> _deleteNoteWithUndo(
    BuildContext context,
    NoteProvider noteProvider,
    NoteItem note,
  ) async {
    final removed = await noteProvider.deleteNote(note.id);
    if (!context.mounted || removed == null) return;
    final label = note.title.isNotEmpty ? '"${note.title}" ' : '';
    AppTheme.showEditorialSnackBar(
      context,
      message: '🗑️ Catatan ${label}dihapus',
      actionLabel: 'Urungkan',
      onAction: () => noteProvider.restoreNote(removed),
    );
  }

  @override
  Widget build(BuildContext context) {
    final noteProvider = Provider.of<NoteProvider>(context);
    final subjectProvider = Provider.of<SubjectProvider>(context);
    final notes = noteProvider.filteredNotes;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textSecondary =
        isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    final borderCol = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    final accentCol = isDark ? AppTheme.darkAccent : AppTheme.brandCobalt;

    final pinnedNotes = notes.where((n) => n.isPinned).toList();
    final otherNotes = notes.where((n) => !n.isPinned).toList();

    final filterTabs = <String?>[
      null,
      'Disematkan',
      ...NoteItem.defaultCategories,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan & Sticky Notes'),
        actions: [
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: noteProvider.isGridView
                ? 'Ubah ke Tampilan Daftar'
                : 'Ubah ke Papan Sticky Grid',
            icon: Icon(
              noteProvider.isGridView
                  ? Icons.view_agenda_outlined
                  : Icons.grid_view_rounded,
              size: 20,
            ),
            onPressed: () => noteProvider.toggleViewMode(),
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'notes_add_fab',
        elevation: 2,
        backgroundColor: isDark ? AppTheme.darkAccent : AppTheme.lightAccent,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        onPressed: () => NoteEditorModal.show(context),
        icon: const Icon(Icons.add_rounded, size: 20),
        label: const Text(
          'Sticky Note',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            // Search & Category Filter Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Column(
                children: [
                  Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.darkSurface
                          : AppTheme.lightSurface,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: borderCol, width: 0.8),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: noteProvider.setSearchQuery,
                      style: TextStyle(fontSize: 13, color: textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Cari catatan, pengumuman, ide, checklist...',
                        hintStyle:
                            TextStyle(fontSize: 12.5, color: textSecondary),
                        prefixIcon: Icon(
                          Icons.search,
                          size: 18,
                          color: textSecondary,
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(
                                  Icons.close,
                                  size: 16,
                                  color: textSecondary,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  noteProvider.setSearchQuery('');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    child: Row(
                      children: filterTabs.map((cat) {
                        final label = cat ?? 'Semua';
                        final isSelected = noteProvider.filterCategory == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: GestureDetector(
                            onTap: () => noteProvider.setFilterCategory(cat),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? accentCol.withValues(
                                        alpha: isDark ? 0.18 : 0.12,
                                      )
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(7),
                                border: Border.all(
                                  color: isSelected ? accentCol : borderCol,
                                  width: 0.8,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (cat == 'Disematkan') ...[
                                    Icon(
                                      Icons.push_pin_rounded,
                                      size: 12,
                                      color: isSelected
                                          ? accentCol
                                          : textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? accentCol
                                          : textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            // Notes Content Area
            Expanded(
              child: notes.isEmpty
                  ? _buildEmptyState(
                      context: context,
                      hasAnyNotes: noteProvider.totalCount > 0,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      borderCol: borderCol,
                      accentCol: accentCol,
                    )
                  : SingleChildScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (pinnedNotes.isNotEmpty) ...[
                            _buildSectionLabel(
                              'DISEMATKAN (${pinnedNotes.length})',
                              textSecondary,
                            ),
                            const SizedBox(height: 8),
                            _buildNotesLayout(
                              context: context,
                              items: pinnedNotes,
                              isGrid: noteProvider.isGridView,
                              noteProvider: noteProvider,
                              subjectProvider: subjectProvider,
                              isDark: isDark,
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                              borderCol: borderCol,
                            ),
                            if (otherNotes.isNotEmpty)
                              const SizedBox(height: 16),
                          ],
                          if (otherNotes.isNotEmpty) ...[
                            if (pinnedNotes.isNotEmpty) ...[
                              _buildSectionLabel(
                                'CATATAN LAINNYA (${otherNotes.length})',
                                textSecondary,
                              ),
                              const SizedBox(height: 8),
                            ],
                            _buildNotesLayout(
                              context: context,
                              items: otherNotes,
                              isGrid: noteProvider.isGridView,
                              noteProvider: noteProvider,
                              subjectProvider: subjectProvider,
                              isDark: isDark,
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                              borderCol: borderCol,
                            ),
                          ],
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String title, Color color) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
        color: color,
      ),
    );
  }

  Widget _buildEmptyState({
    required BuildContext context,
    required bool hasAnyNotes,
    required Color textPrimary,
    required Color textSecondary,
    required Color borderCol,
    required Color accentCol,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 80),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: accentCol.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.sticky_note_2_outlined,
                size: 28,
                color: accentCol,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              hasAnyNotes
                  ? 'Catatan tidak ditemukan'
                  : 'Papan Sticky Notes masih kosong',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasAnyNotes
                  ? 'Coba ubah kata kunci pencarian atau pilih kategori lain.'
                  : 'Simpan pengumuman dosen, ide skripsi, rumus cepat, atau daftar belanja kos tanpa memenuhi daftar tugas.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: textSecondary,
                height: 1.4,
              ),
            ),
            if (!hasAnyNotes) ...[
              const SizedBox(height: 18),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: borderCol),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ),
                onPressed: () => NoteEditorModal.show(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'Tempel Sticky Note Pertama',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNotesLayout({
    required BuildContext context,
    required List<NoteItem> items,
    required bool isGrid,
    required NoteProvider noteProvider,
    required SubjectProvider subjectProvider,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
    required Color borderCol,
  }) {
    if (!isGrid) {
      return Column(
        children: items
            .map(
              (note) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildStickyNoteCard(
                  context: context,
                  note: note,
                  noteProvider: noteProvider,
                  subject: subjectProvider.getSubjectById(note.subjectId),
                  isDark: isDark,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  borderCol: borderCol,
                  compact: false,
                ),
              ),
            )
            .toList(),
      );
    }

    // Balanced 2-column masonry-style columns for natural sticky note heights
    final leftCol = <NoteItem>[];
    final rightCol = <NoteItem>[];
    for (var i = 0; i < items.length; i++) {
      if (i.isEven) {
        leftCol.add(items[i]);
      } else {
        rightCol.add(items[i]);
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: leftCol
                .map(
                  (note) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildStickyNoteCard(
                      context: context,
                      note: note,
                      noteProvider: noteProvider,
                      subject: subjectProvider.getSubjectById(note.subjectId),
                      isDark: isDark,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      borderCol: borderCol,
                      compact: true,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            children: rightCol
                .map(
                  (note) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildStickyNoteCard(
                      context: context,
                      note: note,
                      noteProvider: noteProvider,
                      subject: subjectProvider.getSubjectById(note.subjectId),
                      isDark: isDark,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      borderCol: borderCol,
                      compact: true,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildStickyNoteCard({
    required BuildContext context,
    required NoteItem note,
    required NoteProvider noteProvider,
    required Subject? subject,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
    required Color borderCol,
    required bool compact,
  }) {
    final palette = note.palette;
    final cardBg = isDark ? palette.darkSurface : palette.lightSurface;
    final accent = palette.accent;
    final dateText = DateFormat('d MMM • HH:mm').format(note.updatedAt);

    final previewChecklist =
        compact ? note.checklist.take(4).toList() : note.checklist;
    final hiddenChecklistCount = note.checklist.length - previewChecklist.length;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent.withValues(alpha: isDark ? 0.35 : 0.45),
          width: 0.95,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => NoteEditorModal.show(context, initialNote: note),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Accent Bar + Category & Pin Badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: isDark ? 0.22 : 0.16),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        note.category,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (note.isPinned)
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Icon(
                          Icons.push_pin_rounded,
                          size: 13.5,
                          color: accent,
                        ),
                      ),
                    PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      iconSize: 16,
                      tooltip: 'Opsi Catatan',
                      icon: Icon(
                        Icons.more_horiz_rounded,
                        size: 16,
                        color: textSecondary,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      onSelected: (value) async {
                        switch (value) {
                          case 'pin':
                            await noteProvider.togglePin(note.id);
                            break;
                          case 'copy':
                            _copyNoteToClipboard(context, note);
                            break;
                          case 'task':
                            _convertNoteToTask(context, note);
                            break;
                          case 'delete':
                            await _deleteNoteWithUndo(
                              context,
                              noteProvider,
                              note,
                            );
                            break;
                        }
                      },
                      itemBuilder: (ctx) => [
                        PopupMenuItem(
                          value: 'pin',
                          child: Row(
                            children: [
                              Icon(
                                note.isPinned
                                    ? Icons.push_pin_outlined
                                    : Icons.push_pin_rounded,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                note.isPinned
                                    ? 'Lepas Sematan'
                                    : 'Sematkan di Atas',
                                style: const TextStyle(fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'copy',
                          child: Row(
                            children: [
                              Icon(Icons.copy_rounded, size: 16),
                              SizedBox(width: 8),
                              Text(
                                'Salin Teks',
                                style: TextStyle(fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'task',
                          child: Row(
                            children: [
                              Icon(Icons.add_task_rounded, size: 16),
                              SizedBox(width: 8),
                              Text(
                                'Jadikan Tugas',
                                style: TextStyle(fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline_rounded,
                                size: 16,
                                color: AppTheme.urgentRose,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Hapus',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppTheme.urgentRose,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                if (subject != null) ...[
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: subject.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          subject.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],

                if (note.title.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    note.title,
                    maxLines: compact ? 2 : 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                      height: 1.25,
                    ),
                  ),
                ],

                if (note.content.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    note.content,
                    maxLines: compact ? 5 : 8,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: textPrimary.withValues(alpha: 0.88),
                      height: 1.38,
                    ),
                  ),
                ],

                if (previewChecklist.isNotEmpty) ...[
                  const SizedBox(height: 7),
                  ...previewChecklist.map(
                    (item) => GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () =>
                          noteProvider.toggleChecklistItem(note.id, item.id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: Icon(
                                item.isDone
                                    ? Icons.check_box_rounded
                                    : Icons.check_box_outline_blank_rounded,
                                size: 14,
                                color: item.isDone ? accent : textSecondary,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                item.text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: item.isDone
                                      ? textSecondary
                                      : textPrimary,
                                  decoration: item.isDone
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (hiddenChecklistCount > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        '+$hiddenChecklistCount item lagi...',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: textSecondary,
                        ),
                      ),
                    ),
                ],

                const SizedBox(height: 8),
                Text(
                  dateText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5,
                    color: textSecondary.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
