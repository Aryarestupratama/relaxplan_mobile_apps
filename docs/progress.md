# Relaxplan Mobile - Progress
Version: 5.81 | Status: Living document | Last updated: 2026-12-23
Owner: Founder (solo developer)

Dibaca pertama setiap sesi (RULE-P001); prosedur kerja ada di `docs/Workflow.md`. Dokumen ini sengaja ringkas (target <= 12 KB): satu baris per task, hanya Pertanyaan Terbuka yang belum selesai, dan 5 entri log terakhir. Riwayat lengkap ada di `docs/archive/` (lihat bagian 7); baca hanya bila perlu menelusuri keputusan lama.

---

## 1. Status Proyek

| Hal | Status terbaru |
|---|---|
| Tahap | Fase 1 s.d. 4 dibangun; pengingat acara dan pengulangan (P156 s.d. P162) selesai kecuali UI P163. Rilis satu kali setelah semua fitur (OQ-P28). |
| Redesign UI | TASK-P083: kelompok yang diserahkan sampai 2026-12-18 selaras dan lolos uji; dibuka lagi bila ada mockup baru. |
| Berikutnya | `Next`: **TASK-P163** (selaraskan UI acara dan pengulangan), butuh mockup; sisa fitur terakhir sebelum P082. Beranda (mockup 8, 9, 45) dan penghapusan catatan medis di Penyiapan (P083) menunggu uji founder. |
| Pemblokir | Tidak ada. |
| Keputusan terbaru | 2026-12-21: pengingat acara (notifikasi lokal, disinkron) dan pengulangan sebelum rilis (ADR-P19, P20). Lama: arsip. |
| Identitas | Paket Dart `relaxplan`; ID aplikasi `id.my.relaxboss.relaxplan`; Android dulu. |
| Versi dokumen | PRD 0.102, Architecture 1.43, Schema 0.32, Design 0.79, Rules 0.14, Workflow 1.1, progress 5.81, TODO-LATER 0.27. Web: Architecture 1.98, Schema 1.29, progress 2.12. |

> Task yang butuh uji manual founder tidak dianggap terverifikasi hanya karena catatannya sudah ditulis.

---

## 2. Roadmap

Tanggal belum ditetapkan. Rilis hanya sekali, setelah semua fitur selesai.

| Milestone | Isi | Task |
|---|---|---|
| P0 s.d. P1f | Fase 1: persiapan, backend, akun, tugas, pengingat, Bagi dengan AI, Pengaturan, audit | P001 s.d. P061, P063 (Done) |
| P2 | Fase 2: Jadwal, Pomodoro, tidur, Notifikasi, pencarian, selaras mockup | P070 s.d. P083, P125 |
| P3 | Fase 3: Catatan, tracker belajar (lampiran menyusul) | P090 s.d. P095 |
| Fase 4 | Eisenhower (penilaian Penting dan Mendesak, pindah kuadran) dan Kanban; dimajukan sebelum rilis (2026-12-19) | P105, P130 s.d. P135 |
| Uji akhir | Uji semua fase sekali, ke beberapa penguji (tidak ada uji per fase) | P082 |
| Rilis | Persiapan rilis (satu kali, semua fitur) | P062 |

---

## 3. Task Board

Status: `Next`, `Todo`, `Doing`, `Done`, `Blocked`. Satu task `Doing` pada satu waktu (RULE-P002). Task backend dikerjakan di repo web. Hanya task yang belum Done dan yang baru selesai; sisanya di `archive/progress-2026-12-23.md`.

| ID | Task | Status |
|---|---|---|
| TASK-P163a | Isian "Ulangi" di form acara dan tugas (FR-P056) | Done (2026-12-23) |
| TASK-P163b | Ubah atau hapus seri "ini dan seterusnya"; termasuk pindah tanggal tugas berulang (ADR-P20) | Done (2026-12-23) |
| TASK-P163 | Selaraskan UI acara dan pengulangan dengan mockup (form, daftar, pintu masuk) | Next (menunggu mockup) |
| TASK-P082 | Uji akhir semua fase, beberapa penguji: `flutter test` penuh, pengingat di perangkat nyata, `privacy_audit`, aksesibilitas | Todo (setelah P163) |
| TASK-P062 | Persiapan rilis: keystore di luar repo, keamanan data, distribusi APK lewat website (`docs/rilis-website.md`), ukuran unduhan, nomor bantuan ditelepon, `1.0.0`; tinjau OQ-P14 dan P21 | Todo (paling akhir; butuh P017 Done, isi `RELAXPLAN_MIN_APP_VERSION` di hosting lalu `config:cache`) |
| TASK-P153, P155 | Logo aplikasi; ilustrasi Onboarding | Done (2026-12-23) |
| TASK-P161b, P161c | Tugas berulang; mode pengulangan bawaan | Done (2026-12-23) |
| TASK-P164 | Rapikan `progress.md` di bawah 12 KB | Done (2026-12-23) |

Selisih mockup terbuka: `docs/selisih-mockup.md`.

---

## 4. Pertanyaan Terbuka

Ada di `docs/open-questions.md`. Cari (grep) hanya OQ yang disebut task.

---

## 5. Catatan Teknis (yang masih berlaku)

- Flavor dev: `flutter run --flavor dev -t lib/main_dev.dart --dart-define=API_BASE_URL=http://10.0.2.2:8000`. Format: `dart format --output=none --set-exit-if-changed lib test`.
- Sandbox asisten tanpa Flutter dan Laravel: `analyze`, `test`, `migrate`, dan uji perangkat hanya dijalankan founder.
- `reminder_scale_test` kadang melewati 5000 ms pada suite penuh; jalankan sendiri.
- Widget di luar layar uji: `ensureVisible`, `pumpAndSettle`, lalu `tap` (`_tapVisible`).
- Pengingat: 200 alarm, jendela 30 hari; pengingat tidur mengambil paling banyak 28 (Architecture 6.16, 6.29).
- APK universal 65,2 MB (NFR-P04 <= 40 MB); ukur AAB dan ganti kunci debug di P062.
- Prompt `todo-split` dan teks consent, Ketentuan, Privasi adalah draf asisten (OQ-P21).

---

## 6. Log Sesi

Simpan 5 entri terakhir, satu baris pendek tiap entri. Entri lama dipindah ke `archive/` (Workflow.md bagian 7).

| Tanggal | Ringkasan |
|---|---|
| 2027-01-01 | Animasi mikro (sebagian) dengan bawaan Flutter: tekan kartu, cincin dan angka progres, mint semua selesai, segmented, chip, shared axis (package animations), galat, keadaan kosong, batang grafik, hasil AI, napas istirahat; belum di-analyze/test. |
| 2026-12-25 | Home: perbaiki overflow baris "Tugas hari ini" pada teks 200% (Row → Wrap), menunggu uji. |
| 2026-12-25 | Tidur & istirahat dan varian kartu catat tidur sesuai mockup (UI; pemilih periode ikut Statistik); belum di-analyze/test. |
| 2026-12-25 | Permintaan founder: kontak bantuan, catatan gaya hidup, dan fitur "segera hadir" (ubah profil/kata sandi, umpan balik, email dukungan, beri nilai, dll.) dihapus; teks hukum ditulis ulang. Aturan dan docs lain belum diselaraskan. |
| 2026-12-25 | Redesign Ubah kata sandi, Bantuan, Kirim masukan, Tentang, Syarat, Privasi, dialog Keluar ikut mockup (UI saja); belum dijalankan, menunggu uji founder. |
| 2026-12-25 | Statistik Bulan ini dan Waktu fokus sesuai mockup (UI); sorotan bulanan dihapus; belum di-analyze/test. |
| 2026-12-25 | Rekap ringkasan dan Bagikan rekap sesuai mockup (UI, tanpa target fokus); belum di-analyze/test. |
| 2026-12-25 | Statistik Minggu ini sesuai mockup 43 (UI); belum di-analyze/test. |
| 2026-12-25 | Dialog Hapus akun sesuai mockup 42 (UI, kolom sandi tetap); belum di-analyze/test. |
| 2026-12-25 | Kategori saya dan sheet Kategori baru sesuai mockup 40-41 (UI); belum di-analyze/test. |
| 2026-12-25 | Layar Ubah profil sesuai mockup 39 (UI); belum di-analyze/test. |
| 2026-12-25 | Layar Tema dan Tidur & istirahat sesuai mockup 37-38 (UI); belum di-analyze/test. |
| 2026-12-25 | Layar Pengaturan sesuai mockup 36 (UI); belum di-analyze/test. |
| 2026-12-25 | Layar Pencarian Catatan sesuai mockup (UI); belum di-analyze/test. |
| 2026-12-25 | Tracker catatan sesuai mockup 35 (UI); belum di-analyze/test. |
| 2026-12-25 | Detail catatan sesuai mockup 34 (UI); belum di-analyze/test. |
| 2026-12-25 | Form Catatan baru sesuai mockup 33 (UI); belum di-analyze/test. |
| 2026-12-25 | Layar daftar Catatan sesuai mockup 32 (UI); belum di-analyze/test. |
| 2026-12-25 | Layar 46-47 sesuai mockup (UI), hapus unused import, onReorderItem; belum di-analyze/test. |
| 2026-12-25 | Kotak Notifikasi sesuai mockup 31 (UI); heads-up 30 tidak diubah; belum di-analyze/test. |
| 2026-12-25 | Sheet dan layar penuh Pengingat sesuai mockup 28-29 (UI); belum di-analyze/test. |
| 2026-12-25 | Fokus mockup 25-27: dialog keluar, sesi dihentikan, istirahat (UI); belum di-analyze/test. |
| 2026-12-25 | Redesign layar Fokus (mockup 22-24): tanpa pil istirahat, timer bersih; belum di-analyze/test. |
| 2026-12-25 | Dialog bentrok jam tidur dan layar Cara menilai prioritas sesuai mockup (UI); belum di-analyze/test. |
| 2026-12-25 | Sheet Pindahkan tugas dan toast selesai sesuai mockup (UI); belum di-analyze/test. |
| 2026-12-25 | Sheet Pilih tampilan dan Seberapa pentingnya sesuai mockup (UI); belum di-analyze/test. |
| 2026-12-25 | Layar Pencarian Tugas untuk tab Jadwal sesuai mockup (UI); belum di-analyze/test. |
| 2026-12-25 | Redesign layar Daftar dan filter status sesuai mockup (UI); belum di-analyze/test. |
| 2026-12-25 | Redesign layar Kanban sesuai mockup (UI); belum di-analyze/test. |
| 2026-12-25 | Kartu kuadran Eisenhower ikut mockup baru (UI); belum di-analyze/test. |
| 2026-12-25 | Redesign layar Eisenhower sesuai mockup (UI); belum di-analyze/test. |
| 2026-12-25 | Halaman "Acara saya" (ada dan kosong) sesuai mockup, geser untuk Hapus; belum di-analyze/test. |
| 2026-12-25 | Sheet "Ulangi" form acara sesuai mockup (UI); form tugas tetap; belum di-analyze/test. |
| 2026-12-25 | Form acara jadi layar penuh sesuai mockup "Acara baru" (UI); belum di-analyze/test; jam selesai belum (tidak ada di data acara). |
| 2026-12-25 | Tombol "+" di tab Jadwal membuka sheet "Tambah" (Tugas/Acara); belum di-analyze/test. |
| 2026-12-25 | Jadwal bulan diselaraskan mockup 19 (UI); belum di-analyze/test; penanda flag/bulan di kisi belum (tidak ada sumber data di layar). |
| 2026-12-25 | Jadwal minggu diselaraskan mockup 18 (UI) + pintasan Acara saya; belum di-analyze/test; baris Deadline dan lokasi belum (tidak ada sumber data di layar). |
| 2026-12-25 | Layar sukses dan gagal Bagi dengan AI diselaraskan dengan mockup 16 dan 17; belum dijalankan, menunggu uji founder. |
| 2026-12-25 | Pratinjau Bagi dengan AI: kartu ringkasan, pil Longgar/Padat/Mepet, Tambah waktu fokus ke Waktu per hari; belum dijalankan, menunggu uji founder. |
| 2026-12-25 | Animasi memuat Bagi dengan AI diselaraskan dengan mockup 14; belum dijalankan, menunggu uji founder. |
| 2026-12-25 | Redesign Penampil Dokumen (menu, memuat, gagal, tanpa pratinjau); belum dikompilasi/diuji. |
| 2026-12-25 | "Semua kemunculan" dan "ini dan seterusnya" disambung ke penyimpanan tugas berulang; belum dikompilasi/diuji. |
| 2026-12-25 | P083: dialog Hapus tugas ikut mockup; dialog Ubah tugas berulang UI saja (belum disambung); menunggu uji. |
| 2026-12-25 | P083: layar Edit tugas ikut mockup (UI; status lewat menu Detail; belum dikompilasi); menunggu uji. |
| 2026-12-25 | Redesign layar Detail tugas (mockup 12), belum diuji. |
| 2026-12-25 | Redesign sheet Prioritas dan Kategori (formulir tugas), belum diuji. |
| 2026-12-25 | Redesign sheet Pilih catatan (cari, filter kategori, kosong, Lepas), belum diuji. |
| 2026-12-25 | Redesign sheet Catatan tambah tugas (UI, lampiran memakai alur yang ada), belum diuji. |
| 2026-12-25 | P083: sheet Estimasi ikut mockup (baris sesi Pomodoro dipertahankan, FR-P023a); menunggu uji. |
| 2026-12-25 | P083: tautan (form, batas, dialog Buka) ikut mockup; menunggu uji. |
| 2026-12-25 | P083: sheet Lampiran (berkas) ikut mockup; bagian tautan menyusul; menunggu uji. |
| 2026-12-24 | P083: sheet Subtugas ikut mockup; menunggu uji. |
| 2026-12-24 | P083: sheet Tenggat dan pengingat ikut mockup 11 (Ulangi pindah ke sini); menunggu uji. |
| 2026-12-24 | P083: formulir Tambah tugas dua mode (ringkas dan penuh) ikut mockup 10; menunggu uji. |
| 2026-12-24 | P083: Pencarian dari Beranda ikut mockup (saringan selalu tampil, kartu hasil baru); menunggu uji. |
| 2026-12-24 | P083: Beranda ikut mockup 8, 9, 45; catatan medis dihapus dari Penyiapan (RULE-P046 diubah founder), menunggu uji. |
| 2026-12-25 | Redesign formulir Bagi dengan AI (Opsi lanjutan, baris Estimasi, usulan per 30 menit); belum dijalankan, menunggu uji founder. |
| 2026-12-23 | P083: Penyiapan pertama kali ikut mockup 7; alarm tepat dan panduan baterai hanya dari Pengaturan (OQ-P46), menunggu uji. |
| 2026-12-23 | P163b dikonfirmasi Done; P083 Daftar: "Saya", persetujuan jadi satu paragraf (tautan di dalam teks, pengecualian 48dp RULE-P055 atas permintaan founder), menunggu uji. |
| 2026-12-23 | P163a dikonfirmasi Done; P163b ditulis, menunggu uji founder. Next: P163 (menunggu mockup). |

---

## 7. Arsip

Semua di `docs/archive/`: `progress-2026-12-23.md` (salinan lengkap sebelum dirapikan, termasuk daftar arsip lama), `log-sesi-*`, `oq-*`, `selisih-mockup-*`, `task-board-*`.
