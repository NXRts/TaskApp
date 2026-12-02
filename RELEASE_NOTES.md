# TaskApp v2.10.0 — Smart Filter Bar, 1-Tap FinTrack Expense Chips & Editorial Attendance Sheet

> **TaskApp v2.10.0** menghadirkan **Baris Filter Cerdas Beranda per Mata Kuliah & Jenis Tugas**, **Chip Pencatatan Pengeluaran Berulang 1-Ketuk di FinTrack**, perombakan penuh **Modal Presensi Perkuliahan menjadi *Modern Editorial Bottom Sheet***, serta perlindungan menyeluruh ***Edge-to-Edge System Navigation Bar*** di ponsel Android agar seluruh tombol bawah bebas dari salah ketuk.
>
> Pembaruan ini ditandatangani dengan **Keystore Resmi Permanen** (`taskapp-release.jks`), sehingga Anda dapat **langsung mengunduh berkas APK dan menekan "Update" tanpa perlu mencopot aplikasi sebelumnya. Seluruh data perkuliahan, tugas, lampiran, presensi, setelan Ambient Sounds, statistik belajar, dan buku kas FinTrack Anda tetap aman 100%**.

---

## ✨ Apa yang Baru di Versi 2.10.0 (Changelog)

### 1. 🗂️ Filter Cerdas Beranda per Mata Kuliah & Jenis Tugas (*Smart Subject & TaskType Filter Bar*)

- **Penyaringan Kontekstual Instan di Beranda (`HomeScreen` & `TaskProvider`)**:
  - Menyaring daftar tugas secara *real-time* berdasarkan **Mata Kuliah aktif** (dilengkapi indikator titik warna masing-masing matkul) dan **Jenis Tugas** (**Praktikum**, **Kuis**, **Kelompok**, **UTS / UAS**, **Individu**).
  - Bekerja selaras dengan kolom pencarian kata kunci serta tab status (*Aktif / Terlambat / Selesai*), lengkap dengan chip dinamis **`Reset Filter`** untuk menghapus seluruh filter kontekstual dalam 1 ketukan.

### 2. ⚡ Chip Pencatatan Pengeluaran Berulang 1-Ketuk di FinTrack (*1-Tap Frequent Expense Chips*)

- **Deretan Chip `CATAT CEPAT 1-KETUK` Otomatis (`FinanceProvider` & `FinanceScreen`)**:
  - Memanfaatkan riwayat `FinanceTransaction` lokal di Hive untuk mengekstrak pengeluaran harian mahasiswa yang paling sering berulang (seperti makan siang, kopi, air galon, atau parkir) beserta *preset* awal pintar saat riwayat masih kosong.
  - Satu ketukan langsung mencatat transaksi ke dompet terkait, memperbarui kalkulasi *Safe-to-Spend Hari Ini*, dan memunculkan notifikasi konfirmasi lengkap dengan tombol **`Urungkan`** (*Undo*).

### 3. 📋 Redesain Modal Presensi Perkuliahan Bergaya Editorial (*Editorial Attendance Bottom Sheet*)

- **Floating Bottom Sheet Serasi dengan FinTrack (`RecordAbsenceDialog`)**:
  - Menggantikan dialog standar menjadi *floating bottom sheet* modern lengkap dengan *drag handle*, nama mata kuliah, dan informasi sisa kuota absen.
  - **Kartu Fokus `PERTEMUAN PERKULIAHAN`**: Beraksen warna dinamis sesuai status kehadiran aktif, dilengkapi indikator besar **`Ke-N`**, tombol stepper **`[-]` / `[+]`**, dan deretan chip cepat **`P1`–`P16`** dengan titik penanda pertemuan yang sudah tercatat.
  - **Grid 2×2 `PILIH STATUS KEHADIRAN` Kontras Tinggi**: Ikon semantik (*Hadir*, *Sakit*, *Izin*, *Alfa*) tampil cerah dan mudah dibaca di *dark mode* maupun *light mode*, dipadukan dengan kolom catatan *filled*, pil tanggal ringkas, dan tombol aksi dinamis + **`Reset`**.

### 4. 📱 Perlindungan *Navigation Bar* HP Android & Penyempurnaan UI Mobile

- **Bebas Tertimpa *System Navigation Bar* (`AppTheme.bottomSystemAndKeyboardInset`)**:
  - Seluruh *modal bottom sheet* (Detail Tugas, Buat/Edit Tugas, Tunda/Hapus Tugas, Pemilih Lampiran, Presensi, FinTrack, Selesai Sesi Fokus, dan Slot Jeda Kosong) serta halaman penuh sekunder kini menghitung tinggi *navigation bar* Android (3 tombol maupun gestur) dan *keyboard* secara presisi, sehingga tombol paling bawah tidak lagi tertimpa tombol *Back/Home/Recents* HP.
- **`SnackBar` Editorial Kontras Tinggi & *Auto-Dismiss* 3 Detik (`AppTheme.showEditorialSnackBar`)**:
  - Memperjelas keterbacaan tombol **`Urungkan`** dengan pil kontras tinggi serta menambahkan *timer* penutup otomatis 3 detik yang dijamin menutup notifikasi meskipun fitur aksesibilitas Android aktif.
- **Perbaikan *Overflow* Layar Sempit**:
  - Merapikan *header* `SummaryCard`, kartu utama *Safe-to-Spend* FinTrack, dan label pada modal tugas agar tampil bersih tanpa teks terpotong di berbagai ukuran layar ponsel.

---

## 📲 Panduan Instalasi & Pembaruan

1. Unduh berkas **`TaskApp-v2.10.0.apk`** dari daftar **Assets** di bawah.
2. Buka berkas APK di ponsel Android Anda dan pilih tombol **"Update"**.
3. Aplikasi akan langsung terbarukan ke **v2.10.0**. Seluruh data tugas, lampiran berkas, catatan akademik, statistik belajar, dan keuangan Anda tetap utuh 100%.
