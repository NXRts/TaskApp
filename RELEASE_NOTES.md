# TaskApp v2.11.0 — Papan Catatan & Sticky Notes Offline

> **TaskApp v2.11.0** menghadirkan halaman khusus **Catatan & Sticky Notes** untuk menyimpan pengumuman dosen, ide tugas/skripsi, rumus cepat, hingga daftar belanja kos lengkap dengan **checklist interaktif**, **6 palet warna kertas**, **pin catatan**, dan konversi 1-ketuk menjadi **Tugas Formal**—tetap **100% Offline-First** dan terintegrasi ke *Full-State JSON Backup*.
>
> Pembaruan ini ditandatangani dengan **Keystore Resmi Permanen** (`taskapp-release.jks`), sehingga Anda dapat **langsung mengunduh berkas APK dan menekan "Update" tanpa perlu mencopot aplikasi sebelumnya. Seluruh data perkuliahan, tugas, lampiran, presensi, catatan sticky notes, setelan Ambient Sounds, statistik belajar, dan buku kas FinTrack Anda tetap aman 100%**.

---

## ✨ Apa yang Baru di Versi 2.11.0 (Changelog)

### 1. 📝 Papan Catatan & Sticky Notes (`NotesScreen` & `NoteEditorModal`)

- **Akses 1-Ketuk dari Beranda**:
  - Ikon **Sticky Note** baru di kanan atas *header* Beranda lengkap dengan *badge* jumlah catatan aktif, tanpa memadati bilah navigasi bawah 5 tab.
- **Tampilan Papan Grid 2 Kolom & Daftar**:
  - Tata letak *masonry* 2 kolom yang berimbang sesuai tinggi catatan (bebas *clipping*) dan tombol pengubah ke tampilan daftar di *AppBar*.
  - Bagian terpisah **`DISEMATKAN`** dan **`CATATAN LAINNYA`** sehingga catatan penting selalu muncul paling atas.
- **6 Palet Warna Kertas Editorial & Checklist Interaktif**:
  - Pilih warna (*Kuning Hangat, Biru Fokus, Hijau Tenang, Merah Muda, Ungu Ide, Netral*) yang otomatis menyesuaikan *Dark Mode* dan *Light Mode*.
  - Tambahkan **Checklist Cepat** di dalam catatan yang dapat langsung dicentang dari papan utama maupun di dalam editor.
- **Kategori, Tautan Mata Kuliah, Pencarian & Konversi ke Tugas**:
  - Saring catatan berdasarkan **`Semua`**, **`Disematkan`**, **`Umum`**, **`Kuliah`**, **`Ide`**, dan **`Daftar`** (desain chip seragam dengan filter Beranda & bebas terpotong di tepi layar), serta pencarian instan berdasarkan judul, isi, kategori, maupun isi checklist.
  - Menu aksi kartu 1-ketuk: **`Sematkan di Atas`**, **`Salin Teks`**, **`Jadikan Tugas`** (membuka modal tugas baru dengan judul, deskripsi, mata kuliah, dan sub-tugas terisi otomatis), serta **`Hapus`** dengan tombol **`Urungkan`** (*Undo*).

### 2. 💾 Persistensi Hive & Backup JSON Menyeluruh (`StorageService`)

- Seluruh Sticky Notes tersimpan secara lokal di Hive dan ikut diekspor/dipulihkan melalui fitur **Ekspor & Impor Cadangan JSON** di menu Profil & Pengaturan.

---

## 📲 Panduan Instalasi & Pembaruan

1. Unduh berkas **`TaskApp-v2.11.0.apk`** dari daftar **Assets** di bawah.
2. Buka berkas APK di ponsel Android Anda dan pilih tombol **"Update"**.
3. Aplikasi akan langsung terbarukan ke **v2.11.0**. Seluruh data tugas, lampiran berkas, catatan sticky notes, statistik belajar, dan keuangan Anda tetap utuh 100%.
