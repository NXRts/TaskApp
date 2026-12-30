# 📱 TaskApp — Modern Editorial Productivity, Academic & Financial Student Hub

[![Release](https://img.shields.io/github/v/release/NXRts/TaskApp?color=emerald&style=flat-square)](https://github.com/NXRts/TaskApp/releases/latest)
[![Build Status](https://img.shields.io/github/actions/workflow/status/NXRts/TaskApp/build-release.yml?branch=main&style=flat-square)](https://github.com/NXRts/TaskApp/actions)
[![License](https://img.shields.io/badge/license-MIT-blue?style=flat-square)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Android%20%7C%20Linux-success?style=flat-square&logo=flutter)](https://github.com/NXRts/TaskApp/releases/latest)
[![Offline-First](https://img.shields.io/badge/storage-Hive%20Offline--First-orange?style=flat-square)](https://pub.dev/packages/hive)

> **TaskApp** adalah sistem operasi produktivitas akademik dan manajemen keuangan harian mahasiswa dengan pendekatan **Modern Editorial Productivity × Premium Minimalism**. Dibangun khusus untuk mahasiswa aktif yang membutuhkan perencana studi berfokus tinggi, bebas iklan, bebas distraksi, memahami beban SKS perkuliahan, dan bekerja **100% offline-first**.

[📥 **Unduh APK Rilis Terbaru**](https://github.com/NXRts/TaskApp/releases/latest) · [✨ Catatan Rilis Terbaru](RELEASE_NOTES.md) · [📖 Dokumentasi Desain (PRD)](PRD_TaskApp_Redesign.md)

---

## ✨ Fitur Utama

### 1. Dual-Mode Task Management, Smart Daily Campus Briefing, Quick Swipe & Lampiran Offline

- **Kartu Briefing Kampus Harian & Hitung Mundur Kelas Terdekat (_Smart Daily Campus Briefing_)**:
  - Menampilkan hitung mundur kelas kuliah terdekat hari ini (`Mulai dalam X mnt`) atau status kelas yang sedang berlangsung (`Sedang Berlangsung • sisa X mnt`) langsung di Beranda lengkap dengan ruangan, jam, dan dosen pengampu.
  - Dilengkapi pengingat pengisian presensi pasca-kuliah, sorotan tugas prioritas terdekat, serta 2 tombol pintasan 1-ketuk: **`[ ✓ Isi Presensi (P-n) ]`** dan **`[ 🎯 Fokus Tugas Ini ]`**.
- **Pilihan Filter Ringkas Mata Kuliah & Jenis Tugas (_Compact Subject & Task Type Pickers_)**:
  - Saring daftar tugas di Beranda secara instan melalui pil pemilih ringkas **`Semua Matkul`** dan **`Jenis Tugas`** (_Praktikum, Kuis, Kelompok, UTS / UAS, Individu_) dengan _bottom sheet_ pemilih yang menampilkan indikator titik warna matkul, bekerja selaras dengan pencarian & tab status, serta tombol ikon cepat **`Reset Filter`**.
- **Mode Akademik & Personal**:
  - Kelompokkan tugas berdasarkan **Mata Kuliah** aktif (_Tugas Individu, Tugas Kelompok, Kuis, UTS/UAS, Laporan Praktikum_) maupun aktivitas personal harian.
  - Pecah tugas besar menjadi **Sub-tugas** dengan indikator progres persentase dinamis dan penanda warna urgensi deadline.
- **Interaksi Cepat Tugas di Beranda (_Swipe Gestures: Quick Done & Reschedule_)**:
  - **Geser ke Kanan (_Swipe Right_)**: Langsung menandai tugas selesai (_instant complete_) atau mengaktifkan kembali tugas dengan animasi _action pill_ progresif, getaran haptik di titik ambang, dan `SnackBar` editorial kontras tinggi dengan tombol **Urungkan** (_Undo_) & _auto-dismiss_ 3 detik.
  - **Geser ke Kiri (_Swipe Left_)**: Membuka menu cepat **Tunda Deadline atau Hapus** dengan _1-Tap Presets_ (**Besok**, **Akhir Pekan**, **Minggu Depan (+7 Hari)**, atau **Pilih Tanggal & Jam Lainnya...**) yang mempertahankan jam tenggat asli tugas, serta tombol cepat **Hapus Tugas**.
- **Lampiran Kamera, Galeri, PDF & Tautan (100% Offline)**:
  - Ambil foto catatan papan tulis langsung dari **Kamera**, pilih multi-foto dari **Galeri**, lampirkan berkas **PDF Soal/Materi**, atau simpan tautan URL (Google Drive, LMS/Spada, Zoom).
  - Dilengkapi **Penampil Gambar Interaktif** (_pinch-to-zoom_ & _pan_) serta **Pembaca PDF Tersemat** langsung di dalam aplikasi tanpa internet.
- **Papan Catatan & Sticky Notes (_Offline Sticky Notes Board_)**:
  - Simpan catatan cepat non-deadline (_pengumuman dosen, ide proyek, rumus cepat, daftar belanja kos_) lengkap dengan **6 palet warna kertas**, **checklist interaktif**, tautan **Mata Kuliah**, fitur **Sematkan (_Pin_)**, pencarian, tampilan **Grid 2 Kolom / Daftar**, serta konversi 1-ketuk **`Jadikan Tugas`**.

### 2. Fokus Belajar: Timer Pomodoro, Multi-Track Ambient Sounds & Statistik Akademik

- **Timer Pomodoro (25m Fokus / 5m Rehat)**:
  - Hubungkan sesi fokus langsung ke tugas spesifik yang sedang dikerjakan, lengkap dengan bunyi lonceng zen, getaran haptik, notifikasi penyelesaian sesi, dan pencatat total sesi/menit fokus.
- **Tab Ambient Terpisah (Native Multi-Track Audio Mixer & Gapless Loop)**:
  - Menyediakan **9 lanskap suara alam & suasana offline** (_Rain, Fireplace, River, Wind, Cafe Ambience, Morning Birds, Thunderstorm, Nature Night, Ocean Waves_).
  - **Pemutaran Simultan di Android & Desktop**: Didukung mesin pencampur PCM 16-bit _real-time_ (`AudioTrack` native thread di Android & `pacat`/`aplay` di Linux) sehingga seluruh 9 suara dapat berbunyi bersamaan tanpa konflik _AudioFocus_ dan disertai _2.5s dual-head equal-power circular crossfade_ untuk perputaran tanpa jeda (_gapless infinite loop_).
  - Dilengkapi **Master Volume Slider**, **Sleep Timer** (`No Timer`, `15 Minutes`, `30 Minutes`, `45 Minutes`, `1 Hour`), tombol **`Play All` / `Pause All`**, dan **`Reset`**.
- **Tab Statistik & Heatmap Belajar Akademik (_Pomodoro Academic Analytics_)**:
  - **Streak Belajar & Total Jam Fokus**: Lacak jumlah hari belajar berturut-turut (_Current Streak_ & _Longest Streak_) serta total akumulasi jam fokus semester & minggu berjalan.
  - **Grafik Batang Menit Fokus Harian (Senin–Minggu)**: Visualisasi durasi menit belajar setiap hari pada minggu aktif.
  - **Heatmap Konsistensi Belajar 4 Minggu (28 Hari)**: Kisi kalender konsistensi 28 hari dengan 5 tingkat intensitas warna (`0m` s.d. `100m+`).
  - **Alokasi Jam Belajar per Mata Kuliah**: Breakdown durasi fokus, jumlah sesi, dan persentase waktu belajar per mata kuliah secara privat 100% offline.

### 3. Manajemen Mata Kuliah, Matriks Jadwal & Attendance Sentinel

- **Manajemen Mata Kuliah & SKS**: Kelola nama matkul, kode, dosen pengampu, ruangan, bobot SKS, hari, jam kuliah, dan label warna kustom.
- **Matriks Jadwal Kuliah Mingguan Visual**: Grid jadwal Senin–Sabtu (`06:00–16:00`) dengan blok warna proporsional dan penyorotan otomatis celah waktu belajar kosong (_Free Study Window_).
- **Attendance Sentinel (Presensi 16 Pertemuan & Editorial Bottom Sheet)**: Lacak status kehadiran per pertemuan (_Hadir, Sakit, Izin, Alfa_) melalui _floating bottom sheet_ editorial interaktif (`Ke-N` stepper & chip cepat `P1–P16`) dengan kalkulasi otomatis batas aman minimal kehadiran 75% dan sisa kuota absen.

### 4. Kalender Bulanan Penuh, Strip Mingguan & Garis Waktu Harian 24 Jam

- **Sakelar `Strip` | `Bulanan` (_Monthly Grid View_)**:
  - Beralih instan antara pita tanggal horizontal dan kisi kalender 1 bulan penuh (Senin–Minggu) dengan navigasi antarbulan (`<` / `>` & _horizontal swipe_).
  - Menampilkan indikator titik warna semantik deadline tugas, batang warna hari kuliah aktif, legenda ringkas, dan jumlah tugas bulanan.
- **Garis Waktu Harian 24 Jam (`00:00–24:00`)**:
  - Visualisasi jadwal kuliah dan tenggat tugas per jam, mendukung sakelar format **24 Jam** / **12 Jam (AM/PM)**, garis penanda waktu saat ini (_live time indicator_), dan _tap-to-schedule_ pada setiap slot jam.

### 5. FinTrack Mahasiswa (Buku Kas & Uang Harian Anak Kos)

- **Kalkulator _Safe-to-Spend Today_**: Menghitung batas aman pengeluaran makan & kebutuhan harian berdasarkan sisa saldo, anggaran amplop, dan sisa hari pada bulan berjalan.
- **Chip Pencatatan Pengeluaran Berulang 1-Ketuk (_1-Tap Frequent Expense Chips_)**: Menampilkan deretan chip otomatis dari riwayat pengeluaran terpopuler mahasiswa (atau _preset_ pintar anak kos) untuk mencatat pengeluaran harian dalam 1 ketukan lengkap dengan `SnackBar` tombol **Urungkan** (_Undo_).
- **Multi-Dompet & Live Currency Formatter**: Kelola saldo **Tunai**, **Bank**, dan **E-Wallet** dengan pemformatan titik ribuan Rupiah otomatis saat mengetik.
- **Amplop Anggaran Bulanan (_Envelope Budgeting_)**: Pantau penyerapan anggaran _Kos & Tagihan_, _Makan Harian_, _Kebutuhan Kuliah_, dan _Self-Reward_.
- **Patungan & Piutang Teman (_Split Bill & IOU Tracker_)**: Catat uang talangan teman atau pinjaman lengkap dengan aksi 1-ketuk **Tandai Lunas** dan analisis arus kas bulanan.

### 6. Studio Ekspor Jadwal (Wallpaper Lockscreen 9:16 PNG & PDF A4)

- **Ekspor Wallpaper 9:16 PNG**: Hasilkan gambar jadwal kuliah beresolusi tinggi dengan tema Obsidian Gelap (opsi tata letak Otomatis, 2 Kolom, atau 1 Kolom) yang langsung tersimpan ke Galeri perangkat (`Pictures/TaskApp`).
- **Ekspor Dokumen Ringkasan Studi (PDF A4)**: Cetak atau bagikan dokumen PDF berisi jadwal kuliah, dosen, ruangan, dan _checklist_ tugas aktif.

### 7. Pengingat Deadline Multi-Tier, Edge-to-Edge Safe Area & Full-State JSON Backup

- **Alarm Deadline 3 Tingkat**: Notifikasi terjadwal otomatis pada **H-1 Hari (19:00)**, **H-3 Jam**, dan **H-30 Menit** sebelum tenggat tugas dengan saluran audio alarm khusus dan banner layar kunci.
- **Perlindungan _Edge-to-Edge System Navigation Bar_**: Seluruh _bottom sheet_ dan layar sekunder memperhitungkan tinggi bilah navigasi sistem Android & _keyboard_ secara presisi (`AppTheme.bottomSystemAndKeyboardInset`) agar tombol aksi terbawah aman dari salah ketuk.
- **100% Offline-First & Full-State JSON Backup**: Seluruh data tersimpan di perangkat menggunakan **Hive NoSQL** tanpa akun/cloud wajib, dilengkapi fitur ekspor dan pemulihan cadangan JSON menyeluruh.

---

## 🏗️ Struktur Proyek

```text
lib/
├── main.dart                                 # Inisialisasi Hive, layanan notifikasi, MultiProvider
├── models/
│   ├── attendance_record.dart                # Model riwayat kehadiran per pertemuan kuliah
│   ├── finance_envelope.dart                 # Model amplop anggaran bulanan FinTrack
│   ├── finance_loan.dart                     # Model catatan patungan & piutang/hutang teman
│   ├── finance_settings.dart                 # Model pengaturan anggaran FinTrack
│   ├── finance_transaction.dart              # Model transaksi pemasukan & pengeluaran
│   ├── finance_wallet.dart                   # Model dompet (Tunai, Bank, E-Wallet)
│   ├── pomodoro_session_record.dart          # Model riwayat sesi belajar Pomodoro per matkul
│   ├── subject.dart                          # Model mata kuliah (SKS, dosen, ruang, jadwal, presensi)
│   ├── subtask.dart                          # Model sub-tugas
│   ├── task.dart                             # Model tugas (prioritas, tipe, kategori, lampiran)
│   └── user_profile.dart                     # Model profil akademik mahasiswa
├── providers/
│   ├── finance_provider.dart                 # State management FinTrack & kalkulasi Safe-to-Spend
│   ├── note_provider.dart                    # State management Sticky Notes, pin, filter & checklist
│   ├── settings_provider.dart                # State management tema, profil, pengingat & statistik fokus
│   ├── subject_provider.dart                 # State management mata kuliah, SKS & presensi
│   └── task_provider.dart                    # State management tugas, filter, pencarian & sinkronisasi alarm
├── screens/
│   ├── attachment_image_viewer_screen.dart   # Penampil lampiran foto internal (zoom, pan & share)
│   ├── attachment_pdf_viewer_screen.dart     # Pembaca dokumen PDF lampiran tugas tersemat
│   ├── calendar_screen.dart                  # Kalender Strip/Bulanan & garis waktu jadwal 24 jam
│   ├── finance_screen.dart                   # Layar utama FinTrack Mahasiswa
│   ├── home_screen.dart                      # Beranda, briefing kampus, filter ringkas & daftar tugas
│   ├── main_screen.dart                      # Shell navigasi bawah 5 tab utama & FAB kontekstual
│   ├── notes_screen.dart                     # Papan Catatan & Sticky Notes 2-kolom dengan checklist
│   ├── pomodoro_screen.dart                  # Menu Fokus: tab Timer Pomodoro, Ambient Sounds & Statistik
│   ├── profile_settings_screen.dart          # Pengaturan profil, uji alarm, backup JSON & dukungan kreator
│   ├── schedule_export_screen.dart           # Studio ekspor Wallpaper 9:16 PNG & dokumen PDF A4
│   ├── subject_detail_screen.dart            # Detail mata kuliah, matriks Attendance Sentinel & tugas terkait
│   └── subjects_screen.dart                  # Daftar mata kuliah & matriks jadwal mingguan
├── services/
│   ├── ambient_sound_service.dart            # Mesin multi-track audio mixer 9 suara ambient offline
│   ├── pomodoro_alert_service.dart           # Lonceng zen & notifikasi selesai sesi Pomodoro
│   ├── schedule_export_service.dart          # Generator PNG Wallpaper ke galeri & dokumen PDF A4
│   ├── storage_service.dart                  # Persistensi lokal Hive NoSQL & Full-State JSON Backup
│   ├── task_attachment_service.dart          # Pengelola penyimpanan berkas lampiran lokal (foto & PDF)
│   └── task_reminder_service.dart            # Penjadwal alarm deadline multi-tier (H-1, H-3 Jam, H-30 Menit)
├── utils/
│   ├── app_theme.dart                        # Sistem desain Material 3 (Light & Dark Editorial Mode)
│   ├── currency_input_formatter.dart         # Pemformat input pemisah ribuan Rupiah real-time
│   ├── date_formatter.dart                   # Utilitas format tanggal & hitung mundur bahasa Indonesia
│   └── external_link_helper.dart             # Pembuka tautan eksternal lintas platform & fallback clipboard
└── widgets/
    ├── add_loan_dialog.dart                  # Dialog catat patungan & piutang/hutang teman
    ├── add_subject_dialog.dart               # Dialog tambah/edit mata kuliah & jadwal
    ├── add_task_modal.dart                   # Modal tambah/edit tugas beserta pemilih lampiran
    ├── add_transaction_modal.dart            # Modal input cepat transaksi pemasukan/pengeluaran
    ├── adjust_wallet_dialog.dart             # Dialog penyesuaian saldo dompet
    ├── ambient_sounds_view.dart              # Tampilan mixer 9 Ambient Sounds (Master, Timer, Play All)
    ├── edit_envelope_dialog.dart             # Dialog atur batas anggaran amplop bulanan
    ├── finance_home_card.dart                # Kartu ringkas Safe-to-Spend Hari Ini di beranda
    ├── monthly_calendar_grid.dart            # Widget kisi kalender 1 bulan penuh & penanda titik warna
    ├── pomodoro_analytics_view.dart          # Tampilan statistik belajar, streak & heatmap 28 hari
    ├── record_absence_dialog.dart            # Editorial bottom sheet pencatatan presensi P1–P16
    ├── summary_card.dart                     # Kartu ringkasan beban SKS & progres tugas di beranda
    ├── support_creator_card.dart             # Kartu dukungan pengembang (Saweria, Ko-fi, Yapp.ink)
    ├── task_attachment_picker_sheet.dart     # Bottom sheet pemilih lampiran (Kamera, Galeri, PDF, URL)
    ├── task_attachment_tile.dart             # Kartu item lampiran berkas/tautan
    ├── task_card.dart                        # Kartu tugas di daftar beranda & kalender
    ├── task_detail_modal.dart                # Modal detail tugas, checklist sub-tugas & galeri lampiran
    ├── timetable_matrix_view.dart            # Matriks visual jadwal kuliah mingguan & slot waktu kosong
    └── wallpaper_schedule_widget.dart        # Kanvas render wallpaper jadwal kuliah 9:16
```

---

## 🚀 Cara Menjalankan Aplikasi

Pastikan Flutter SDK telah terpasang di perangkat Anda.

### 1. Jalankan di Desktop (Linux)

```bash
flutter run -d linux
```

### 2. Jalankan di Web Browser (Chrome)

```bash
flutter run -d chrome
```

### 3. Jalankan di HP Android / Emulator

Hubungkan smartphone Android Anda via kabel USB (aktifkan USB Debugging) atau buka Android Emulator, lalu jalankan:

```bash
flutter run
```

### 4. Build APK Rilis untuk Android

Untuk menghasilkan berkas installer `.apk` yang siap dipasang langsung di smartphone:

```bash
flutter build apk --release
```

Berkas APK akan tersedia di `build/app/outputs/flutter-apk/app-release.apk`.

---

## 💖 Dukung Pengembang (Support Me)

TaskApp dibangun dan dipelihara secara gratis, 100% offline-first, dan tanpa iklan. Jika aplikasi ini membantu aktivitas perkuliahan Anda, dukungan Anda sangat berarti untuk pengembangan fitur selanjutnya:

- **Saweria** (QRIS, GoPay, OVO, DANA): [saweria.co/yusufarrofi](https://saweria.co/yusufarrofi)
- **Ko-fi**: [ko-fi.com/yusufarrofi](https://ko-fi.com/yusufarrofi/)
- **Yapp.ink**: [yapp.ink/yusufarrofi21](https://yapp.ink/yusufarrofi21)
