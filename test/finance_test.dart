import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:taskapp/models/finance_wallet.dart';
import 'package:taskapp/models/finance_transaction.dart';
import 'package:taskapp/models/finance_envelope.dart';
import 'package:taskapp/models/finance_loan.dart';
import 'package:taskapp/models/finance_settings.dart';
import 'package:taskapp/providers/finance_provider.dart';
import 'package:taskapp/providers/settings_provider.dart';
import 'package:taskapp/providers/subject_provider.dart';
import 'package:taskapp/providers/task_provider.dart';
import 'package:taskapp/screens/finance_screen.dart';
import 'package:taskapp/screens/main_screen.dart';
import 'package:taskapp/services/storage_service.dart';
import 'package:taskapp/utils/app_theme.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_finance_test_');
    Hive.init(tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('Finance Models serialize and deserialize correctly', () {
    // 1. FinanceWallet
    final wallet = FinanceWallet(
      id: 'cash',
      name: 'Uang Saku Tunai',
      balance: 150000.0,
      iconKey: 'cash',
      colorValue: 0xFF10B981,
    );
    final walletMap = wallet.toMap();
    final restoredWallet = FinanceWallet.fromMap(walletMap);
    expect(restoredWallet.id, 'cash');
    expect(restoredWallet.name, 'Uang Saku Tunai');
    expect(restoredWallet.balance, 150000.0);

    // 2. FinanceTransaction
    final tx = FinanceTransaction(
      id: 'tx-1',
      title: 'Nasi Padang Komplit',
      amount: 25000.0,
      type: 'expense',
      category: 'food_daily',
      walletId: 'cash',
      date: DateTime(2026, 11, 17, 12, 30),
      note: 'Makan siang sebelum praktikum',
      envelopeId: 'env_food',
    );
    final txMap = tx.toMap();
    final restoredTx = FinanceTransaction.fromMap(txMap);
    expect(restoredTx.id, 'tx-1');
    expect(restoredTx.amount, 25000.0);
    expect(restoredTx.isExpense, true);
    expect(restoredTx.category, 'food_daily');

    // 3. FinanceEnvelope
    final env = FinanceEnvelope(
      id: 'env_kos',
      name: 'Kos & Tagihan Tetap',
      monthlyBudget: 800000.0,
      iconKey: 'home',
      colorValue: 0xFF6366F1,
    );
    final envMap = env.toMap();
    final restoredEnv = FinanceEnvelope.fromMap(envMap);
    expect(restoredEnv.id, 'env_kos');
    expect(restoredEnv.monthlyBudget, 800000.0);

    // 4. FinanceLoan
    final loan = FinanceLoan(
      id: 'loan-1',
      friendName: 'Andi Saputra',
      amount: 35000.0,
      type: 'lend',
      description: 'Nalangi print makalah bab 3',
      date: DateTime(2026, 11, 17),
    );
    final loanMap = loan.toMap();
    final restoredLoan = FinanceLoan.fromMap(loanMap);
    expect(restoredLoan.friendName, 'Andi Saputra');
    expect(restoredLoan.amount, 35000.0);
    expect(restoredLoan.isLend, true);
    expect(restoredLoan.isSettled, false);

    // 5. FinanceSettings
    final settings = FinanceSettings(monthlyAllowanceDate: 25);
    final settingsMap = settings.toMap();
    final restoredSettings = FinanceSettings.fromMap(settingsMap);
    expect(restoredSettings.monthlyAllowanceDate, 25);

    // 6. FinanceCategory short names
    expect(FinanceCategory.expenseCategories.first.shortName, 'Makan');
    expect(FinanceCategory.incomeCategories.first.shortName, 'Ortu');
  });

  test('FinanceProvider handles wallets, transactions, safe-to-spend, envelopes, and loans', () async {
    final storage = StorageService();
    await storage.init(customPath: tempDir.path);

    final provider = FinanceProvider(storage);
    expect(provider.wallets.length, 3); // 3 default wallets
    expect(provider.envelopes.length, 4); // 4 default envelopes

    // Set initial balance for wallets
    await provider.updateWalletBalance('cash', 100000.0);
    await provider.updateWalletBalance('bank', 500000.0);
    expect(provider.getWalletBalance('cash'), 100000.0);
    expect(provider.getWalletBalance('bank'), 500000.0);
    expect(provider.totalBalance, 600000.0);

    // Add Income Transaction (Kiriman Ortu Rp 1.000.000 ke Bank)
    final incomeTx = FinanceTransaction(
      id: 'tx-inc-1',
      title: 'Kiriman Ortu Awal Bulan',
      amount: 1000000.0,
      type: 'income',
      category: 'parent_allowance',
      walletId: 'bank',
      date: DateTime.now(),
    );
    await provider.addTransaction(incomeTx);
    expect(provider.getWalletBalance('bank'), 1500000.0);
    expect(provider.totalBalance, 1600000.0);
    expect(provider.monthlyIncome, 1000000.0);

    // Add Expense Transaction (Makan Rp 30.000 dari Cash)
    final expenseTx = FinanceTransaction(
      id: 'tx-exp-1',
      title: 'Makan Ayam Geprek',
      amount: 30000.0,
      type: 'expense',
      category: 'food_daily',
      walletId: 'cash',
      date: DateTime.now(),
      envelopeId: 'env_food',
    );
    await provider.addTransaction(expenseTx);
    expect(provider.getWalletBalance('cash'), 70000.0);
    expect(provider.totalBalance, 1570000.0);
    expect(provider.monthlyExpense, 30000.0);
    expect(provider.netCashFlow, 970000.0);

    // Safe-to-Spend calculations
    expect(provider.spentToday, 30000.0);
    expect(provider.daysUntilNextAllowance > 0, true);
    expect(provider.safeToSpendToday > 0, true);

    // Envelopes budget tracking
    final foodSpent = provider.getEnvelopeSpent('env_food');
    expect(foodSpent, 30000.0);

    // Loans / Split Bill tracking
    final loan = FinanceLoan(
      id: 'loan-1',
      friendName: 'Rudi',
      amount: 25000.0,
      type: 'lend',
      description: 'Nalangi fotokopi modul',
      date: DateTime.now(),
    );
    await provider.addLoan(loan);
    expect(provider.totalLentUnsettled, 25000.0);
    expect(provider.totalBorrowedUnsettled, 0.0);

    // Toggle settled
    await provider.toggleLoanSettled('loan-1');
    expect(provider.totalLentUnsettled, 0.0);
    expect(provider.settledLoans.length, 1);
  });

  test('StorageService exports and imports FinTrack data seamlessly in full backup JSON', () async {
    final storage = StorageService();
    await storage.init(customPath: tempDir.path);

    final provider = FinanceProvider(storage);
    await provider.updateWalletBalance('cash', 250000.0);

    await provider.addTransaction(FinanceTransaction(
      id: 'tx-backup-1',
      title: 'Beli Buku Pemrograman',
      amount: 85000.0,
      type: 'expense',
      category: 'books_academic',
      walletId: 'cash',
      date: DateTime.now(),
      envelopeId: 'env_academic',
    ));

    await provider.addLoan(FinanceLoan(
      id: 'loan-backup-1',
      friendName: 'Bima',
      amount: 50000.0,
      type: 'lend',
      description: 'Pinjam bayar kas himpunan',
      date: DateTime.now(),
    ));

    // Export backup JSON
    final jsonStr = storage.exportBackupJson(pretty: false);
    expect(jsonStr.contains('finance_wallets'), true);
    expect(jsonStr.contains('finance_transactions'), true);
    expect(jsonStr.contains('Beli Buku Pemrograman'), true);
    expect(jsonStr.contains('loan-backup-1'), true);

    // Import into fresh instance
    final importResult = await storage.importBackupJson(jsonStr);
    expect(importResult, true);

    final restoredTransactions = storage.getFinanceTransactions();
    expect(restoredTransactions.length, 1);
    expect(restoredTransactions.first.title, 'Beli Buku Pemrograman');
    expect(restoredTransactions.first.amount, 85000.0);

    final restoredLoans = storage.getFinanceLoans();
    expect(restoredLoans.length, 1);
    expect(restoredLoans.first.friendName, 'Bima');
  });

  testWidgets('Tapping FinanceHomeCard on HomeScreen switches to Keuangan tab while keeping bottom navbar',
      (tester) async {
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
    final storage = StorageService();
    await storage.init(customPath: tempDir.path);
    await storage.setTaskRemindersEnabled(false);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => TaskProvider(storage)),
          ChangeNotifierProvider(create: (_) => SubjectProvider(storage)),
          ChangeNotifierProvider(create: (_) => SettingsProvider(storage)),
          ChangeNotifierProvider(create: (_) => FinanceProvider(storage)),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const MainScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify we start on HomeScreen with FinanceHomeCard visible
    expect(find.text('Safe-to-Spend Hari Ini'), findsOneWidget);

    // Tap FinanceHomeCard to open FinanceScreen
    await tester.tap(find.text('Safe-to-Spend Hari Ini'));
    await tester.pumpAndSettle();

    // Bottom navigation bar and FinTrack should both be visible
    expect(find.text('FinTrack'), findsOneWidget);
    expect(find.text('Tugas'), findsOneWidget);
    expect(find.text('Matkul'), findsOneWidget);
    expect(find.text('Kalender'), findsOneWidget);
    expect(find.text('Keuangan'), findsOneWidget);
    expect(find.text('Fokus'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    // User can still switch back to Tugas via bottom navbar
    await tester.tap(find.text('Tugas'));
    await tester.pumpAndSettle();
    expect(find.text('Safe-to-Spend Hari Ini'), findsOneWidget);
  });

  test('FinanceProvider getFrequentExpenseTemplates ranks most frequent and recent expenses and logs 1-tap quick expense',
      () async {
    final storage = StorageService();
    await storage.init(customPath: tempDir.path);
    final provider = FinanceProvider(storage);

    // When no transactions exist yet, returns 4 student-friendly default templates
    final defaultChips = provider.getFrequentExpenseTemplates(maxCount: 4);
    expect(defaultChips.length, 4);
    expect(defaultChips.first.title, 'Makan Harian');
    expect(defaultChips.first.amount, 15000.0);

    // Add repeated transactions for 'Kopi Susu Kampus' (2x) and 'Ayam Penyet' (1x, newer)
    await provider.addTransaction(
      FinanceTransaction(
        id: 'freq-1',
        title: 'Kopi Susu Kampus',
        amount: 14000.0,
        type: 'expense',
        category: 'coffee_social',
        walletId: 'cash',
        date: DateTime(2026, 11, 20, 10, 0),
      ),
    );
    await provider.addTransaction(
      FinanceTransaction(
        id: 'freq-2',
        title: 'Kopi Susu Kampus',
        amount: 14000.0,
        type: 'expense',
        category: 'coffee_social',
        walletId: 'cash',
        date: DateTime(2026, 11, 21, 10, 0),
      ),
    );
    await provider.addTransaction(
      FinanceTransaction(
        id: 'freq-3',
        title: 'Ayam Penyet',
        amount: 18000.0,
        type: 'expense',
        category: 'food_daily',
        walletId: 'cash',
        date: DateTime(2026, 11, 22, 12, 0),
      ),
    );

    final ranked = provider.getFrequentExpenseTemplates(maxCount: 4);
    expect(ranked.first.title, 'Kopi Susu Kampus');
    expect(ranked.first.amount, 14000.0);
    expect(ranked.first.frequencyCount, 2);
    expect(ranked[1].title, 'Ayam Penyet');
    expect(ranked[1].amount, 18000.0);
    expect(ranked[1].frequencyCount, 1);

    // Record 1-tap quick expense from top template
    final created = await provider.recordQuickExpenseFromTemplate(ranked.first);
    expect(provider.transactions.any((t) => t.id == created.id), isTrue);
    expect(created.title, 'Kopi Susu Kampus');
    expect(created.amount, 14000.0);
  });

  testWidgets('FinanceScreen renders 1-Tap Frequent Expense Chips and supports Undo via SnackBar',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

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
    final storage = StorageService();
    await storage.init(customPath: tempDir.path);
    await storage.setTaskRemindersEnabled(false);

    final financeProvider = FinanceProvider(storage);
    await financeProvider.updateWalletBalance('cash', 100000.0);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<FinanceProvider>.value(value: financeProvider),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const FinanceScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CATAT CEPAT 1-KETUK'), findsOneWidget);
    expect(find.textContaining('+ Makan Harian'), findsOneWidget);
    expect(financeProvider.transactions, isEmpty);

    // Tap '+ Makan Harian Rp 15.000' chip -> immediately logs expense and shows Undo SnackBar
    await tester.tap(find.textContaining('+ Makan Harian'));
    await tester.pumpAndSettle();

    expect(financeProvider.transactions.length, 1);
    expect(financeProvider.transactions.first.title, 'Makan Harian');
    expect(financeProvider.transactions.first.amount, 15000.0);
    expect(find.textContaining('Tercatat: Makan Harian'), findsOneWidget);
    expect(find.text('Urungkan'), findsOneWidget);

    // Tap 'Urungkan' -> reverts the 1-tap transaction
    await tester.tap(find.text('Urungkan'));
    await tester.pumpAndSettle();

    expect(financeProvider.transactions, isEmpty);

    // Verify neutral status ('SALDO BELUM DIATUR') on a narrow 340px mobile screen never overflows
    await financeProvider.updateWalletBalance('cash', 0.0);
    await tester.binding.setSurfaceSize(const Size(340, 800));
    await tester.pumpAndSettle();
    expect(find.text('SALDO BELUM DIATUR'), findsOneWidget);
  });
}
