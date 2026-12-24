## Change Log

| Versi | Tanggal | Perubahan |
|---|---|---|
| 0.1 | 2026-12-06 | Draf awal: token mengikuti kode, selisih terhadap mockup Stitch, komponen CMP-P01 s.d. P27, status standar, inventaris SCR-P01 s.d. P46, catatan membangun dari mockup, bank teks, aksesibilitas, aset. Menggantikan `Relaxplan_Design.md` sebagai acuan implementasi (file itu tetap dipakai sebagai masukan Stitch). |
| 0.8 | 2026-12-09 | TASK-P023: SCR-P22 (Perbarui aplikasi) dibangun. Belum dijalankan. |
| 0.7 | 2026-12-08 | TASK-P024: SCR-P20 (Hapus akun) dan SCR-P47 (teks Ketentuan dan Privasi) dibangun; menu akun sementara di Beranda; tautan teks hukum di Daftar. Belum dijalankan. |
| 0.6 | 2026-12-07 | TASK-P021: SCR-P03 s.d. SCR-P06 dibangun (catatan di bagian 4); sapaan bernama dan tombol Keluar sementara di Beranda. Belum dijalankan. |
| 0.5 | 2026-12-07 | TASK-P034: SCR-P09 (Beranda) dibangun; CMP-P04 dan `ProgressRing` (CMP-P05) dibangun; selisih terhadap spesifikasi dicatat. |
| 0.4 | 2026-12-07 | TASK-P033: SCR-P11 (Detail tugas) dibangun; kartu tugas memuat hitungan dan bilah progres subtugas; subtugas dikelola di Detail, bukan di sheet SCR-P10. |
| 0.3 | 2026-12-06 | TASK-P032: SCR-P10 dan SCR-P12 dibangun; status standar per layar; komponen CMP-P02, P03, P07, P08, P09, P10, P18 dibangun; selisih terhadap spesifikasi dicatat. |
| 0.2 | 2026-12-06 | TASK-P025: pemetaan `TextTheme` dicatat; token diimplementasikan di `core/theme`. |
| 0.9 | 2026-12-09 | TASK-P041: SCR-P07 dibangun (kartu Notifikasi, Pengingat tepat waktu, panduan baterai; rute `/setup` sekali dan `/reminders` dari menu akun); kartu pengingat di Beranda saat notifikasi mati. Jam tidur menunggu Fase 2; teks footer "menu akun" menggantikan "Pengaturan" sampai P053. Belum dijalankan. |
| 0.10 | 2026-12-10 | TASK-P053: SCR-P18 (Pengaturan, Fase 1) dibangun; CMP-P13 bernama `SettingsTile`; menu akun sementara di Beranda diganti ikon Pengaturan; teks footer Penyiapan kembali menyebut Pengaturan. Belum dijalankan. |
| 0.11 | 2026-12-10 | TASK-P054: SCR-P21 (Kontak bantuan) dibangun; baris di SCR-P18; bank teks Kontak bantuan. Belum dijalankan. |
| 0.12 | 2026-12-10 | TASK-P035: SCR-P02 (Onboarding) dibangun; CMP-P15 `SyncStatusChip`, CMP-P16 `OfflineBanner`, CMP-P17 `PageIndicator` dibangun; tabel status per layar dilengkapi (SCR-P01, P02, P03 s.d. P06, P07, P18, P21) dan kolom offline Beranda diperbarui. Belum dijalankan. |
| 0.13 | 2026-12-10 | TASK-P035 Done: SCR-P02, CMP-P15 s.d. P17, dan tabel status per layar terverifikasi (uji manual founder). |
| 0.14 | 2026-12-10 | TASK-P036: bagian 9 (Aksesibilitas) ditinjau terhadap kode dan dilengkapi catatan implementasi. Belum dijalankan. |
| 0.15 | 2026-12-10 | TASK-P036 Done: catatan implementasi bagian 9 terverifikasi. |
| 0.16 | 2026-12-10 | TASK-P063: teks saklar Pengaturan menjadi "Sembunyikan judul di notifikasi" (notifikasi berjudul netral). |
| 0.17 | 2026-12-10 | Alur Bagi dengan AI (SCR-P13 s.d. P17): teks metode netral sesuai OQ-P1. Hanya docs. |
| 0.18 | 2026-12-11 | TASK-P022: SCR-P08 dibangun sebagai gerbang consent AI (belum dipasang; TASK-P050). Belum dijalankan di perangkat. |
| 0.19 | 2026-12-12 | TASK-P050: SCR-P13, P14, P17 dibangun (sederhana) dan hasil sementara; CMP-P11 `AiHintCard` di Beranda. Belum dijalankan di perangkat. |
| 0.21 | 2026-12-12 | TASK-P052: SCR-P15 (Terapkan, sisa jatah), SCR-P16 (sukses dan Batalkan), SCR-P17 (hitung mundur 429) dibangun. Belum dijalankan di perangkat. |
| 0.22 | 2026-12-12 | TASK-P075: SCR-P27 (siap mulai), SCR-P28 (timer berjalan), SCR-P30 (ringkasan sesi) dibangun sederhana (fungsi dulu). Belum dijalankan di perangkat. |
| 0.23 | 2026-12-12 | TASK-P076: SCR-P29 (istirahat) dibangun dengan CMP-P22 `BreakReminderCard`; ringkasan SCR-P30 menawarkan istirahat; baris "Fokus dan jeda" dan sheetnya di Pengaturan (SCR-P18). Belum dijalankan di perangkat. |
| 0.35 | 2026-12-14 | TASK-P083 kelompok O: SCR-P02 dan SCR-P07 diselaraskan dengan mockup O1 s.d. O5 (panel ilustrasi, `BrandMark`, saklar notifikasi, baris jam tidur, tombol menempel di bawah); selisih dicatat di progress (Daftar Selisih Mockup, OQ-P45, OQ-P46). Belum dijalankan di perangkat. |
| 0.24 | 2026-12-13 | TASK-P077: SCR-P31 (tidur dan istirahat) dibangun, jam tidur ditambahkan ke SCR-P07, baris "Tidur dan istirahat" di SCR-P18. Belum dijalankan di perangkat. |
| 0.25 | 2026-12-13 | TASK-P079: SCR-P33 dan CMP-P23 dibangun sederhana (aksi berupa tombol, bukan geser); lonceng dengan lencana `primary` di bar atas Beranda. Belum dijalankan di perangkat. |
| 0.26 | 2026-12-13 | TASK-P080: SCR-P34 (Pencarian) dibangun sederhana; tombol cari di Beranda dan Tugas; `InputField` mendapat `autofocus`. Belum dijalankan di perangkat. |
| 0.27 | 2026-12-13 | OQ-DP2 diputuskan: navigasi bawah mengikuti desain Stitch founder (CMP-P06, bagian 6). TASK-P080 Done. Hanya docs. |
| 0.28 | 2026-12-13 | TASK-P072: CMP-P06 (navigasi bawah) dibangun sebagai `AppBottomNavBar`; tab Catatan sementara ("Segera hadir"); FAB dan ikon timer di Beranda dihapus; blok waktu di formulir tugas (SCR-P10). Belum dijalankan di perangkat. |
| 0.29 | 2026-12-13 | TASK-P073: SCR-P24 (Jadwal minggu) dan SCR-P26 (Pilih tampilan) dibangun sederhana; CMP-P19 `WeekStrip` dibangun (titik penanda `brandSoft`, maks. 3); chip "Dari AI" (CMP-P02). Belum dijalankan di perangkat. |
| 0.30 | 2026-12-13 | TASK-P073 Done: SCR-P24, SCR-P26, dan CMP-P19 terverifikasi (uji manual founder). Hanya docs. |
| 0.31 | 2026-12-13 | TASK-P074: SCR-P25 (Jadwal bulan) dibangun sederhana; CMP-P28 `MonthGrid` ditambahkan; chip "Bentrok" dan tautan "Atur ulang" di blok timeline; SCR-P26 berisi tiga pilihan. Bentrok di SCR-P15 belum dibuat. Belum dijalankan di perangkat. |
| 0.32 | 2026-12-14 | TASK-P078: SCR-P32 (dialog bentrok jam tidur) dibangun sederhana; chip "Lewat jam tidur" di blok timeline (CMP-P20); saklar saran di SCR-P31. Belum dijalankan di perangkat. |
| 0.33 | 2026-12-14 | TASK-P078 Done: SCR-P32, chip "Lewat jam tidur", dan saklar saran di SCR-P31 terverifikasi (uji manual founder). Hanya docs. |
| 0.34 | 2026-12-14 | TASK-P083 ditambahkan: menyelaraskan semua layar dengan mockup (RULE-P056). Mockup SCR-P32 (kelompok P4) dan SCR-P16 (A4) diterima; selisih dicatat di progress.md. Hanya docs. |
| 0.36 | 2026-12-14 | TASK-P083 kelompok O dikonfirmasi founder; kelompok B: SCR-P09 (Beranda) diselaraskan dengan mockup B (bar atas dengan avatar dan ikon kilau, kartu progres, `AiHintCard` satu baris, tombol putar, `CategoryTile`, tab berjumlah, baris lipat Selesai); warna chip prioritas di CMP-P03. Belum dijalankan di perangkat. |
| 0.37 | 2026-12-14 | TASK-P083 kelompok B dikonfirmasi founder; kelompok T: SCR-P09 keadaan kosong (mockup 7) dan SCR-P10 (mockup 8) diselaraskan; `HomeEmptyView`, "Detail lainnya", subtugas sementara. Belum dijalankan di perangkat. |
| 0.38 | 2026-12-14 | TASK-P083 kelompok T dikonfirmasi founder; SCR-P09 (keadaan kosong) dan SCR-P10 terverifikasi. Tanpa perubahan perilaku. |
| 0.39 | 2026-12-14 | TASK-P083 kelompok A: SCR-P13 (Bagi dengan AI, input) diselaraskan dengan mockup 9; `StepProgressBar` (CMP-P17 varian segmen), stepper waktu per hari, lingkaran hari, tombol menempel di bawah. Belum dijalankan di perangkat. |
| 0.40 | 2026-12-14 | TASK-P083 kelompok A dikonfirmasi founder; SCR-P13 terverifikasi. Tanpa perubahan perilaku. |
| 0.41 | 2026-12-14 | TASK-P083 kelompok A (mockup 10): SCR-P14 (Bagi dengan AI, memuat) diselaraskan: panel ilustrasi, kerangka tiga baris, tombol "Batal" (OQ-P54). Belum dijalankan di perangkat. |
| 0.42 | 2026-12-14 | TASK-P083 kelompok A (mockup 11): SCR-P15 (pratinjau) diselaraskan: panel ringkasan, garis waktu dengan kartu "Hari istirahat", CMP-P12 dapat dibuka, bilah bawah "Terapkan" dan "Susun ulang" (OQ-P55). Belum dijalankan di perangkat. |
| 0.43 | 2026-12-14 | TASK-P083 kelompok A3 dikonfirmasi founder (SCR-P15 terverifikasi); kelompok A4 (mockup 12): SCR-P16 (sukses) diselaraskan: penanda sukses, kartu ringkasan tugas, "Lihat jadwal", "Batalkan" dengan keterangan hitung mundur (OQ-P56). Belum dijalankan di perangkat. |
| 0.44 | 2026-12-14 | TASK-P083 kelompok A4 dikonfirmasi founder; kelompok J (mockup 13): SCR-P24 diselaraskan; CMP-P19 (latar kolom, geser), CMP-P20 (kartu beraksen kiri, berdampingan bila dua blok bentrok, baris "Waktu tidur"), CMP-P02 varian rapat. Belum dijalankan di perangkat. |
| 0.45 | 2026-12-14 | TASK-P083 kelompok J dikonfirmasi founder; kelompok J2 (mockup 14): SCR-P25 selaras mockup (kartu kalender, daftar kartu, tombol tambah). Belum dijalankan di perangkat. |
| 0.46 | 2026-12-14 | TASK-P083 kelompok J2 dan A2 dikonfirmasi founder; SCR-P25 dan SCR-P14 terverifikasi. |
| 0.47 | 2026-12-14 | TASK-P083 kelompok D (mockup 15): SCR-P11 selaras mockup (panel kepala, kartu Tanggal dan Waktu, menu status, bilah bawah); Lampiran dan Catatan belajar menunggu Fase 3. Belum dijalankan di perangkat. |
| 0.48 | 2026-12-14 | TASK-P083 kelompok D dikonfirmasi founder (SCR-P11 terverifikasi); kelompok V (mockup 16): SCR-P26 selaras mockup (empat kartu, lingkaran pilihan, "Terapkan tampilan"; Eisenhower dan Kanban "Segera hadir"). Belum dijalankan di perangkat. |
| 0.49 | 2026-12-14 | TASK-P083 kelompok V dikonfirmasi founder (SCR-P26 terverifikasi); kelompok F (mockup 17): SCR-P27 selaras mockup (segmen, cincin dengan "+5 menit", kartu tugas baru, titik siklus, tombol bulat, panel jeda). Belum dijalankan di perangkat. |
| 0.50 | 2026-12-14 | TASK-P083 kelompok S: SCR-P30 selaras mockup 20. Belum dijalankan. |
| 0.51 | 2026-12-14 | TASK-P093: layar Catatan baru dan ubah (mockup 22) dibangun, tanpa toolbar format dan lampiran. Belum dijalankan. |
| 0.52 | 2026-12-14 | TASK-P095: Tracker belajar (mockup 24) dibangun, tanpa kartu Relaxmate. Belum dijalankan. |
| 0.53 | 2026-12-14 | TASK-P083 kelompok P: Pengaturan (mockup 25) selaras, tujuh elemen belum ada fitur dilaporkan. Belum dijalankan. |
| 0.54 | 2026-12-14 | TASK-P083 kelompok T: SCR-P31 selaras mockup 26, tanpa jam tidur akhir pekan. Belum dijalankan. |
| 0.55 | 2026-12-14 | TASK-P083 kelompok N: SCR-P33 dan CMP-P23 selaras mockup 27 (tab, grup hari, geser Tunda dan Hapus). Belum dijalankan. |
| 0.56 | 2026-12-15 | SCR-P33 dan CMP-P23 (mockup 27) dikonfirmasi founder. Hanya label. |
| 0.57 | 2026-12-15 | TASK-P083 kelompok K: SCR-P32 selaras mockup 28 (kartu pilihan, Terapkan pilihan, Kembali); perilaku besok pagi dan slot kosong belum dibangun. Belum dijalankan. |
| 0.58 | 2026-12-15 | SCR-P32 (mockup 28) dikonfirmasi founder. Hanya label. |
| 0.59 | 2026-12-15 | SCR-P02 didesain ulang (mockup Onboarding ulang): nama tanpa logo, panel lavender berikon sementara. Belum dijalankan. |
| 0.60 | 2026-12-15 | SCR-P02 (desain ulang) dikonfirmasi founder. Hanya label. |
| 0.61 | 2026-12-15 | TASK-P083 kelompok X: SCR-P03 dan SCR-P04 selaras mockup 5 dan 6 (tanpa nama aplikasi, syarat kata sandi, persetujuan bertautan, tautan di dasar layar); Google diabaikan. Belum dijalankan. |
| 0.62 | 2026-12-15 | SCR-P03 dan SCR-P04 (mockup 5 dan 6) dikonfirmasi founder. Hanya label. |
| 0.63 | 2026-12-15 | SCR-P07 selaras mockup 7 (dua kartu terpisah, kalimat Pengaturan di bawah kartu). Belum dijalankan. |
| 0.64 | 2026-12-15 | SCR-P07 (mockup 7) dikonfirmasi founder. Hanya label. |
| 0.65 | 2026-12-15 | SCR-P46 dan layar chat Relaxmate dihapus; teks Akun dan Hapus akun tidak lagi menyebut Relaxmate (selaras kode). Belum dijalankan. |
| 0.66 | 2026-12-17 | SCR-P24 selaras mockup 18 (Jadwal harian): blok bentrok ditumpuk dalam satu baris jam (tidak lagi berdampingan; CMP-P20), tanpa kotak centang dan berbendera prioritas; rentang jam "08.00 - 10.00" berikon jam; ringkasan bentrok bertepi `warning`. Belum dijalankan. |
| 0.67 | 2026-12-17 | SCR-P24 (mockup 18) dikonfirmasi founder. SCR-P25 selaras mockup 19: kartu hari terpilih berisi rentang jam di atas judul, lalu kategori (titik), "Dari AI" dan prioritas sebagai teks polos. Belum dijalankan. |
| 0.68 | 2026-12-17 | SCR-P25 (mockup 19) dikonfirmasi founder. SCR-P26 selaras mockup 20: kotak ikon lavender seragam (putih bila terpilih), keterangan kartu diubah; Eisenhower dan Kanban tetap "Segera hadir". SCR-P32 (mockup 21) sudah selaras; selisih di OQ-P44. Belum dijalankan. |
| 0.69 | 2026-12-17 | SCR-P27 dan P28 selaras mockup 22 dan 23, Detail tugas (mockup 24) dan dialog keluar (mockup 25) dibangun; latar lavender muda; X saat berjalan membuka dialog keluar. Selisih di OQ-P91. Belum dijalankan. |
| 0.71 | 2026-12-19 | TASK-P135: SCR-P26 Eisenhower dapat dipilih; sheet "Tampilan Jadwal" di Pengaturan; baris "Tampilan awal" menjadi "Tampilan jadwal"; bawaan `schedule`. Belum diuji. |
| 0.72 | 2026-12-19 | Bagian 2 "Tema warna" (enam palet, peran, warna tetap, kontras); SCR-P48 Tema (FR-P036). Hanya dokumen; belum ada kode. |
| 0.73 | 2026-12-19 | TASK-P138: pastel Sky, Mint, Peach bukan alias lagi; token bendera prioritas; OQ-DP1 diputuskan. Belum dijalankan. |
| 0.74 | 2026-12-19 | OQ-P136 dan OQ-P137 diputuskan: peta peran tema ke token (`border` tetap, `hairline` token terpisah, pastel kategori dipisah dari `soft`), tema sebelum masuk dan offline. Hanya dokumen. |
| 0.75 | 2026-12-19 | TASK-P137: aturan turunan `navHover` per tema. |
| 0.76 | 2026-12-19 | OQ-P138 diputuskan: `hairline` hanya pemisah baris, kartu info memakai `tint`, titik tugas `primary` (putih di tanggal terpilih). |
| 0.77 | 2026-12-19 | OQ-P144 diputuskan: tiga loop tak hingga diizinkan (bagian Gerak). |
| 0.78 | 2026-12-19 | TASK-P145: SCR-P14 (memuat) dan SCR-P16 (sukses) beranimasi; usulan yang tiba tertahan sekitar 850 ms di layar memuat sebelum Pratinjau (tanpa penundaan bila pengurangan gerak aktif). |
| 0.79 | 2026-12-19 | Logo akhir terpasang (`AppLogo`, ikon adaptif) di Tentang dan Splash; Onboarding, Masuk, Daftar tetap teks (OQ-P154). Belum dijalankan. |
