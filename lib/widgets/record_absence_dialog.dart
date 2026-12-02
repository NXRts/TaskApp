import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/attendance_record.dart';
import '../models/subject.dart';
import '../providers/subject_provider.dart';
import '../utils/app_theme.dart';
import '../utils/date_formatter.dart';

/// Modern Editorial Bottom Sheet for recording or editing lecture attendance,
/// styled consistently with `AddTransactionModal`.
class RecordAbsenceDialog extends StatefulWidget {
  final String subjectId;
  final int totalMeetings;
  final AttendanceRecord? initialRecord;
  final int? defaultMeetingNumber;

  const RecordAbsenceDialog({
    super.key,
    required this.subjectId,
    this.totalMeetings = 16,
    this.initialRecord,
    this.defaultMeetingNumber,
  });

  /// Opens [RecordAbsenceDialog] as a sleek floating editorial bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required String subjectId,
    int totalMeetings = 16,
    AttendanceRecord? initialRecord,
    int? defaultMeetingNumber,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RecordAbsenceDialog(
        subjectId: subjectId,
        totalMeetings: totalMeetings,
        initialRecord: initialRecord,
        defaultMeetingNumber: defaultMeetingNumber,
      ),
    );
  }

  @override
  State<RecordAbsenceDialog> createState() => _RecordAbsenceDialogState();
}

class _RecordAbsenceDialogState extends State<RecordAbsenceDialog> {
  late int _meetingNumber;
  late DateTime _selectedDate;
  late String _type; // 'hadir', 'sakit', 'izin', 'alfa'
  late TextEditingController _noteController;

  static const List<({
    String type,
    String label,
    String subtitle,
    IconData icon,
    Color color,
  })> _statusOptions = [
    (
      type: 'hadir',
      label: 'Hadir',
      subtitle: 'Masuk perkuliahan',
      icon: Icons.check_circle_outline_rounded,
      color: AppTheme.successSage,
    ),
    (
      type: 'sakit',
      label: 'Sakit',
      subtitle: 'Berhalangan sakit',
      icon: Icons.local_hospital_outlined,
      color: Color(0xFF3B82F6),
    ),
    (
      type: 'izin',
      label: 'Izin',
      subtitle: 'Keperluan / lomba',
      icon: Icons.assignment_outlined,
      color: AppTheme.warningOchre,
    ),
    (
      type: 'alfa',
      label: 'Alfa',
      subtitle: 'Tanpa keterangan',
      icon: Icons.cancel_outlined,
      color: AppTheme.urgentRose,
    ),
  ];

  @override
  void initState() {
    super.initState();
    final rec = widget.initialRecord;
    if (rec != null) {
      _meetingNumber = rec.meetingNumber.clamp(1, widget.totalMeetings);
      _selectedDate = rec.date;
      _type = rec.type.toLowerCase();
      _noteController = TextEditingController(text: rec.note);
    } else {
      _meetingNumber =
          (widget.defaultMeetingNumber ?? 1).clamp(1, widget.totalMeetings);
      _selectedDate = DateTime.now();
      _type = 'hadir';
      _noteController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Color get _themeAccent {
    for (final opt in _statusOptions) {
      if (opt.type == _type) return opt.color;
    }
    return AppTheme.successSage;
  }

  String get _statusLabel {
    for (final opt in _statusOptions) {
      if (opt.type == _type) return opt.label;
    }
    return 'Hadir';
  }

  String get _hintForType {
    switch (_type) {
      case 'hadir':
        return 'Catatan materi kuliah (opsional)';
      case 'sakit':
        return 'Keterangan sakit / surat dokter (opsional)';
      case 'izin':
        return 'Keterangan izin / kegiatan (opsional)';
      case 'alfa':
      default:
        return 'Catatan ketidakhadiran (opsional)';
    }
  }

  void _selectMeeting(int meeting, Subject? subject) {
    if (meeting < 1 || meeting > widget.totalMeetings) return;
    final existing = subject?.getAttendanceForMeeting(meeting);
    setState(() {
      _meetingNumber = meeting;
      if (existing != null && widget.initialRecord == null) {
        _type = existing.type.toLowerCase();
        _selectedDate = existing.date;
        _noteController.text = existing.note;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submit(Subject? subject) {
    final existingForMeeting = subject?.getAttendanceForMeeting(_meetingNumber);
    final recordId =
        widget.initialRecord?.id ?? existingForMeeting?.id ?? const Uuid().v4();

    final record = AttendanceRecord(
      id: recordId,
      meetingNumber: _meetingNumber,
      date: _selectedDate,
      type: _type,
      note: _noteController.text.trim(),
    );

    final subjectProvider =
        Provider.of<SubjectProvider>(context, listen: false);
    subjectProvider.recordAbsence(widget.subjectId, record);
    Navigator.pop(context);
  }

  void _delete(AttendanceRecord targetRecord) {
    final subjectProvider =
        Provider.of<SubjectProvider>(context, listen: false);
    subjectProvider.removeAbsence(widget.subjectId, targetRecord.id);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol = isDark ? AppTheme.darkSurface : AppTheme.lightSurface;
    final cardSurface =
        isDark ? AppTheme.darkSurfaceElevated : AppTheme.lightBg;
    final borderCol = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    final textPrim =
        isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted =
        isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;

    final subjectProvider = Provider.of<SubjectProvider>(context);
    final subject = subjectProvider.getSubjectById(widget.subjectId);
    final existingRecord =
        widget.initialRecord ?? subject?.getAttendanceForMeeting(_meetingNumber);
    final accent = _themeAccent;

    final screenHeight = MediaQuery.of(context).size.height;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomSafeInset = AppTheme.bottomSystemAndKeyboardInset(context);
    final maxModalHeight =
        (screenHeight - topPadding - 32).clamp(0.0, screenHeight * 0.92);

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
              bottom: bottomSafeInset,
              left: 16,
              right: 16,
              top: 10,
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
                        color: isDark ? Colors.white24 : Colors.black12,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Header: Title & Close Icon
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.initialRecord != null
                                  ? 'Ubah Status Presensi'
                                  : 'Catat Presensi Perkuliahan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: textPrim,
                                letterSpacing: -0.3,
                              ),
                            ),
                            if (subject != null) ...[
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: subject.color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      '${subject.name} • Sisa kuota izin ${subject.remainingAbsenceQuota}x',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: textMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close, size: 20, color: textMuted),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Hero Card: Pertemuan Perkuliahan + Quick Chips (P1..P16)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: cardSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.38),
                        width: 1.2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'PERTEMUAN PERKULIAHAN',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  color: accent,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Total ${widget.totalMeetings} Sesi',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              'Ke-$_meetingNumber',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                color: textPrim,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                _statusLabel.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                  color: accent,
                                ),
                              ),
                            ),
                            const Spacer(),
                            _buildStepButton(
                              icon: Icons.remove_rounded,
                              enabled: _meetingNumber > 1,
                              onTap: () =>
                                  _selectMeeting(_meetingNumber - 1, subject),
                              isDark: isDark,
                              borderCol: borderCol,
                              textPrim: textPrim,
                              textMuted: textMuted,
                            ),
                            const SizedBox(width: 6),
                            _buildStepButton(
                              icon: Icons.add_rounded,
                              enabled: _meetingNumber < widget.totalMeetings,
                              onTap: () =>
                                  _selectMeeting(_meetingNumber + 1, subject),
                              isDark: isDark,
                              borderCol: borderCol,
                              textPrim: textPrim,
                              textMuted: textMuted,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Quick Meeting Chips (P1 .. P16)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children:
                                List.generate(widget.totalMeetings, (idx) {
                              final m = idx + 1;
                              final isCurrent = m == _meetingNumber;
                              final saved = subject?.getAttendanceForMeeting(m);
                              Color? dotColor;
                              if (saved != null) {
                                switch (saved.type.toLowerCase()) {
                                  case 'hadir':
                                    dotColor = AppTheme.successSage;
                                    break;
                                  case 'sakit':
                                    dotColor = const Color(0xFF3B82F6);
                                    break;
                                  case 'izin':
                                    dotColor = AppTheme.warningOchre;
                                    break;
                                  case 'alfa':
                                    dotColor = AppTheme.urgentRose;
                                    break;
                                }
                              }

                              return Padding(
                                padding: EdgeInsets.only(
                                  right: m == widget.totalMeetings ? 0 : 5,
                                ),
                                child: InkWell(
                                  onTap: () => _selectMeeting(m, subject),
                                  borderRadius: BorderRadius.circular(7),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8.5,
                                      vertical: 4.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isCurrent
                                          ? accent.withValues(alpha: 0.20)
                                          : bgCol,
                                      borderRadius: BorderRadius.circular(7),
                                      border: Border.all(
                                        color: isCurrent ? accent : borderCol,
                                        width: isCurrent ? 1.2 : 0.8,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (dotColor != null) ...[
                                          Container(
                                            width: 5.5,
                                            height: 5.5,
                                            decoration: BoxDecoration(
                                              color: dotColor,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                        ],
                                        Text(
                                          'P$m',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: isCurrent
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                            color: isCurrent
                                                ? textPrim
                                                : textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Section: Status Kehadiran (2x2 Grid matching AddTransactionModal)
                  Text(
                    'PILIH STATUS KEHADIRAN',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _statusOptions.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                      childAspectRatio: 3.1,
                    ),
                    itemBuilder: (context, index) {
                      final opt = _statusOptions[index];
                      final isSelected = _type == opt.type;

                      return InkWell(
                        onTap: () => setState(() => _type = opt.type),
                        borderRadius: BorderRadius.circular(9),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? opt.color.withValues(alpha: 0.16)
                                : cardSurface,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isSelected ? opt.color : borderCol,
                              width: isSelected ? 1.3 : 0.8,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: opt.color.withValues(
                                    alpha: isSelected ? 0.22 : 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: Icon(
                                  opt.icon,
                                  size: 15,
                                  color: opt.color,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      opt.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: isSelected ? textPrim : textMuted,
                                      ),
                                    ),
                                    Text(
                                      opt.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        color: textMuted.withValues(alpha: 0.8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // Catatan / Materi & Tanggal Row (identical style to AddTransactionModal)
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _noteController,
                          style: TextStyle(fontSize: 12.5, color: textPrim),
                          decoration: InputDecoration(
                            hintText: _hintForType,
                            hintStyle:
                                TextStyle(fontSize: 11.5, color: textMuted),
                            isDense: true,
                            filled: true,
                            fillColor: cardSurface,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 10,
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
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(9),
                              borderSide:
                                  BorderSide(color: accent, width: 1.2),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(9),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: cardSurface,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: borderCol, width: 0.8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 13,
                                color: textMuted,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                DateFormatter.formatShortDate(_selectedDate),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: textPrim,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Action Buttons: Optional Reset + Full-width Save Button
                  Row(
                    children: [
                      if (existingRecord != null) ...[
                        OutlinedButton.icon(
                          onPressed: () => _delete(existingRecord),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.urgentRose,
                            side: BorderSide(
                              color:
                                  AppTheme.urgentRose.withValues(alpha: 0.45),
                              width: 0.9,
                            ),
                            minimumSize: const Size(0, 44),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          icon: const Icon(
                            Icons.restart_alt_rounded,
                            size: 16,
                          ),
                          label: const Text(
                            'Reset',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: () => _submit(subject),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accent,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                            child: Text(
                              widget.initialRecord != null
                                  ? 'Simpan Perubahan'
                                  : 'Simpan Presensi ($_statusLabel)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
    required bool isDark,
    required Color borderCol,
    required Color textPrim,
    required Color textMuted,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderCol, width: 0.8),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? textPrim : textMuted.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}
