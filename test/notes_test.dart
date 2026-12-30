import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:taskapp/models/note_item.dart';
import 'package:taskapp/models/subject.dart';
import 'package:taskapp/providers/note_provider.dart';
import 'package:taskapp/providers/subject_provider.dart';
import 'package:taskapp/providers/task_provider.dart';
import 'package:taskapp/screens/notes_screen.dart';
import 'package:taskapp/services/storage_service.dart';

void main() {
  group('NoteItem & NoteProvider Unit Tests', () {
    test('NoteItem serializes and deserializes checklist, color, and pin state', () {
      final now = DateTime(2026, 12, 30, 19, 10);
      final note = NoteItem(
        id: 'note-1',
        title: 'Belanja Kos Mingguan',
        content: 'Beli galon dan sabun cuci',
        checklist: const [
          NoteChecklistItem(id: 'c1', text: 'Air Galon', isDone: true),
          NoteChecklistItem(id: 'c2', text: 'Deterjen', isDone: false),
        ],
        colorKey: 'sage',
        category: 'Daftar',
        subjectId: 'sub-1',
        isPinned: true,
        createdAt: now,
        updatedAt: now,
      );

      final map = note.toMap();
      final decoded = NoteItem.fromMap(map);

      expect(decoded.id, 'note-1');
      expect(decoded.title, 'Belanja Kos Mingguan');
      expect(decoded.content, 'Beli galon dan sabun cuci');
      expect(decoded.checklist.length, 2);
      expect(decoded.checklist.first.isDone, isTrue);
      expect(decoded.completedChecklistCount, 1);
      expect(decoded.colorKey, 'sage');
      expect(decoded.category, 'Daftar');
      expect(decoded.subjectId, 'sub-1');
      expect(decoded.isPinned, isTrue);
    });

    test('NoteProvider persists CRUD, pin sorting, checklist toggle, and full JSON backup', () async {
      final tempDir = await Directory.systemTemp.createTemp('notes_unit_test_');
      Hive.init(tempDir.path);
      final storage = StorageService();
      await storage.init(customPath: tempDir.path);
      await storage.setTaskRemindersEnabled(false);

      final noteProvider = NoteProvider(storage);
      expect(noteProvider.totalCount, 0);

      final n1 = await noteProvider.addNote(
        title: 'Catatan Algoritma',
        content: 'Pelajari Dijkstra dan BFS sebelum kuis',
        category: 'Kuliah',
        colorKey: 'cobalt',
      );
      final n2 = await noteProvider.addNote(
        title: 'Ide Proyek Akhir',
        content: 'Aplikasi offline-first untuk mahasiswa',
        category: 'Ide',
        colorKey: 'violet',
        checklist: const [
          NoteChecklistItem(id: 'chk-1', text: 'Buat mockup UI'),
        ],
      );

      expect(noteProvider.totalCount, 2);

      // Pin n1 -> moves n1 to top
      await noteProvider.togglePin(n1.id);
      expect(noteProvider.allNotes.first.id, n1.id);
      expect(noteProvider.pinnedCount, 1);

      // Toggle checklist item on n2
      await noteProvider.toggleChecklistItem(n2.id, 'chk-1');
      final reloadedN2 = noteProvider.allNotes.firstWhere((n) => n.id == n2.id);
      expect(reloadedN2.checklist.first.isDone, isTrue);

      // Filter by category and search
      noteProvider.setFilterCategory('Ide');
      expect(noteProvider.filteredNotes.length, 1);
      expect(noteProvider.filteredNotes.first.id, n2.id);
      noteProvider.setFilterCategory(null);

      noteProvider.setSearchQuery('dijkstra');
      expect(noteProvider.filteredNotes.length, 1);
      expect(noteProvider.filteredNotes.first.id, n1.id);
      noteProvider.setSearchQuery('');

      // Export & import full JSON backup preserves notes
      final jsonBackup = storage.exportBackupJson();
      final deleted = await noteProvider.deleteNote(n1.id);
      expect(deleted?.id, n1.id);
      expect(noteProvider.totalCount, 1);

      final restoredOk = await storage.importBackupJson(jsonBackup);
      expect(restoredOk, isTrue);
      noteProvider.loadNotes();
      expect(noteProvider.totalCount, 2);

      await Hive.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });
  });

  group('NotesScreen & NoteEditorModal Widget Tests', () {
    testWidgets(
        'NotesScreen creates sticky note with checklist, toggles item, and clears 48dp Android nav bar',
        (tester) async {
      late Directory tempDir;
      late StorageService storage;
      late NoteProvider noteProvider;
      late SubjectProvider subjectProvider;
      late TaskProvider taskProvider;

      await tester.runAsync(() async {
        tempDir = await Directory.systemTemp.createTemp('notes_widget_test_');
        Hive.init(tempDir.path);
        for (final boxName in [
          StorageService.tasksBoxName,
          StorageService.subjectsBoxName,
          StorageService.settingsBoxName,
          StorageService.financeBoxName,
          StorageService.financeTransactionsBoxName,
          StorageService.financeLoansBoxName,
        ]) {
          await Hive.openBox(boxName, bytes: Uint8List(0));
        }
        storage = StorageService();
        await storage.init(customPath: tempDir.path);
        await storage.setTaskRemindersEnabled(false);

        noteProvider = NoteProvider(storage);
        subjectProvider = SubjectProvider(storage);
        taskProvider = TaskProvider(storage);
      });

      await subjectProvider.addSubject(
        Subject(id: 'sub-1', name: 'Struktur Data', colorValue: 0xFF3B82F6),
      );

      // Simulate 360x800 phone with 48dp Android 3-button nav bar
      tester.view.devicePixelRatio = 3.0;
      tester.view.physicalSize = const Size(360 * 3, 800 * 3);
      tester.view.padding = const FakeViewPadding(top: 28 * 3, bottom: 48 * 3);
      tester.view.viewPadding =
          const FakeViewPadding(top: 28 * 3, bottom: 48 * 3);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.view.resetPadding();
        tester.view.resetViewPadding();
      });

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<NoteProvider>.value(value: noteProvider),
            ChangeNotifierProvider<SubjectProvider>.value(
              value: subjectProvider,
            ),
            ChangeNotifierProvider<TaskProvider>.value(value: taskProvider),
          ],
          child: const MaterialApp(
            home: NotesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Empty state visible
      expect(find.text('Papan Sticky Notes masih kosong'), findsOneWidget);

      // Open NoteEditorModal via FAB
      await tester.tap(find.text('Sticky Note'));
      await tester.pumpAndSettle();

      expect(find.text('Sticky Note Baru'), findsOneWidget);

      // Verify Save button clears 48dp Android navigation bar
      final saveBtn = find.widgetWithText(ElevatedButton, 'Tempel Sticky Note');
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      expect(
        tester.getBottomLeft(saveBtn).dy,
        lessThanOrEqualTo(800.0 - 48.0 - 16.0),
      );

      // Fill title, content, and 1 checklist item
      await tester.enterText(
        find.widgetWithText(TextField, 'Judul singkat (opsional)...'),
        'Info Lab Besok',
      );
      await tester.enterText(
        find.widgetWithText(
          TextField,
          'Tulis catatan cepat, pengumuman dosen, ide, atau pengingat...',
        ),
        'Ruangan pindah ke L.03.05 jam 09.00',
      );
      await tester.enterText(
        find.widgetWithText(
          TextField,
          '+ Tambah item checklist (mis: Bawa KTM)',
        ),
        'Bawa Laptop',
      );
      await tester.tap(find.widgetWithText(OutlinedButton, 'Tambah'));
      await tester.pumpAndSettle();

      // Save sticky note
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      // Sticky note appears on the board
      expect(noteProvider.totalCount, 1);
      expect(find.text('Info Lab Besok'), findsOneWidget);
      expect(find.text('Bawa Laptop'), findsOneWidget);

      // Toggle checklist item directly on the sticky note card
      await tester.tap(find.text('Bawa Laptop'));
      await tester.pumpAndSettle();
      expect(noteProvider.allNotes.first.checklist.first.isDone, isTrue);

      await tester.runAsync(() async {
        await Hive.close();
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });
    });
  });
}
