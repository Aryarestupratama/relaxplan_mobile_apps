# OQ animasi yang sudah diputuskan (2026-12-19)

Diputuskan founder 2026-12-19: OQ-P145 (wakelock dan kartu berbagi dibangun sekarang sebagai FR-P053 dan FR-P054; privasi kartu bawaan mati, rincian di OQ-P151b); OQ-P146 (Batal selalu tampil, "Sebentar lagi ya" setelah ~10 dtk, "Menyesuaikan porsi tiap hari" disetujui, ukuran ikut mockup final, jeda 850 ms dipertahankan dan dilewati saat pengurangan gerak); OQ-P147 s.d. OQ-P150 sesuai usulan (slide 1 s.d. 3 menunggu OQ-P75; Lupa sandi tanpa gerak sebelum terkirim; Kanban tanpa `AnimatedList`, Tracker tanpa gerak; SVG lacak diterima dengan dua warna dan boleh menggantikan lingkaran berikon buku).

Teks asli baris:

| ID | Pokok | Memblokir | Status |
|---|---|---|---|
| OQ-P145 | Di luar PRD dan belum ada di pubspec: kartu berbagi rekap (`share_plus`, `gal`; terkait OQ-P100), `wakelock_plus` saat timer fokus. Perlu FR atau masuk `TODO-LATER.md`; tiap paket dicatat di Architecture 12 | P147 (wakelock), P148 (kartu berbagi) | Open |
| OQ-P146 | Asumsi P145 (bukan di dokumen tugas, mohon dikonfirmasi): (a) "Batal" tetap tampil sepanjang memuat (dokumen: tampil setelah ~10 dtk bersama "Sebentar lagi ya"); (b) langkah ke-3 "Menghindari jam tidur" diganti "Menyesuaikan porsi tiap hari" karena AI tidak menerima data tidur (RULE-P082); (c) lingkaran sukses `tint` 72 dp (mockup 16 memakai `soft` 64 dp) dan panel memuat 200 dp (mockup 10: 144 dp) mengikuti dokumen tugas; (d) usulan yang tiba tertahan sekitar 850 ms di layar memuat sebelum Pratinjau; (e) gerak berulang saat memuat (denyut kerangka, kedip titik, sparkle) hanya selama layar itu tampil, bukan loop tak hingga ke-4 | - | Open |
| OQ-P147 | Asumsi P146 (spesifikasi gerak per slide dari dokumen animasi tidak ada di repo; mohon dikonfirmasi atau kirim ulang): (a) semua slide: lingkaran penanda membesar 0,7 ke 1 (`easeOutBack`) sambil memudar, 500 ms, lalu judul dan keterangan muncul bergantian (`Staggered`), diputar ulang tiap slide tampil; (b) slide 4: tiga bintang `primary` berkedip (opasitas 0,35 sampai 1, periode 2,8 dtk, fase berbeda) di sekitar lingkaran; (c) slide 1 s.d. 3 tanpa gerak khusus per ikon (ikon panel masih sementara, OQ-P75) | P146 | Open |
| OQ-P148 | Asumsi P149 (spesifikasi gerak per layar tidak ada di repo; mohon dikonfirmasi atau kirim ulang): (a) Galat umum: lingkaran awan melayang `Floating` (amplitudo 4 dp, 3,2 dtk) = loop ke-3, berhenti saat pengurangan gerak; (b) Pencarian kosong, Lupa sandi (terkirim), Cek email, dan Pengingat layar penuh: ikon mendarat satu kali (`LandIn`: 0,7 ke 1, pudar, 500 ms); (c) formulir Lupa sandi sebelum terkirim dan layar Cek email tanpa gerak lain; ikon lain statis | P149 | Open |
| OQ-P149 | Asumsi P150 (spesifikasi tidak ada di repo): (a) centang tugas: membesar 1 ke 1,18 lalu kembali, 250 ms, hanya saat berubah ke selesai; (b) tombol "+" bawah mengecil ke 0,92 saat ditekan; (c) `AppChip` dan sorotan target seret Kanban berganti halus 150 ms; (d) `ProgressBar` (Kanban, Tracker belajar, kartu tugas, dll.) bergerak 350 ms saat nilainya berubah, tanpa gerak saat pertama tampil; (e) toast (`Snack`) tetap animasi bawaan Material; (f) kartu Kanban pindah kolom belum diberi gerak khusus (butuh `AnimatedList`, usulan) dan penanda hari di kartu minggu Tracker tidak diubah | P150 | Open |
| OQ-P150 | Asumsi P151: (a) `meja_belajar.svg` dilacak tangan dari PNG kiriman founder (bukan ekspor vektor asli), jadi bentuk bisa sedikit berbeda; bila ada SVG asli, cukup timpa berkas itu; (b) ilustrasi menggantikan lingkaran lavender berikon buku di Beranda kosong (240 x 156 dp); (c) `flutter_svg ^2.2.0` ditambahkan di `pubspec.yaml`, `pubspec.lock` belum ikut (jalankan `flutter pub get`); (d) latar putih meja tetap putih, hanya `#0A2244` dan `#DED4FF` yang mengikuti tema | P151 | Open |

Entri Log Sesi yang dipindahkan:

| 2026-12-19 | P146 dibangun (panel Onboarding masuk dengan skala dan pudar, judul `Staggered`, bintang slide 4 berkedip = loop ke-1); OQ-P147 dicatat; menunggu uji. Next: P149. |

OQ-P151 (diputuskan 2026-12-19): (a) asumsi gerak Fokus disetujui; (b) kartu berbagi hanya data umum, switch Nama tugas, Data tidur, Namaku OFF tiap layar Bagikan dibuka dan tidak diingat, pratinjau sama dengan gambar, dibuat di perangkat.

Teks asli:

| OQ-P151 | Asumsi P147 (spesifikasi gerak tidak ada di repo; mohon dikonfirmasi): (a) busur timer bergerak linear 1 dtk antar ketukan detik; cincin fokus "bernapas" skala 1 ke 1,025, 4 dtk = loop tak hingga ke-2 (hanya timer fokus, bukan istirahat); (b) pergantian fase (siap, fokus, istirahat, dihentikan, ringkasan) memudar 300 ms; (c) istirahat: judul dan tiga kartu `Staggered`; dihentikan: ikon `LandIn` lalu teks `Staggered`; ringkasan: kotak `LandIn`, `DrawnCheck` tanpa haptic, teks dan kartu `Staggered`, angka statistik tanpa `CountUp`; (d) wakelock aktif untuk fokus dan istirahat, dilepas saat sesi berhenti atau layar ditutup. **(b) FR-P054:** "privasi bawaan mati" ambigu: apakah mode privasi (sembunyikan angka dan nama tugas) mati sehingga kartu menampilkan semuanya, atau data pribadi tidak tampil kecuali dinyalakan? Mohon dipastikan sebelum P148 membangun kartu berbagi | P147 (a, c, d), P148 (b) | Open |

Log Sesi dipindah:

| 2026-12-19 | P146 di-push founder; Done. P149 dibangun (`LandIn` baru; awan Galat umum melayang = loop ke-3; ikon mendarat di Pencarian kosong, Lupa sandi, Cek email, Pengingat layar penuh); OQ-P148 dicatat; menunggu uji. Next: P150. |

Log Sesi dipindah (P148):

| 2026-12-19 | P149 di-push founder; Done. P150 dibangun (centang tugas pop, tombol "+" tekan, `AppChip`, target seret Kanban, `ProgressBar` animatif); OQ-P149 dicatat; menunggu uji. Next: P151 (butuh SVG). |

Log Sesi dipindah (P148 Done):

| 2026-12-19 | P150 di-push founder; Done. P151 dibangun (`meja_belajar.svg` dari PNG founder, `ThemedSvg`, `flutter_svg`, Beranda kosong); OQ-P150 dicatat; menunggu uji. Next: P147 tanpa wakelock. |
