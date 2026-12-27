# TaskApp v2.10.1 — Completed Task Timestamps & Compact Home Filter Pickers

> **TaskApp v2.10.1** memperbaiki tampilan status waktu pada tugas yang sudah selesai agar menampilkan kapan tugas tersebut diselesaikan (bukan label "Terlewat"), serta menyempurnakan baris filter Beranda menjadi **Pilihan Filter Ringkas Mata Kuliah & Jenis Tugas** yang jauh lebih rapi dan nyaman digunakan.
>
> Pembaruan ini ditandatangani dengan **Keystore Resmi Permanen** (`taskapp-release.jks`), sehingga Anda dapat **langsung mengunduh berkas APK dan menekan "Update" tanpa perlu mencopot aplikasi sebelumnya. Seluruh data perkuliahan, tugas, lampiran, presensi, setelan Ambient Sounds, statistik belajar, dan buku kas FinTrack Anda tetap aman 100%**.

---

## ✨ Apa yang Baru di Versi 2.10.1 (Changelog)

### 1. ✅ Stempel Waktu Penyelesaian Tugas (`TaskCard` & `TaskDetailModal`)

- **Menghilangkan Label "Terlewat" pada Tugas Selesai**:
  - Kartu tugas di tab **Selesai** kini menampilkan informasi relatif waktu penyelesaian seperti **`Selesai hari ini`** atau **`Selesai N hari lalu`** (`DateFormatter.formatCompletedRelative`) alih-alih `Terlewat N hari`.
- **Detail Hari, Tanggal & Jam di Modal Detail Tugas**:
  - Saat membuka detail tugas yang sudah selesai, kini tampil baris khusus berwarna hijau bertuliskan **`Selesai N hari lalu • Hari, DD Bln YYYY • HH:mm`** (contoh: `Selesai 3 hari lalu • Kamis, 24 Des 2026 • 14:30`).
  - Informasi status penyelesaian tersebut juga disertakan saat menyalin ringkasan tugas ke clipboard, serta fallback aman untuk tugas lama yang diselesaikan sebelum pencatatan `completedAt`.

### 2. 🗂️ Pilihan Filter Ringkas Mata Kuliah & Jenis Tugas di Beranda (`HomeScreen`)

- **Compact Picker Pills (`Semua Matkul` & `Jenis Tugas`)**:
  - Menggantikan deretan _chip_ horizontal yang panjang dengan dua pil pemilih ringkas yang membuka _bottom sheet_ pemilih **Mata Kuliah** (lengkap dengan indikator titik warna) dan **Jenis Tugas** (_Praktikum, Kuis, Kelompok, UTS / UAS, Individu_), serta tombol ikon cepat **`Reset Filter`**.

### 3. 📖 Pembaruan Dokumentasi (`README.md`)

- Sinkronisasi struktur berkas proyek (`lib/`) dan daftar fitur terbaru di `README.md`.

---

## 📲 Panduan Instalasi & Pembaruan

1. Unduh berkas **`TaskApp-v2.10.1.apk`** dari daftar **Assets** di bawah.
2. Buka berkas APK di ponsel Android Anda dan pilih tombol **"Update"**.
3. Aplikasi akan langsung terbarukan ke **v2.10.1**. Seluruh data tugas, lampiran berkas, catatan akademik, statistik belajar, dan keuangan Anda tetap utuh 100%.
