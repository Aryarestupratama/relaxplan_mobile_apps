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
| TASK-P062 | Persiapan rilis: keystore di luar repo, keamanan data, kebijakan toko, ukuran unduhan, nomor bantuan ditelepon, `1.0.0`; tinjau OQ-P14 dan P21 | Todo (paling akhir; butuh P017 Done, isi `RELAXPLAN_MIN_APP_VERSION` di hosting lalu `config:cache`) |
| TASK-P153, P155 | Logo aplikasi; ilustrasi Onboarding | Done (2026-12-23) |
| TASK-P161b, P161c | Tugas berulang; mode pengulangan bawaan | Done (2026-12-23) |
| TASK-P164 | Rapikan `progress.md` di bawah 12 KB | Done (2026-12-23) |

### Daftar Selisih Mockup (RULE-P056)

Hanya indeks layar yang masih punya selisih terbuka; uraian lengkapnya ada di `archive/selisih-mockup-2026-12-19.md` (riwayat lebih lama: `archive/selisih-mockup-2026-12-15.md`). Selisih baru: satu sampai dua kalimat per layar, tambahkan baris di sini.

| Layar | Mockup | Status |
|---|---|---|
| Pengaturan, sheet Tampilan Jadwal | 2026-12-19 | Open: OQ-P135a |
| Catatan, daftar | 21 | Perlu dicek founder |
| SCR-P11 Detail tugas (ulang) | 12 (2026-12-16) | Open: OQ-P79 |
| SCR-P10 Tambah tugas, sub-sheet (P101) | 10 (2026-12-17) | Open: OQ-P85 |
| SCR Penampil Dokumen (P101b) | 2026-12-17 | Open: OQ-P86 |
| SCR Lampiran, tautan (P101d) | Mockup tautan (2026-12-17) | Open: OQ-P88 |
| SCR-P10 sub-sheet (P103) | 10 (2026-12-17) | Open: OQ-P89 |
| SCR-P24 Jadwal harian | 18 (2026-12-17) | Open: OQ-P90 |
| SCR-P25 Jadwal bulan (daftar hari) | 19 (2026-12-17) | Open: OQ-P59c |
| SCR-P26 Pilih tampilan; SCR-P32 Dialog bentrok jam tidur | 20 dan 21 (2026-12-17) | Open: OQ-P44 |
| SCR-P27, P28 Fokus; dialog keluar | 22 sampai 25 (2026-12-17) | Open: OQ-P91 |
| SCR-P29, P30 Fokus; sesi dihentikan, istirahat | 26, 27 (2026-12-17) | Open: OQ-P91 |
| SCR-P18 Ubah profil | 39 (2026-12-17) | Open: OQ-P25, OQ-P97 |
| SCR-P42 Rekap minggu | 44 (2026-12-17) | Open: OQ-P100 |
| Bagikan rekap | Tanpa nomor (2026-12-17) | Open: OQ-P100 |
| Sheet Bagikan ke | Tanpa nomor (2026-12-17) | Diputuskan founder: tidak dibangun; satu tombol Bagikan (OQ-P152a) |
| SCR-P09 Beranda offline | 45 (2026-12-17) | Menunggu uji |
| SCR-P33 Notifikasi belum aktif | 46 (2026-12-18) | Open: OQ-P101 |
| Galat umum | 47 (2026-12-18) | Open: OQ-P102 |
| Layar lain | Belum diserahkan | Menunggu |

---

Catatan: OQ-P79, OQ-P88, dan OQ-P89 disebut di selisih ini tetapi tidak punya baris di bagian 4 (sudah begitu sebelum perapian). Perlu dipastikan founder apakah sudah diputuskan; sampai itu, jangan diasumsikan.

## 4. Pertanyaan Terbuka

Hanya yang masih butuh keputusan. Baris panjang dipersingkat menjadi pokoknya; teks lengkap ada di `archive/oq-terbuka-2026-12-19.md` (OQ lama: `archive/oq-2026-12-15.md`).

| ID | Pokok | Memblokir | Status |
|---|---|---|---|
| OQ-P99 | Statistik (mockup 43) (rinci di arsip) | P111 | Open |
| OQ-P153 | Kartu berbagi: nama kategori di legenda tanpa sakelar; cincin Fokus penuh atau kosong (belum ada target) | P152 | Open |
| OQ-P154 | Logo di Onboarding, Masuk, Daftar ditambahkan atau tidak (mockup: teks saja) | - | Open |
| OQ-P161 | Tugas berulang (asumsi asisten, mohon koreksi): kemunculan terlewat dilompati ke hari ini atau sesudahnya; subtugas dan lampiran tidak disalin | Tidak memblokir | Open |
| OQ-P163 | Founder 2026-12-23: bangun fungsinya dulu (acara dan tugas), desain ikut redesign. Asumsi: jumlah kali 2 s.d. 99; memindah tanggal tugas berulang hanya menggeser kemunculan itu (dibahas di P163b). Asumsi P163b: "ini" = kemunculan yang tampil di daftar acara; tanggal dipindah di tengah seri hanya menawarkan "ini dan seterusnya"; tugas tidak punya "semua" (riwayat selesai tidak diubah) | P163b | Diputuskan |
| OQ-P100 | Rekap (mockup 44) (rinci di arsip) | P112 | Open |
| OQ-P101 | Notifikasi belum aktif (mockup 46) (rinci di arsip) | P116 | Open |
| OQ-P102 | Galat umum (mockup 47): kapan layar penuh dipakai (mis. 5xx dari server) dibanding ErrorAlert di tempat, dan peta kode ERR-xxx; kini hanya halaman `/server-error?code=` | P116 | Open |
| OQ-P104 | Eisenhower (mockup 29), dibangun hanya tampilan (rinci di arsip) | P131 s.d. P133 | Open |
| OQ-P105 | Sheet Penilaian Penting & Mendesak (mockup) (rinci di arsip) | P105, P131 | Open |
| OQ-P106 | Kanban (mockup), memakai status tugas yang ada (belum, dikerjakan, selesai) (rinci di arsip) | P134 | Open |
| OQ-P107 | Ubah kata sandi (mockup), hanya tampilan (rinci di arsip) | P083 | Open |
| OQ-P108 | Bantuan & umpan balik (mockup) (rinci di arsip) | P083 | Open |
| OQ-P109 | Tentang Relaxplan (mockup) (rinci di arsip) | P083 | Open |
| OQ-P115 | Tidur & istirahat (mockup) (rinci di arsip) | P118 | Open |
| OQ-P118 | Kartu catat tidur (rinci di arsip) | - | Open |
| OQ-P119 | Mockup Statistik tidur yang baru berbeda dari layar yang dibangun (rinci di arsip) | - | Open |
| OQ-P120 | Baris "Bentrok jam tidur" (P125) (rinci di arsip) | P125 | Open |
| OQ-P121 | Estimasi sebagai masukan Bagi dengan AI (FR-P012a) (rinci di arsip) | P126 s.d. P129 | Sebagian diputuskan |
| OQ-P78 | Alarm layar penuh butuh izin di luar RULE-P041; tidak dibangun | Sheet | Open |
| OQ-P80 | Bagi dengan AI berjam (mockup 13 dan 15) (rinci di arsip) | P096 s.d. P098 | Sebagian diputuskan |
| OQ-P81 | Lampiran (rinci di arsip) | P099 s.d. P101 | Sebagian diputuskan |
| OQ-P85 | \"Ambil foto\" butuh kamera (dilarang RULE-P041); batas 10 MB vs 5 MB (kini 5 MB) | P101 | Open |
| OQ-P90 | Mockup 18: bendera, bulan, sumber deadline, lokasi, ikon kartu | Fase 2 | Open |
| OQ-P91 | Mockup 22 sampai 25 (rinci di arsip) | Fase 2 | Open |
| OQ-P97 | Ubah profil (mockup 39), fitur yang diinginkan founder tetapi belum ada di PRD (rinci di arsip) | P108 | Open |
| OQ-P96 | Tidur & istirahat (mockup 38), fitur yang diinginkan founder tetapi belum ada di PRD (rinci di arsip) | P083 | Open |
| OQ-P94 | Pengaturan (mockup 36), fitur yang diinginkan founder tetapi belum ada di PRD (rinci di arsip) | P083 | Open |
| OQ-P86 | Penampil Dokumen (rinci di arsip) | P102 | Open |
| OQ-P44 | Dialog tidur: "geser ke besok pagi" (tanggal berikutnya) dan pencarian slot kosong otomatis belum dibangun | Perilaku SCR-P32 | Open |
| OQ-P42e, OQ-P55c | Arti bentrok di pratinjau AI (rencana AI tanpa jam) | TASK-P074b | Open |
| OQ-P135a | `[Assumption]` Tampilan Jadwal tanpa Daftar sebagai tampilan awal | P135 | Open |
| OQ-P135b | `[Assumption]` `default_view` dipakai saat tab Jadwal dibuka | P135 | Open |
| OQ-P59c | Arti ikon bulan sabit dan bendera di kisi Jadwal bulan | Tidak memblokir | Open |
| OQ-P14 | Enkripsi disk atau cadangan hosting | TASK-P062 | Ditunda |
| OQ-P21 | Teks Ketentuan dan Privasi adalah draf asisten; ditinjau di P062 | TASK-P062 | Diputuskan sementara |
| OQ-P16 | 401 menghapus data lokal; antrean belum terkirim hilang | Tidak memblokir | Open |
| OQ-P18 | Server tidak membatasi jumlah baris Relaxplan per pengguna | P062 | Open |
| OQ-P19 | Kursor tidak berlaku (410, 422): baris lokal tidak dihapus | Tidak memblokir | Open |
| OQ-P20 | Data pull tanpa `created_at` | Tidak memblokir | Open |
| OQ-P25 | Tidak ada `PATCH /me`; profil hanya baca | Tidak memblokir | Open |
| OQ-P26 | "Bantuan dan umpan balik" belum punya tujuan | Tidak memblokir | Open |

OQ yang sudah diputuskan atau ditutup ada di berkas `archive/oq-*.md` dan `archive/progress-2026-12-23.md`.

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
| 2026-12-24 | P083: Pencarian dari Beranda ikut mockup (saringan selalu tampil, kartu hasil baru); menunggu uji. |
| 2026-12-24 | P083: Beranda ikut mockup 8, 9, 45; catatan medis dihapus dari Penyiapan (RULE-P046 diubah founder), menunggu uji. |
| 2026-12-23 | P083: Penyiapan pertama kali ikut mockup 7; alarm tepat dan panduan baterai hanya dari Pengaturan (OQ-P46), menunggu uji. |
| 2026-12-23 | P163b dikonfirmasi Done; P083 Daftar: "Saya", persetujuan jadi satu paragraf (tautan di dalam teks, pengecualian 48dp RULE-P055 atas permintaan founder), menunggu uji. |
| 2026-12-23 | P163a dikonfirmasi Done; P163b ditulis, menunggu uji founder. Next: P163 (menunggu mockup). |

---

## 7. Arsip

Semua di `docs/archive/`: `progress-2026-12-23.md` (salinan lengkap sebelum dirapikan, termasuk daftar arsip lama), `log-sesi-*`, `oq-*`, `selisih-mockup-*`, `task-board-*`.
