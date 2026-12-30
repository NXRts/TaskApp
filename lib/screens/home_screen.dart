import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/subject.dart';
import '../models/task.dart';
import '../providers/subject_provider.dart';
import '../providers/task_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/note_provider.dart';
import '../services/storage_service.dart';
import '../widgets/summary_card.dart';
import '../widgets/finance_home_card.dart';
import '../widgets/task_card.dart';
import '../widgets/add_task_modal.dart';
import 'notes_screen.dart';
import 'profile_settings_screen.dart';
import '../utils/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _filterScrollController = ScrollController();
  final Map<TaskFilterStatus, GlobalKey> _filterChipKeys = {
    for (final status in TaskFilterStatus.values) status: GlobalKey(),
  };

  @override
  void dispose() {
    _searchController.dispose();
    _filterScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    final subjectProvider = Provider.of<SubjectProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final profile = settingsProvider.profile;
    final subjects = subjectProvider.subjects;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textSecondary = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    final borderCol = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    final filteredTasks = taskProvider.filteredTasks;
    final now = DateTime.now();
    final formattedDate = DateFormat('EEEE, d MMMM yyyy').format(now);

    int notesCount = 0;
    try {
      notesCount = Provider.of<NoteProvider>(context).totalCount;
    } catch (_) {}

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Editorial Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top: Date & Action Icons
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            formattedDate.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              color: textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                IconButton(
                                  key: const ValueKey('home_notes_btn'),
                                  visualDensity: VisualDensity.compact,
                                  icon: Icon(
                                    Icons.sticky_note_2_outlined,
                                    size: 19.5,
                                    color: textSecondary,
                                  ),
                                  tooltip: 'Catatan & Sticky Notes',
                                  onPressed: () {
                                    NoteProvider? noteProvider;
                                    try {
                                      noteProvider = Provider.of<NoteProvider>(
                                        context,
                                        listen: false,
                                      );
                                    } catch (_) {}

                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => noteProvider != null
                                            ? const NotesScreen()
                                            : ChangeNotifierProvider<NoteProvider>(
                                                create: (_) => NoteProvider(
                                                  StorageService.instance,
                                                ),
                                                child: const NotesScreen(),
                                              ),
                                      ),
                                    );
                                  },
                                ),
                                if (notesCount > 0)
                                  Positioned(
                                    right: 4,
                                    top: 4,
                                    child: IgnorePointer(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF59E0B),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          notesCount > 99 ? '99+' : '$notesCount',
                                          style: const TextStyle(
                                            fontSize: 8.5,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                            height: 1.1,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: Icon(
                                settingsProvider.isDarkMode
                                    ? Icons.light_mode_outlined
                                    : Icons.dark_mode_outlined,
                                size: 19,
                                color: textSecondary,
                              ),
                              tooltip: 'Ganti Tema',
                              onPressed: () => settingsProvider.toggleTheme(),
                            ),
                            const SizedBox(width: 4),
                            InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ProfileSettingsScreen(),
                                  ),
                                );
                              },
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: isDark ? AppTheme.darkSurfaceElevated : AppTheme.lightBorder,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    profile.name.isNotEmpty ? profile.name[0].toUpperCase() : 'M',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 2),

                    // Greeting
                    Text(
                      profile.name,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Semester ${profile.semester} • ${profile.studyProgram}',
                      style: TextStyle(fontSize: 12.5, color: textSecondary),
                    ),

                    const SizedBox(height: 16),

                    // Daily Overview
                    const SummaryCard(),

                    const SizedBox(height: 10),

                    // FinTrack Daily Safe-to-Spend
                    const FinanceHomeCard(),

                    const SizedBox(height: 16),

                    // Sleek Minimalist Search Bar
                    Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: borderCol, width: 0.8),
                      ),
                      child: TextField(
                        controller: _searchController,
                        style: TextStyle(fontSize: 13, color: textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Cari tugas, praktikum, matkul...',
                          hintStyle: TextStyle(fontSize: 13, color: textSecondary),
                          prefixIcon: Icon(Icons.search, size: 18, color: textSecondary),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close, size: 16),
                                  onPressed: () {
                                    _searchController.clear();
                                    taskProvider.setSearchQuery('');
                                    setState(() {});
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        onChanged: (val) {
                          taskProvider.setSearchQuery(val);
                          setState(() {});
                        },
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Segmented Category Tabs & Sort Button
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 34,
                            padding: const EdgeInsets.all(2.5),
                            decoration: BoxDecoration(
                              color: isDark ? AppTheme.darkSurface : AppTheme.lightBorderSubtle,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: borderCol, width: 0.8),
                            ),
                            child: Row(
                              children: [
                                _buildSegmentItem(
                                  label: 'Semua',
                                  isSelected: taskProvider.filterCategory == null,
                                  onTap: () => taskProvider.setFilterCategory(null),
                                ),
                                _buildSegmentItem(
                                  label: 'Kuliah',
                                  isSelected: taskProvider.filterCategory == TaskCategory.academic,
                                  onTap: () => taskProvider.setFilterCategory(TaskCategory.academic),
                                ),
                                _buildSegmentItem(
                                  label: 'Pribadi',
                                  isSelected: taskProvider.filterCategory == TaskCategory.personal,
                                  onTap: () => taskProvider.setFilterCategory(TaskCategory.personal),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Sort Menu
                        PopupMenuButton<TaskSortOption>(
                          tooltip: 'Urutkan',
                          icon: Icon(Icons.swap_vert, size: 20, color: textSecondary),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          onSelected: (sort) => taskProvider.setSortOption(sort),
                          itemBuilder: (ctx) => [
                            _buildSortMenuItem(
                              TaskSortOption.deadlineAsc,
                              'Tenggat Terdekat',
                              taskProvider.sortOption == TaskSortOption.deadlineAsc,
                            ),
                            _buildSortMenuItem(
                              TaskSortOption.priorityDesc,
                              'Prioritas Tertinggi',
                              taskProvider.sortOption == TaskSortOption.priorityDesc,
                            ),
                            _buildSortMenuItem(
                              TaskSortOption.newest,
                              'Terbaru Dibuat',
                              taskProvider.sortOption == TaskSortOption.newest,
                            ),
                            _buildSortMenuItem(
                              TaskSortOption.titleAsc,
                              'Nama (A - Z)',
                              taskProvider.sortOption == TaskSortOption.titleAsc,
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Horizontal Status Filters
                    SingleChildScrollView(
                      controller: _filterScrollController,
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      child: Row(
                        children: [
                          _buildFilterChip('Semua', TaskFilterStatus.all),
                          const SizedBox(width: 6),
                          _buildFilterChip('Hari Ini', TaskFilterStatus.today),
                          const SizedBox(width: 6),
                          _buildFilterChip('Mendatang', TaskFilterStatus.upcoming),
                          const SizedBox(width: 6),
                          _buildFilterChip('Terlewat', TaskFilterStatus.overdue),
                          const SizedBox(width: 6),
                          _buildFilterChip('Selesai', TaskFilterStatus.completed),
                        ],
                      ),
                    ),

                    // Smart Subject & TaskType Filter Bar (shown for Semua & Kuliah modes)
                    if (taskProvider.filterCategory != TaskCategory.personal) ...[
                      const SizedBox(height: 8),
                      _buildSmartSubjectAndTaskTypeBar(
                        taskProvider: taskProvider,
                        subjects: subjects,
                        isDark: isDark,
                        borderCol: borderCol,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Task List Feed
            if (filteredTasks.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 40,
                          color: textSecondary.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Tidak ada tugas',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Semua tugas telah diselesaikan atau sesuaikan filter Anda.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12.5, color: textSecondary),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: borderCol),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              useSafeArea: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => const AddTaskModal(),
                            );
                          },
                          child: const Text('Buat Tugas Baru', style: TextStyle(fontSize: 13)),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final task = filteredTasks[index];
                      return TaskCard(task: task);
                    },
                    childCount: filteredTasks.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentItem({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = isDark ? AppTheme.darkSurfaceElevated : Colors.white;
    final activeText = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final inactiveText = isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? activeText : inactiveText,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, TaskFilterStatus status) {
    final taskProvider = Provider.of<TaskProvider>(context);
    final isSelected = taskProvider.filterStatus == status;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      key: _filterChipKeys[status],
      onTap: () {
        taskProvider.setFilterStatus(status);
        final chipContext = _filterChipKeys[status]?.currentContext;
        if (chipContext != null) {
          Scrollable.ensureVisible(
            chipContext,
            alignment: 0.5,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppTheme.darkAccent.withValues(alpha: 0.15) : AppTheme.lightAccent)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected
                ? (isDark ? AppTheme.darkAccent : AppTheme.lightAccent)
                : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected
                ? (isDark ? AppTheme.darkAccent : Colors.white)
                : (isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
          ),
        ),
      ),
    );
  }

  PopupMenuItem<TaskSortOption> _buildSortMenuItem(
    TaskSortOption value,
    String title,
    bool isSelected,
  ) {
    return PopupMenuItem(
      value: value,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 13)),
          if (isSelected) const Icon(Icons.check, size: 16, color: AppTheme.brandCobalt),
        ],
      ),
    );
  }

  static const List<({TaskType type, String label, IconData icon, Color color})>
      _taskTypePresets = [
    (
      type: TaskType.practice,
      label: 'Praktikum',
      icon: Icons.science_outlined,
      color: Color(0xFF10B981),
    ),
    (
      type: TaskType.quiz,
      label: 'Kuis',
      icon: Icons.quiz_outlined,
      color: Color(0xFFF59E0B),
    ),
    (
      type: TaskType.group,
      label: 'Kelompok',
      icon: Icons.groups_outlined,
      color: Color(0xFF8B5CF6),
    ),
    (
      type: TaskType.exam,
      label: 'UTS / UAS',
      icon: Icons.school_outlined,
      color: Color(0xFFEF4444),
    ),
    (
      type: TaskType.individual,
      label: 'Individu',
      icon: Icons.person_outline,
      color: Color(0xFF3B82F6),
    ),
  ];

  Widget _buildSmartSubjectAndTaskTypeBar({
    required TaskProvider taskProvider,
    required List<Subject> subjects,
    required bool isDark,
    required Color borderCol,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final accentCol = isDark ? AppTheme.darkAccent : AppTheme.brandCobalt;
    final selectedSubjectId = taskProvider.selectedSubjectId;
    final selectedTaskType = taskProvider.filterTaskType;

    Subject? selectedSubject;
    if (selectedSubjectId != null) {
      for (final s in subjects) {
        if (s.id == selectedSubjectId) {
          selectedSubject = s;
          break;
        }
      }
    }

    ({TaskType type, String label, IconData icon, Color color})? selectedPreset;
    if (selectedTaskType != null) {
      for (final p in _taskTypePresets) {
        if (p.type == selectedTaskType) {
          selectedPreset = p;
          break;
        }
      }
    }

    final surfaceBg =
        isDark ? AppTheme.darkSurface : AppTheme.lightSurface;

    return Row(
      children: [
        // 1. Compact Subject Selector Pill (fits cleanly without horizontal scroll)
        if (subjects.isNotEmpty) ...[
          Expanded(
            flex: 6,
            child: _buildCompactDropdownPill(
              isDark: isDark,
              isActive: selectedSubject != null,
              activeColor: selectedSubject?.color ?? accentCol,
              surfaceBg: surfaceBg,
              borderCol: borderCol,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
              leading: selectedSubject != null
                  ? Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: selectedSubject.color,
                        shape: BoxShape.circle,
                      ),
                    )
                  : Icon(
                      Icons.menu_book_outlined,
                      size: 13.5,
                      color: textSecondary,
                    ),
              label: selectedSubject != null
                  ? selectedSubject.name
                  : 'Semua Matkul (${subjects.length})',
              onTap: () => _showSubjectFilterSheet(
                context: context,
                subjects: subjects,
              ),
              onClear: selectedSubject != null
                  ? () => taskProvider.setSelectedSubjectId(null)
                  : null,
            ),
          ),
          const SizedBox(width: 6),
        ],

        // 2. Compact TaskType Selector Pill
        Expanded(
          flex: 5,
          child: _buildCompactDropdownPill(
            isDark: isDark,
            isActive: selectedPreset != null,
            activeColor: selectedPreset?.color ?? accentCol,
            surfaceBg: surfaceBg,
            borderCol: borderCol,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            leading: Icon(
              selectedPreset?.icon ?? Icons.sell_outlined,
              size: 13.5,
              color: selectedPreset != null
                  ? selectedPreset.color
                  : textSecondary,
            ),
            label: selectedPreset != null
                ? selectedPreset.label
                : 'Jenis Tugas',
            onTap: () => _showTaskTypeFilterSheet(context: context),
            onClear: selectedPreset != null
                ? () => taskProvider.setFilterTaskType(null)
                : null,
          ),
        ),

        // 3. Compact 1-Tap Reset Button when any contextual filter is active
        if (taskProvider.hasActiveContextualFilters) ...[
          const SizedBox(width: 6),
          Tooltip(
            message: 'Reset Filter',
            child: Material(
              color: AppTheme.urgentRose.withValues(alpha: isDark ? 0.16 : 0.10),
              borderRadius: BorderRadius.circular(7),
              child: InkWell(
                key: const ValueKey('reset_contextual_filter_btn'),
                borderRadius: BorderRadius.circular(7),
                onTap: () => taskProvider.clearContextualFilters(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: AppTheme.urgentRose.withValues(alpha: 0.38),
                      width: 0.8,
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.filter_alt_off_outlined,
                        size: 13,
                        color: AppTheme.urgentRose,
                      ),
                      SizedBox(width: 3.5),
                      Text(
                        'Reset',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.urgentRose,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCompactDropdownPill({
    required bool isDark,
    required bool isActive,
    required Color activeColor,
    required Color surfaceBg,
    required Color borderCol,
    required Color textPrimary,
    required Color textSecondary,
    required Widget leading,
    required String label,
    required VoidCallback onTap,
    VoidCallback? onClear,
  }) {
    final bgColor = isActive
        ? activeColor.withValues(alpha: isDark ? 0.18 : 0.11)
        : surfaceBg;
    final strokeColor = isActive ? activeColor : borderCol;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        borderRadius: BorderRadius.circular(7),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.fromLTRB(9, 6, onClear != null ? 5 : 7, 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: strokeColor,
              width: isActive ? 1.0 : 0.8,
            ),
          ),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color: isActive ? textPrimary : textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              if (onClear != null)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onClear,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                    child: Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: isActive ? activeColor : textSecondary,
                    ),
                  ),
                )
              else
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 15,
                  color: textSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showSubjectFilterSheet({
    required BuildContext context,
    required List<Subject> subjects,
  }) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol = isDark ? AppTheme.darkSurface : AppTheme.lightSurface;
    final borderCol = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    final textPrimary =
        isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textSecondary =
        isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    final accentCol = isDark ? AppTheme.darkAccent : AppTheme.brandCobalt;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final taskProvider = Provider.of<TaskProvider>(sheetCtx);
        final selectedId = taskProvider.selectedSubjectId;
        final totalCount = taskProvider.countTasksForSubjectOption(null);

        final subjectEntries = [
          for (var i = 0; i < subjects.length; i++)
            (
              index: i,
              subject: subjects[i],
              count: taskProvider.countTasksForSubjectOption(subjects[i].id),
            ),
        ]..sort((a, b) {
            final aHas = a.count > 0 ? 0 : 1;
            final bHas = b.count > 0 ? 0 : 1;
            if (aHas != bHas) return aHas.compareTo(bHas);
            return a.index.compareTo(b.index);
          });

        final screenHeight = MediaQuery.sizeOf(sheetCtx).height;
        final topPadding = MediaQuery.paddingOf(sheetCtx).top;
        final maxModalHeight =
            (screenHeight - topPadding - 32).clamp(0.0, screenHeight * 0.82);

        return SafeArea(
          top: true,
          bottom: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxModalHeight),
            child: Container(
              decoration: BoxDecoration(
                color: bgCol,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                border: Border(
                  top: BorderSide(color: borderCol, width: 1),
                ),
              ),
              padding: EdgeInsets.only(
                top: 10,
                left: 16,
                right: 16,
                bottom: AppTheme.bottomSystemAndKeyboardInset(sheetCtx),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: textSecondary.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Filter Mata Kuliah',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              'Mata kuliah dengan tugas aktif ditampilkan paling atas',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => Navigator.pop(sheetCtx),
                        icon: Icon(Icons.close, size: 19, color: textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // "Semua Mata Kuliah" option
                          _buildSubjectSheetOption(
                            isDark: isDark,
                            isSelected: selectedId == null,
                            accentColor: accentCol,
                            borderCol: borderCol,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                            leading: Icon(
                              Icons.apps_rounded,
                              size: 15,
                              color: selectedId == null
                                  ? accentCol
                                  : textSecondary,
                            ),
                            title: 'Semua Mata Kuliah',
                            subtitle: '${subjects.length} matkul terdaftar',
                            count: totalCount,
                            onTap: () {
                              taskProvider.setSelectedSubjectId(null);
                              Navigator.pop(sheetCtx);
                            },
                          ),
                          const SizedBox(height: 6),
                          ...subjectEntries.map((entry) {
                            final sub = entry.subject;
                            final isSelected = selectedId == sub.id;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: _buildSubjectSheetOption(
                                isDark: isDark,
                                isSelected: isSelected,
                                accentColor: sub.color,
                                borderCol: borderCol,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                                leading: Container(
                                  width: 9,
                                  height: 9,
                                  decoration: BoxDecoration(
                                    color: sub.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                title: sub.name,
                                subtitle: sub.code.trim().isNotEmpty
                                    ? sub.code.trim()
                                    : null,
                                count: entry.count,
                                onTap: () {
                                  taskProvider.setSelectedSubjectId(
                                    isSelected ? null : sub.id,
                                  );
                                  Navigator.pop(sheetCtx);
                                },
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSubjectSheetOption({
    required bool isDark,
    required bool isSelected,
    required Color accentColor,
    required Color borderCol,
    required Color textPrimary,
    required Color textSecondary,
    required Widget leading,
    required String title,
    String? subtitle,
    required int count,
    required VoidCallback onTap,
  }) {
    final cardBg = isSelected
        ? accentColor.withValues(alpha: isDark ? 0.18 : 0.10)
        : (isDark ? AppTheme.darkSurfaceElevated : AppTheme.lightBorderSubtle);

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? accentColor : borderCol,
              width: isSelected ? 1.2 : 0.8,
            ),
          ),
          child: Row(
            children: [
              SizedBox(width: 16, child: Center(child: leading)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  subtitle != null && subtitle.isNotEmpty
                      ? '$title • $subtitle'
                      : title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected || count > 0 ? textPrimary : textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: count > 0
                      ? accentColor.withValues(alpha: isDark ? 0.22 : 0.14)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: count > 0
                        ? accentColor.withValues(alpha: 0.45)
                        : borderCol,
                    width: 0.8,
                  ),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight:
                        count > 0 ? FontWeight.w700 : FontWeight.w500,
                    color: count > 0 ? accentColor : textSecondary,
                  ),
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 6),
                Icon(Icons.check_rounded, size: 16, color: accentColor),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showTaskTypeFilterSheet({
    required BuildContext context,
  }) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol = isDark ? AppTheme.darkSurface : AppTheme.lightSurface;
    final borderCol = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    final textPrimary =
        isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textSecondary =
        isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    final accentCol = isDark ? AppTheme.darkAccent : AppTheme.brandCobalt;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final taskProvider = Provider.of<TaskProvider>(sheetCtx);
        final selectedType = taskProvider.filterTaskType;
        final allCount = taskProvider.countTasksForTaskTypeOption(null);

        final options = <({
          TaskType? type,
          String label,
          IconData icon,
          Color color,
          int count,
        })>[
          (
            type: null,
            label: 'Semua Jenis',
            icon: Icons.apps_rounded,
            color: accentCol,
            count: allCount,
          ),
          ..._taskTypePresets.map(
            (p) => (
              type: p.type,
              label: p.label,
              icon: p.icon,
              color: p.color,
              count: taskProvider.countTasksForTaskTypeOption(p.type),
            ),
          ),
        ];

        return SafeArea(
          top: true,
          bottom: false,
          child: Container(
            decoration: BoxDecoration(
              color: bgCol,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(
                top: BorderSide(color: borderCol, width: 1),
              ),
            ),
            padding: EdgeInsets.fromLTRB(
              16,
              10,
              16,
              AppTheme.bottomSheetSafePadding(sheetCtx, extra: 20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: textSecondary.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Filter Jenis Tugas',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.pop(sheetCtx),
                      icon: Icon(Icons.close, size: 19, color: textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (ctx, constraints) {
                    const spacing = 8.0;
                    final itemWidth = (constraints.maxWidth - spacing) / 2;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: options.map((opt) {
                        final isSelected = selectedType == opt.type;
                        final cardBg = isSelected
                            ? opt.color.withValues(alpha: isDark ? 0.18 : 0.11)
                            : (isDark
                                ? AppTheme.darkSurfaceElevated
                                : AppTheme.lightBorderSubtle);
                        return SizedBox(
                          width: itemWidth,
                          child: Material(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(10),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () {
                                taskProvider.setFilterTaskType(
                                  isSelected && opt.type != null
                                      ? null
                                      : opt.type,
                                );
                                Navigator.pop(sheetCtx);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected ? opt.color : borderCol,
                                    width: isSelected ? 1.2 : 0.8,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      opt.icon,
                                      size: 16,
                                      color: opt.color,
                                    ),
                                    const SizedBox(width: 7),
                                    Expanded(
                                      child: Text(
                                        opt.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          color: textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${opt.count}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: opt.count > 0
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: opt.count > 0
                                            ? opt.color
                                            : textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
