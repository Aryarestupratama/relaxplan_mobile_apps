# Relaxplan Mobile - Progress
Version: 5.17 | Status: Living document | Last updated: 2026-12-17
Owner: Founder (solo developer)

Dibaca pertama setiap sesi (RULE-P001); prosedur kerja ada di `docs/Workflow.md`. Dokumen ini sengaja ringkas (target <= 12 KB): satu baris per task, hanya Pertanyaan Terbuka yang belum selesai, dan 5 entri log terakhir. Riwayat lengkap ada di `docs/archive/` (lihat bagian 7); baca hanya bila perlu menelusuri keputusan lama.

---

## 1. Status Proyek

| Hal | Status terbaru |
|---|---|
| Tahap | Fase 1 dibangun (TASK-P062 persiapan rilis tersisa, paling akhir). Fase 2 dibangun. Fase 3 (Catatan) dibangun kecuali lampiran (P094 Blocked). **Rilis satu kali setelah semua fitur** (OQ-P28). |
| Redesign UI | TASK-P083 (selaras mockup) dikerjakan per kelompok. Semua kelompok yang diserahkan sampai 2026-12-15 sudah selaras dan dikonfirmasi founder: Onboarding (diulang 2x), Penyiapan, Masuk, Daftar, Beranda (isi dan kosong), Tambah tugas, Bagi dengan AI (input, memuat, pratinjau, sukses), Jadwal (minggu, bulan), Detail tugas, Pilih tampilan, Fokus (siap mulai, berjalan, istirahat, ringkasan), Pengaturan, Tidur dan istirahat, Notifikasi, Dialog bentrok jam tidur, Catatan (baru dan ubah, Tracker). Beranda (mockup 8, 8b, 9) dan Tambah tugas serta Tenggat dan pengingat (mockup 10 dan 11, termasuk pengingat per tugas: kolom `reminder_offsets`, Drift skema 7, migration web `000031`) dikonfirmasi lolos uji oleh founder 2026-12-16. Detail tugas (ulang, mockup 12) dikonfirmasi lolos uji founder 2026-12-16. Bagi dengan AI, input (ulang, mockup 13; sisi tampilan) dikonfirmasi lolos uji founder 2026-12-16. Tidak ada kelompok Doing. Bagi dengan AI penuh (mockup 13 s.d. 17; TASK-P096 s.d. P098) lolos uji founder 2026-12-16; **hold TASK-P083 dicabut**, dilanjutkan saat mockup berikutnya diserahkan. Rincian per layar di `archive/selisih-mockup-2026-12-15.md`. |
| Berikutnya | **TASK-P082** (uji Fase 2 di perangkat nyata); Semua kelompok P083 yang diserahkan sudah lolos uji (2026-12-18). P104 menunggu OQ-P87; P105 menunggu OQ-P104 dan OQ-P105. |
| Pemblokir | Tidak ada yang menahan P082. Keputusan founder yang masih menunggu: lihat bagian 4. |
| Keputusan terbaru | 2026-12-13: navigasi bawah mengikuti desain Stitch (Beranda, Jadwal, "+", Fokus, Catatan; OQ-DP2). 2026-12-12: rilis menunggu semua fitur, tanpa rilis bertahap (OQ-P28; Fase 3 dan 4 dikerjakan sebelum rilis); teks tugas tidak melewati `CrisisDetector` (OQ-P5; RULE-P047 tidak berlaku); kontak asli Healing119.id dipakai (OQ-P27; nomor dicoba ditelepon sebelum rilis); halaman web `/privasi` dan `/ketentuan` tidak diubah (OQ-P21); teks Privasi dan toko tidak boleh mengklaim enkripsi data tugas (OQ-P14 ditunda). |
| Identitas | Paket Dart `relaxplan`; ID aplikasi `id.my.relaxboss.relaxplan`; nama "Relaxplan" dipakai (OQ-P9); Android dulu. |
| Versi dokumen | PRD 0.94, Architecture 1.22, Schema 0.22, Design 0.69, Rules 0.6, Workflow 1.0, progress 5.13, TODO-LATER 0.25. Web: Architecture 1.95, Schema 1.27, progress 2.09. |

> Task yang butuh uji manual atau konfirmasi founder tidak dianggap terverifikasi hanya karena catatannya sudah ditulis.

---

## 2. Roadmap

Tanggal belum ditetapkan. Rilis hanya sekali, setelah semua fitur selesai.

| Milestone | Isi | Task |
|---|---|---|
| P0 s.d. P1f | Fase 1: persiapan, backend, akun, tugas, pengingat, Bagi dengan AI, Pengaturan, audit | P001 s.d. P061, P063 (Done) |
| P2 | Fase 2: Jadwal, Pomodoro, tidur, Notifikasi, pencarian, selaras mockup, uji | P070 s.d. P083 |
| P3 | Fase 3: Catatan, tracker belajar (lampiran menyusul) | P090 s.d. P095 |
| Fase 4 | Eisenhower, Kanban | Disusun saat Fase 2 dan 3 mendekati selesai |
| Rilis | Persiapan rilis (satu kali, semua fitur) | P062 |

---

## 3. Task Board

Status: `Next`, `Todo`, `Doing`, `Done`, `Blocked`. Satu task `Doing` pada satu waktu (RULE-P002). Task backend (`TASK-P01x`, `TASK-P07x`, `TASK-P090`) dikerjakan di repo web dan mengikuti Rules web. Rincian hasil tiap task Done ada di `archive/task-board-2026-12-15.md`.

Fase 1: TASK-P001 s.d. P061 dan P063 **Done** (kecuali P062 di bawah).

| ID | Task | Status |
|---|---|---|
| TASK-P062 | Persiapan rilis: keystore di luar repo, formulir keamanan data, kebijakan toko, ukuran unduhan nyata, nama di Play Console, nomor kontak bantuan ditelepon, naik ke `1.0.0`; OQ-P14 dan OQ-P21c ditinjau di sini | Todo (paling akhir) |
| TASK-P070 | Backend Fase 2 (jam tugas, `focus_sessions`, kolom Pomodoro) | Done |
| TASK-P071 | Drift skema 4 dan `SyncEngine` Fase 2 | Done |
| TASK-P072 | Navigasi bawah dan jam mulai atau selesai di formulir tugas | Done |
| TASK-P073 | Jadwal minggu (SCR-P24) dan pilih tampilan (SCR-P26) | Done |
| TASK-P074 | Jadwal bulan (SCR-P25) dan deteksi bentrok blok | Done |
| TASK-P074b | Bentrok di pratinjau AI (SCR-P15) | Data dibuka di P097 (`SplitConflicts`); tampilan di P098 (OQ-P42e, OQ-P55c) |
| TASK-P075 | Pomodoro: siap mulai, berjalan, ringkasan | Done |
| TASK-P076 | Jeda dan pengingat istirahat | Done |
| TASK-P077 | Pengaturan tidur, pengingat tidur, afirmasi | Done |
| TASK-P078 | Dialog bentrok jam tidur (SCR-P32) | Done |
| TASK-P079 | Kotak Notifikasi lokal (SCR-P33) | Done |
| TASK-P080 | Pencarian tugas (SCR-P34) | Done |
| TASK-P083 | Selaraskan semua UI dengan mockup (RULE-P056), per kelompok saat mockup diserahkan; Done bila semua kelompok yang diserahkan selaras dan diuji | **Done** untuk semua kelompok yang diserahkan; terakhir kotak anotasi dihapus, Kebijakan privasi, dialog Keluar, dan Statistik Bulan ini lolos uji founder 2026-12-18. Dibuka lagi bila mockup baru diserahkan |
| TASK-P090 | Backend: `relaxplan_notes` dan sinkron `note` | Done |
| TASK-P091 | Drift dan `SyncEngine` untuk catatan | Done |
| TASK-P092 | Daftar Catatan | Done |
| TASK-P093 | Tambah, ubah, hapus catatan | Done |
| TASK-P094 | Lampiran (FR-P032): dipecah menjadi P099 s.d. P101 | Dipecah (OQ-P8 dijawab sebagian; sisanya OQ-P81) |
| TASK-P096 | Backend (repo web): Bagi dengan AI menyusun jam per bagian (masukan periode belajar favorit; hasil `start_time` dan `end_time` per hari, deterministik; AI tetap hanya judul dan deskripsi); ubah FR-P012 dan FR-P013, docs web, Postman | **Done** (Postman lolos, founder 2026-12-16) |
| TASK-P097 | Mobile data: `SplitRequest` dan `SplitResult` dengan jam, tugas hasil memakai jam dan `reminder_offsets`, bentrok di pratinjau (membuka P074b) | **Done** (`analyze`, `test` lolos; founder 2026-12-16) |
| TASK-P098 | Mobile UI: SCR-P13 (mockup 13), SCR-P14 (mockup 14), SCR-P15 (mockup 15), SCR-P16 (mockup 16), SCR-P17 (mockup 17); lanjutan P083 | **Done** (`analyze`, `test`, uji manual lolos; founder 2026-12-16) |
| TASK-P099 | Backend (repo web): lampiran berkas dan tautan (tabel baru untuk tautan), kuota total 50 MB per pengguna, API unggah, unduh, hapus, tautan, sisa kuota; Schema, Architecture, Postman | **Done** (migration, Postman, `p099-check.php` lolos; founder 2026-12-17) |
| TASK-P100 | Mobile data: tabel Drift lampiran dan tautan, `SyncEngine`, antrean unggah saat offline, cache berkas | **Done** (`build_runner`, `analyze`, `test` lolos; founder 2026-12-17) |
| TASK-P101 | Mobile UI: sheet Lampiran di formulir tugas (mockup P101; `file_picker`, berkas ditampung lalu diantre saat simpan) | **Done** (`analyze`, `test`, uji manual lolos; founder 2026-12-17) |
| TASK-P101b | Penampil Dokumen (mockup 2026-12-17) dan bagian Lampiran di Detail tugas: gambar dalam aplikasi, berkas lain dibuka dengan aplikasi lain (`open_filex`), Lepas dari tugas | **Done** (lolos uji; founder 2026-12-17) |
| TASK-P101c | Lampiran berkas di formulir Catatan dan Detail catatan (FR-P030): sheet Lampiran dipakai ulang, daftar ke Penampil Dokumen | **Done** (lolos uji; founder 2026-12-17) |
| TASK-P101d | Tautan saat kuota penuh (mockup tautan 2026-12-17): kartu Penyimpanan, Simpan tautan, daftar dan batas 10 tautan, dialog Buka tautan (`url_launcher`), tautan di Detail tugas; `LinkRepository` sudah ada (P100) | **Done** (`analyze`, `test`, uji manual lolos; founder 2026-12-17) |
| TASK-P102 | Penampil Dokumen: **Unduh** (simpan satu berkas lewat dialog simpan sistem, tanpa izin penyimpanan) dan bar bawah dengan **Mulai fokus** (membuka Fokus untuk tugas pemilik lampiran; untuk lampiran catatan, tugas yang terhubung; disembunyikan bila tidak ada tugas). Ikon cari dan bagikan di bar bawah tidak dibangun (OQ-P86) | **Done** (lolos uji; founder 2026-12-17) |
| TASK-P103 | Mobile UI: sub-sheet Subtugas (daftar, seret urut, tambah), Estimasi (stepper, pilihan cepat) dan Catatan (isian catatan tugas) pada formulir tugas, mengikuti mockup 10 (2026-12-17); bagian yang belum ada di PRD ada di P104 | **Done** (lolos uji; founder 2026-12-17) |
| TASK-P101e | Sheet Lampiran selaras mockup 2026-12-17: kartu Penyimpanan selalu tampil (bukan hanya saat penuh); "Ambil foto" tetap tidak dibangun (OQ-P85) | **Done** (lolos uji; founder 2026-12-17) |
| TASK-P104a | Perkiraan "sekitar N sesi Pomodoro" di sheet Estimasi (FR-P023a) | **Done** (lolos uji; founder 2026-12-17) |
| TASK-P104b | Hitungan karakter dan pemilih catatan belajar di sheet Catatan tugas (FR-P004a) | **Done** (lolos uji; founder 2026-12-17) |
| TASK-P104 | Sisa mockup 10 di luar PRD: kartu \"Estimasi membantu Bagi dengan AI\" | **Blocked** (butuh FR di PRD; OQ-P87) |
| TASK-P106 | Mobile UI: halaman Tema (SCR-P38, mockup 37): pratinjau dan enam pilihan warna; lanjutan P083. Hanya halaman: pilihan mengubah pratinjau, "Terapkan tema" belum menyimpan | **Done** (`analyze`, `test`, uji manual lolos; founder 2026-12-17) |
| TASK-P107 | Fitur Tema: simpan pilihan (settings), terapkan palet ke `RbColors`/tema seluruh aplikasi, sinkron bila perlu | **Blocked** (butuh FR di PRD dan palet resmi; OQ-P95) |
| TASK-P108 | Mobile UI: halaman Ubah profil (sub-layar SCR-P18, mockup 39): avatar, nama panggilan, nama lengkap, email hanya baca, kampus, jurusan, Ubah kata sandi; lanjutan P083. Hanya halaman: Simpan, Ganti foto, dan Ubah kata sandi memberi "Fitur ini segera hadir, ya." (OQ-P25, OQ-P97) | **Done** (`analyze`, `test`, uji manual lolos; founder 2026-12-17) |
| TASK-P109 | Mobile UI: Kategori saya (mockup 40, 41; FR-P034) di `/settings/categories`: daftar, urut seret, tambah, ubah, hapus, tersambung ke data lokal dan sinkron; lanjutan P083. Selisih: jumlah hanya tugas belum selesai; ikon bawaan tetap dari data (bukan buku/cangkir) | Done (lolos uji tes dan manual; founder 2026-12-17) |
| TASK-P110 | Mobile UI: dialog Hapus akun (SCR-P20, mockup 42); lanjutan P083. Kolom kata sandi dipertahankan (API-M017, RULE-P023) | **Done** (lolos uji; founder 2026-12-17) |
| TASK-P111 | Mobile UI: Statistik ringkasan (SCR-P39, mockup 43, FR-P033) di `/statistics`, data lokal; rata-rata tidur, Bulan ini, rincian, dan rekap belum berfungsi (OQ-P99) | **Done** (lolos uji; founder 2026-12-17) |
| TASK-P112 | Mobile UI: Rekap minggu (SCR-P42, mockup 44, FR-P033) di `/statistics/recap`, data lokal; lanjutan P083. Perasaan, Bagikan rekap, dan target fokus belum berfungsi (OQ-P100); selaras ulang 2026-12-17 (ikon bintang, animasi donat) | **Done** (`analyze`, `test`, uji manual lolos; founder 2026-12-17) |
| TASK-P113 | Mobile UI: Bagikan rekap (lanjutan SCR-P42) di `/statistics/recap/share`; hanya tampilan, lanjutan P083 | **Done** (lolos uji; founder 2026-12-17) |
| TASK-P114 | Mobile UI: sheet "Bagikan ke" pada Bagikan rekap; hanya tampilan | **Done** (lolos uji; founder 2026-12-17) |
| TASK-P115 | Mobile UI: Beranda offline (mockup 45); kartu "Bagi dengan AI" nonaktif saat offline; lanjutan P083 | Done (lolos uji tes dan manual; founder 2026-12-18) |
| TASK-P116 | Mobile UI: Notifikasi belum aktif (mockup 46, di layar Notifikasi saat izin mati) dan galat umum "Ada yang belum berjalan" (mockup 47, `/server-error`); lanjutan P083. Hanya tampilan: saklar nonaktif, galat belum dipicu alur apa pun | Done |
| TASK-P105 | Prioritas "Pakai penilaian penting & mendesak" di sheet Prioritas (Eisenhower, mockup 10 dan 29) | **Blocked** (Fase 4, OQ-P74) |
| TASK-P095 | Tracker belajar | Done |
| TASK-P082 | Uji Fase 2: pengingat tidur dan Pomodoro di perangkat nyata, `privacy_audit`, aksesibilitas layar baru | Next |

Urutan: P096 sampai P098 (jam AI) dan P099 sampai P101 (lampiran) berurutan di dalam kelompoknya; kelompok mana yang lebih dulu mengikuti prioritas founder. P082 paling akhir di Fase 2 dan butuh P083. P062 butuh P017 (Done); di hosting isi `RELAXPLAN_MIN_APP_VERSION` dan jalankan `config:cache` ulang setelah deploy.

### Daftar Selisih Mockup (RULE-P056)

Hanya selisih yang masih butuh keputusan. Tampilan yang selaras tidak dirinci di sini (riwayat: `archive/selisih-mockup-2026-12-15.md`). Format: satu sampai dua kalimat per layar.

| Layar | Mockup | Selisih | Status |
|---|---|---|---|
| SCR-P35 Tugas, Eisenhower | 29 (2026-12-15) | Fitur Fase 4 belum dibangun dan belum punya task (kuadran, penilaian Penting dan Mendesak, "Hari berat?", kontrol empat tab yang bertentangan dengan navigasi sekarang). Tidak dikerjakan (RULE-P056) | Open: OQ-P74 |
| SCR-P09 Beranda (ulang) | 8, 8b (2026-12-15) | Mockup tidak memuat tab status, \"Sedang dikerjakan\", kartu ajakan AI, ubin kategori, ikon AI di bar atas, judul \"Tugas hari ini\", dan chip \"Tersimpan\"; semuanya dilepas dari Beranda (pintu AI tetap lewat \"+\"). Chip kategori memfilter di tempat (baru). Strip prioritas hanya warna (RULE-P052: ada label pembaca layar, belum ada teks kasatmata). Angka contoh mockup tidak konsisten (3/2/2 vs \"2 dari 5\") | Open: OQ-P75 |
| Catatan, daftar | 21 | Baris lama di arsip masih bertuliskan "belum dibangun" padahal P092 Done; status selaras belum tercatat | Perlu dicek founder |
| SCR-P11 Detail tugas (ulang) | 12 (2026-12-16) | Bagian "Lampiran" (data_praktikum.xlsx, "Buka") tidak dibangun (P094 Blocked, OQ-P8). Baru dibangun: "Catatan belajar" (catatan bertaut `task_id`) dan "+ Tambah catatan" (catatan baru dengan tugas terpilih). Baris Ingatkan hanya bila tugas punya pengingat sendiri; "Dari AI" di baris itu (tanpa baris itu, chip berdiri sendiri). Cincin progres dan panel pastel dilepas | Open: OQ-P79 |
| SCR-P13 Bagi dengan AI, input (ulang) | 13 (2026-12-16) | "Jam belajar favorit" (Pagi, Siang, Sore, Malam) dan "Ingatkan saya" (30 menit, 1 jam, 1 hari sebelum) tidak dibangun: butuh server menyusun jam per bagian (mockup 15 memuat jam; rencana AI sekarang tanpa jam, FR-P013) dan arti pengingat untuk tugas tanpa jam belum jelas. Dibangun: judul di bawah bar langkah (semua keadaan layar), keterangan di bawah judul, kolom tanggal berikon di kanan, catatan "Misal: fokus ke analisis grafik dulu". Keterangan di bawah stepper dan hari yang dilewati dilepas (tidak ada di mockup) | Tampilan **Selaras** (dikonfirmasi founder 2026-12-16); jam dan pengingat dibangun di P098 (OQ-P80; belum diuji) |
| SCR-P10 Tambah tugas, sub-sheet (P101) | 10 (2026-12-17) | Dibangun: chip dan sheet Lampiran. Tidak dibangun: "Ambil foto" (kamera dilarang RULE-P041; OQ-P85); teks "maks 10 MB" memakai batas 5 MB (FR-P032); sub-sheet Subtugas, Estimasi, Catatan (masih isian di dalam formulir); Estimasi "sekitar 4 sesi Pomodoro"; Catatan: toolbar B/daftar/centang/tautan, hitung 0/500, "Hubungkan ke catatan belajar"; Prioritas "Pakai penilaian penting & mendesak" (Fase 4, OQ-P74) | Open: OQ-P85. Ditugaskan: sub-sheet P103; Pomodoro, toolbar Catatan, 0/500, tautan catatan belajar P104 (OQ-P87); penilaian penting dan mendesak P105 |
| SCR Penampil Dokumen (P101b) | 2026-12-17 | Dibangun: bar (kembali, nama, "Lampiran · tugas"), menu "Buka dengan aplikasi lain" dan "Lepas dari tugas", varian tidak dapat dipratinjau, memuat dan gagal, gambar dengan zoom cubit. Tidak dibangun: Unduh dan "Mulai fokus" di bar bawah (diputuskan founder, P102); Bagikan dan Salin tautan (RULE-P031, `share_plus` dilarang); pratinjau PDF (gulir, "3 dari 12", pencarian) butuh paket baru. PDF dan docx memakai varian tidak dapat dipratinjau | Open: OQ-P86 (sisa). Unduh dan "Mulai fokus" dibangun di P102 (bar bawah hanya tombol Mulai fokus; ikon cari dan bagikan tidak) |
| SCR Lampiran, tautan (P101d) | Mockup tautan (2026-12-17) | Dibangun: kartu Penyimpanan (hanya saat kuota penuh), baris Simpan tautan, daftar Tautan (n dari 10) dengan menu Hapus, spanduk batas, sheet Simpan tautan (Tempel, 0/80, validasi tanpa merah), dialog Buka tautan, tautan di daftar Lampiran Detail tugas dan catatan. Tidak dibangun: "Ambil foto" (OQ-P85). Deskripsi 80 (mockup) vs 200 (data); kartu Penyimpanan di keadaan belum penuh tidak ada di mockup; isi menu titik tiga tidak digambar (dibangun: Hapus tautan) | Open: OQ-P88 |
| SCR-P10 sub-sheet (P103) | 10 (2026-12-17) | Dibangun: sub-sheet Subtugas (seret urut, hapus, tambah, hitung), Estimasi (stepper, pilihan cepat), Catatan (isian). Isian lama di formulir dilepas. Tidak dibangun: "sekitar N sesi Pomodoro", kartu "Estimasi membantu Bagi dengan AI", toolbar format, 0/500, "Hubungkan ke catatan belajar" (P104, OQ-P87); "Pakai penilaian penting & mendesak" di Prioritas (P105). Sheet Lampiran di mockup ini selalu memuat kartu Penyimpanan (1,4 MB dari 50 MB), tombol "Ambil foto" (OQ-P85) dan "maks 10 MB"; kode hanya menampilkan kartu saat penuh | Open: OQ-P89; kartu Penyimpanan selalu: P101e |
| SCR-P24 Jadwal harian | 18 (2026-12-17) | Dibangun: ringkasan bentrok bertepi warning, kelompok bentrok ditumpuk di satu baris jam (menggantikan berdampingan), bendera prioritas di kartu bentrok, jam berikon "08.00 - 10.00". Tidak dibangun: baris lokasi ("Gedung B, R.204"; tidak ada di Schema), chip "Deadline · Sab 19 Des", ikon bendera dan bulan di strip tanggal (arti belum jelas; OQ-P59 untuk bulan), chip prioritas "Sedang" di kartu biasa, ikon tetes air di kartu istirahat, kotak centang yang hilang di kartu Kuliah (aturan slot kanan tidak konsisten). Kartu bentrok tetap memuat chip kategori (RULE-P052) | Open: OQ-P90 |
| SCR-P25 Jadwal bulan (daftar hari) | 19 (2026-12-17) | Dibangun: kartu tugas dengan rentang jam di atas judul, kategori (titik warna), "Dari AI" dan prioritas (bendera) sebagai teks polos. Tidak dibangun: ikon bendera dan bulan di sel kisi (OQ-P59c). Mockup menulis "4 tugas" tetapi memuat 3 kartu; prioritas tampil di semua kartu (mockup tidak memuatnya di kartu pertama). Bentrok dan "Lewat jam tidur" tetap berupa chip | Open: OQ-P59c |
| SCR-P26 Pilih tampilan; SCR-P32 Dialog bentrok jam tidur | 20 dan 21 (2026-12-17) | Pilih tampilan: dibangun kotak ikon lavender seragam (putih pada kartu terpilih) dan keterangan sesuai mockup. Eisenhower dan Kanban tetap berlabel "Segera hadir" (mockup menggambar lingkaran pilihan; keputusan founder: label dulu). Dialog: sudah selaras. Tidak dibangun: "Geser ke besok, 07.00" (kode: "Geser ke pagi", tanggal sama) dan "Pindah ke sore ini, 18.30 / Masih ada slot kosong" (kode: "Pindah ke slot lain"), karena butuh geser ke tanggal berikutnya dan pencarian slot kosong. `LifestyleNote` tetap tampil (RULE-P046), tidak ada di mockup | Open: OQ-P44 |
| SCR-P27, P28 Fokus; dialog keluar | 22 sampai 25 (2026-12-17) | Dibangun: siap mulai (segmen Fokus/Singkat/Panjang, "Fokus" di cincin, "+5 menit" di bawah cincin, kartu tugas judul + rencana + "Ganti", "Sesi n dari m hari ini.", tombol "Mulai fokus" selebar layar, "Mulai tanpa memilih tugas"); timer berjalan (judul tugas dan rencana di bawah cincin, tombol "Detail tugas"); sheet Detail tugas (tenggat, jumlah subtugas, subtugas yang bisa dicentang, kalimat penyemangat); dialog keluar ("Lanjut fokus" / "Keluar"). Latar lavender muda. Tidak dibangun / berbeda: (a) gerigi pengaturan Pomodoro tetap di bar atas saat siap mulai karena tidak ada jalan lain ke pengaturan itu; (b) navigasi bawah tetap tampil saat timer berjalan (mockup menyembunyikannya; OQ-P40); (c) tombol X tetap ada di kiri atas saat berjalan sebagai jalan keluar yang terlihat, membuka dialog keluar; (d) cincin tidak mengecil ke atas saat sheet terbuka; (e) "Keluar" menghentikan sesi dan menampilkan ringkasan "dihentikan lebih awal", sedangkan teks mockup berbunyi "Waktu sesi ini akan diatur ulang"; (f) titik siklus, petunjuk jeda, tombol "Hentikan sesi", dan kartu tugas saat ini berpensil dihapus dari layar sesuai mockup (widget lamanya belum dibuang). Perilaku "X menutup tanpa menghentikan sesi" berubah | Open: OQ-P91 |
| SCR-P29, P30 Fokus; sesi dihentikan, istirahat | 26, 27 (2026-12-17) | Dibangun: sesi dihentikan (ikon cangkir, "Sesi dihentikan", "Tidak apa-apa. Kamu sudah fokus n menit.", "Mulai lagi", "Kembali ke Beranda"; di bawah semenit memakai kalimat lama); istirahat berlatar lavender (pil jenis tanpa menit, cincin menyusut dengan titik dan keterangan Singkat/Panjang, "Waktunya jeda sebentar", tiga kartu hanya ikon dan judul). Tidak dibangun / berbeda: (a) sesi dihentikan tidak lagi menampilkan statistik, kartu tugas, dan tawaran istirahat (OQ-P65); (b) istirahat tanpa X, gerigi, dan catatan gaya hidup (tetap ada di ringkasan istirahat); pengaturan Pomodoro tetap dari siap mulai dan ringkasan; (c) "Mulai lagi" masih memulai sesi berikutnya dalam siklus (OQ-P91d); keterangan kartu dan kalimat "Pilih satu hal kecil" dilepas | Open: OQ-P91 |
| Pengingat: sheet, layar penuh, heads-up | 28 sampai 30 (2026-12-17) | 28 Done. 29: layar penuh hanya saat HP terkunci (tidak terkunci tetap sheet 28). 30: tombol Selesai dan Tunda membuka aplikasi lalu menjalankan aksi. Di luar mockup: baris Pengaturan "Pengingat layar penuh" untuk izin Android 14+ | **Selaras** (lolos uji founder 2026-12-17) |
| Notifikasi (ulang) | 31 (2026-12-17) | Tata letak diselaraskan. Belum dibangun: baris "Sesi fokus selesai" (OQ-P38c), "Jadwal dari AI siap", "Minum air dulu" (TL-P44); judul dan isi tetap teks pengingat asli | **Selaras** (lolos uji founder 2026-12-17) |
| Catatan, daftar (ulang) | 32 (2026-12-17) | Diselaraskan. Belum dibangun: jumlah lampiran di kartu (lampiran catatan belum ada). Dipertahankan: tombol tambah catatan di kepala, karena "+" bilah bawah tetap Tambah tugas (CMP-P06) | **Selaras** (lolos uji founder 2026-12-17); OQ-P68 (d) |
| Catatan baru; Detail catatan | 33, 34 (2026-12-17) | Baru: layar Detail catatan (SCR-P37; `/note/:id`, formulir ubah di `/note/:id/edit`). Tidak dibangun: toolbar format dan isi berformat (OQ-P87), tombol bagikan (RULE-P031), tombol foto kamera (OQ-P85), pilihan "Seberapa paham" di detail. Kotak penyemangat selalu tampil | **Selaras** (lolos uji founder 2026-12-17) |
| Catatan, Tracker (ulang) | 35 (2026-12-17) | Diselaraskan: hari ini bertepi tebal, ubin statistik tanpa ikon, kartu Per tugas (judul, bilah, "n catatan · p%"; tanpa kotak ikon kategori), chip topik bertepi. Label "Tersimpan" di mockup, sedangkan hitungannya catatan minggu ini (tetap). Mockup menulis "4 dari 7 hari" tetapi menandai 2 hari | **Selaras** (lolos uji founder 2026-12-17); OQ-P93 |
| SCR-P18 Pengaturan (ulang) | 36 (2026-12-17) | Dibangun: judul besar di badan layar, kartu profil dengan huruf awal satu huruf dan \"Ubah profil\", kelompok Pengingat (+ Kebiasaan sehat), Tampilan & tugas (Tema, Tampilan awal, Cara menilai prioritas, Kategori saya), Akun (Bantuan & umpan balik, Tentang, Keluar). Belum berfungsi (ketukan hanya memberi \"Fitur ini segera hadir, ya.\"): Ubah profil, Kebiasaan sehat, Tema, Cara menilai prioritas, Kategori saya, Bantuan & umpan balik. Di luar mockup tetapi dipertahankan di kelompok \"Lainnya\": waktu pengingat tenggat, pengingat layar penuh, sembunyikan judul, jam awal hari, Kontak bantuan (FR-P050), Syarat, Privasi. Teks mockup yang tidak punya data: \"Mahasiswa · Teknik Kimia\" (diganti email), \"Aktif\" di Notifikasi (tetap teks lama), \"Minum air tiap 2 jam\" (diganti \"Segera hadir\"). Ikon Bantuan memakai `messageCircle` (bukan tanda tanya) | Tampilan **Selaras** (lolos uji founder 2026-12-17); fitur: Open OQ-P94 |
| SCR-P38 Tema | 37 (2026-12-17) | Dibangun: halaman (`/settings/theme`) dengan pratinjau (tugas contoh, chip, tombol utama), enam pilihan (Lavender, Ungu, Mawar, Mint, Langit, Persik) dan \"Terapkan tema\". Memilih hanya mengubah pratinjau; \"Terapkan tema\" hanya memberi \"Fitur ini segera hadir, ya.\" Warna lima tema selain Lavender diperkirakan dari gambar. Baris Tema di Pengaturan sekarang membuka halaman ini (nilai tetap \"Lavender\") | Tampilan **Selaras** (lolos uji founder 2026-12-17); fitur: Open OQ-P95 |
| SCR-P31 Tidur & istirahat (ulang) | 38 (2026-12-17) | Diselaraskan: bilah atas tanpa judul (kartu sambutan jadi judul layar), kartu sambutan tanpa lingkaran ikon, baris \"Bangun sekitar\" dalam kotak berlatar lembut, baris baru \"Atur akhir pekan\" (hanya memberi \"Fitur ini segera hadir, ya.\"), teks \"Sekitar pukul 01.00, tanpa suara\". Tetap dipertahankan walau tidak tampak di mockup: catatan saran gaya hidup (RULE-P046, FR-P050) | Tampilan **Selaras** (lolos uji founder 2026-12-17); fitur: Open OQ-P96 |
| SCR-P18 Ubah profil | 39 (2026-12-17) | Dibangun: halaman `/settings/profile` sesuai mockup (kolom Email hanya baca). Belum berfungsi: Simpan, Ganti foto (kamera dilarang RULE-P041; OQ-P85), Ubah kata sandi (tidak ada rute server). Kampus dan Jurusan tidak diisi dari akun (profil mobile hanya `name` dan `email`; server punya `institution_name` dan `major`). Nama panggilan kosong | Open: OQ-P25, OQ-P97 |
| SCR-P20 Hapus akun | 42 (2026-12-17) | Menjadi dialog. Mockup tidak memuat kolom kata sandi: dipertahankan karena API-M017 mewajibkannya (RULE-P023). Keterangan butuh internet dihapus mengikuti mockup. |
| SCR-P42 Rekap minggu | 44 (2026-12-17) | Dibangun: tanggal, judul, donat per kategori dengan legenda dan padanan teks, kartu waktu fokus dan tidur, Bagian terbaik, pilihan perasaan, ajakan Bagi dengan AI (membuka `/split`), Bagikan rekap, Tutup. Berbeda: tanpa target fokus 6 jam dan persen 88% (RULE-P046); tidur "–" (OQ-P99a); perasaan tidak disimpan dan tidak terpilih awal; Bagikan memberi "Fitur ini segera hadir, ya." (RULE-P031); animasi donat 350 ms (tanpa gerak bila reduced-motion); catatan desain di dasar mockup (400 ms, Minggu malam) bukan isi layar | Open: OQ-P100 |
| Bagikan rekap | Tanpa nomor (2026-12-17) | Tampilan dan data minggu berjalan dibangun. Gaya Kategori/Fokus dan sakelar belum mengubah kartu (isinya tidak digambar); Bagikan dan Simpan ke galeri memberi "segera hadir" (RULE-P031) | Open: OQ-P100 |
| Sheet Bagikan ke | Tanpa nomor (2026-12-17) | Tampilan dibangun; semua tujuan memberi "segera hadir". Catatan privasi di mockup menjelaskan pembuatan dan pengiriman gambar yang belum ada; Salin gambar dan tujuan lain belum boleh menurut RULE-P031 | Open: OQ-P100 |
| SCR-P09 Beranda offline | 45 (2026-12-17) | Dibangun: kartu "Bagi dengan AI / Bagi dengan AI butuh internet." nonaktif di atas daftar tugas, tampil selama offline (tetap ada setelah "Mengerti"; asumsi). Chip "Offline" tetap ada walau tidak di mockup (OQ-P48). Tidak tampil di Beranda kosong (sudah ada tombol "Bagi dengan AI") | Menunggu uji |
| SCR-P33 Notifikasi belum aktif | 46 (2026-12-18) | Dibangun di layar Notifikasi saat izin notifikasi mati: kartu ajakan, "Buka pengaturan HP" (membuka pengaturan notifikasi sistem), "Nanti saja" (menampilkan riwayat untuk kunjungan itu), tiga saklar nonaktif. Saklar Pengingat tugas, Jeda fokus, Pengingat tidur hanya penanda (belum ada pengaturan per jenis; OQ-P101). Selama izin mati, riwayat tersembunyi sampai "Nanti saja" (asumsi) | Menunggu uji; Open: OQ-P101 |
| Galat umum | 47 (2026-12-18) | Dibangun layar `/server-error` (ikon awan, judul, pesan, Coba lagi, Kembali ke Beranda, kode). Belum dipicu otomatis oleh galat API (butuh keputusan kapan layar penuh dipakai dan peta kode ERR-xxx; OQ-P102). Teks "[Ilustrasi: awan sedang istirahat]" dianggap catatan desain, bukan isi | Menunggu uji; Open: OQ-P102 |
| Layar lain | Belum diserahkan | Dibandingkan saat mockupnya diserahkan | Menunggu |

---

## 4. Pertanyaan Terbuka

Hanya yang masih butuh keputusan. Teks lengkap tiap OQ ada di `archive/oq-2026-12-15.md`.

| ID | Pokok | Memblokir | Status |
|---|---|---|---|
| OQ-P99 | Statistik (mockup 43): (a) sumber data tidur belum ada (kini "–"); (b) "Bulan ini" di luar FR-P033; (c) pintu masuk tidak digambar (sementara Pengaturan > Lainnya); (d) SCR-P40 s.d. P42 menunggu mockup | P111 | Open |
| OQ-P100 | Rekap (mockup 44): (a) target fokus 6 jam dan persen bertentangan dengan RULE-P046, tidak dibangun; (b) perasaan mingguan belum punya tabel atau FR, hanya di layar; (c) rekap Minggu malam (pengingat) tidak dibangun; (d) Bagikan rekap dan Simpan ke galeri menunggu keputusan RULE-P031; isi gaya Kategori/Fokus dan efek sakelar belum ada mockup; (e) pintu: kartu "Rekap minggu ini" di Statistik | P112 | Open |
| OQ-P101 | Notifikasi belum aktif (mockup 46): (a) saklar Pengingat tugas, Jeda fokus, Pengingat tidur belum punya pengaturan per jenis (kini hanya penanda nonaktif); (b) riwayat disembunyikan saat izin mati sampai "Nanti saja" (asumsi; mockup tidak menggambar riwayat) | P116 | Open |
| OQ-P102 | Galat umum (mockup 47): kapan layar penuh dipakai (mis. 5xx dari server) dibanding ErrorAlert di tempat, dan peta kode ERR-xxx; kini hanya halaman `/server-error?code=` | P116 | Open |
| OQ-P103 | Pencarian (mockup): (a) "Pencarian terakhir" hanya di memori; disimpan permanen atau tidak? (b) kotak centang hasil tugas dihapus mengikuti mockup (beda dari Design SCR-P34); (c) "Tugas hari ini" dan "Catatan minggu ini" hanya membuka daftar, belum menyaring | P083 | Open |
| OQ-P104 | Eisenhower (mockup 29), dibangun hanya tampilan atas permintaan founder (menutup OQ-P74): aturan kuadran sementara (penting = prioritas bukan Rendah; mendesak = tenggat paling lambat besok), seret pindah kuadran, "Bagi dengan AI", kontrol empat tab, dan pemilihan di Pengaturan belum ada di PRD | P083 | Open |
| OQ-P105 | Sheet Penilaian Penting & Mendesak (mockup), hanya tampilan: jawaban belum disimpan ke tugas (tidak ada kolom penting/mendesak); "Pakai prioritas biasa" hanya menutup sheet; belum tersambung ke formulir tugas (P105), hanya dibuka dari halaman Eisenhower | P083 | Open |
| OQ-P106 | Kanban (mockup), memakai status tugas yang ada (belum, dikerjakan, selesai): batas saran 3 tugas dikerjakan, pindah kartu lewat ikon pegangan (seret belum ada), "Tambah tugas" selalu menaruh tugas di Belum; belum dibangun: avatar kolaborator, menu titik tiga, kontrol empat tab. Kanban dibuka dari sheet Pilih tampilan | P083 | Open |
| OQ-P107 | Ubah kata sandi (mockup), hanya tampilan: Simpan hanya memeriksa isian di perangkat (belum ada panggilan ke server `ChangePasswordRequest`); "Lupa kata sandi?" memberi kabar "segera hadir" karena rute itu publik; syarat "Ada huruf dan angka" tidak ditampilkan (OQ-P76, server hanya mewajibkan panjang) | P083 | Open |
| OQ-P108 | Bantuan & umpan balik (mockup; menutup OQ-P26 sebagai tampilan): (a) isi lima jawaban kecuali yang pertama adalah naskah awal saya, perlu ditinjau; (b) halaman Kirim masukan hanya tampilan (isian diperiksa di perangkat, tidak dikirim; "Sertakan info perangkat" belum mengumpulkan apa pun) dan "Email dukungan" belum berfungsi (belum ada tujuan umpan balik; alamat dukungan@relaxboss.id dari mockup belum dikonfirmasi; `LinkOpener` hanya http/https) | P083 | Open |
| OQ-P109 | Tentang Relaxplan (mockup): sheet lama diganti layar penuh; "Beri nilai Relaxplan" belum berfungsi (belum ada tautan toko); "Lisensi sumber terbuka" memakai halaman lisensi bawaan Flutter; versi memakai nomor asli (mis. 0.1.0), bukan "0.1" | P083 | Open |
| OQ-P111 | Kebijakan privasi (mockup): isi mockup (4 bagian contoh) tidak dipakai; teks asli 7 bagian di `assets/texts/privacy.md` tetap (judul "Kebijakan privasi Relaxplan", tanggal 8 Desember 2026 beda dari mockup 15 Desember). Kartu "Singkatnya" ditambah dengan naskah awal saya, perlu ditinjau: mockup menulis "mengunduh atau menghapus", tetapi ekspor data belum ada di PRD (mockup juga menyebut "mengekspor rekap kegiatan"); catatan dokumen di mockup tidak ditampilkan | P083 | Open |
| OQ-P112 | Dialog Keluar (mockup): judul "Keluar dari akun?" dan isi "Tugas dan catatanmu tetap aman" dipakai saat semua perubahan sudah tersinkron; peringatan "Tugas di HP ini akan dihapus" hanya tampil bila ada perubahan belum tersimpan (teks lama dipertahankan). Aksi "Keluar" bergaris biasa, bukan merah (mengikuti mockup); catatan fokus & aksesibilitas tidak ditampilkan | P083 | Open |
| OQ-P113 | Statistik, Bulan ini (mockup; membuka OQ-P99b sebagai tampilan): (a) rata-rata tidur tetap "–" (OQ-P99a); (b) kartu kedua Sorotan terpotong di mockup, "Sesi fokus terpanjang" dan "N menit" adalah naskah awal saya; (c) "Naik N dari <bulan lalu>" hanya tampil bila naik dan bulan lalu punya tugas selesai (penurunan tidak disorot); judul "Bulan yang hangat." tampil bila ada tugas selesai; (d) minggu pada grafik hanya menghitung tugas di dalam bulan; (e) tab Bulan ini tanpa kartu Rekap; ketuk baris angka masih "segera hadir"; catatan desain & aksesibilitas tidak ditampilkan | P083 | Open |
| OQ-P110 | Syarat & ketentuan (mockup): isi mockup (4 bagian, contoh sementara) TIDAK dipakai; teks asli 7 bagian di `assets/texts/terms.md` tetap, hanya tampilannya diselaraskan (keterangan "Terakhir diperbarui" di bawah judul). Tanggal di berkas (8 Desember 2026) beda dari mockup (15 Desember 2026); catatan dokumen di mockup tidak ditampilkan | P083 | Open |
| OQ-P98a | Pratinjau mockup 15: (a) "Padat" dipakai bila rata-rata >= 120 menit per hari, tanpa label lain bila di bawahnya; (b) "Tersisa n hari" = jumlah hari yang berisi bagian | Tidak | Open (dipakai `[Assumption]`) |
| OQ-P98b | Ubah Mulai: lama blok tetap (selesai ikut bergeser). Ubah Selesai: menit dan porsi tidak ikut berubah | Tidak | Open (dipakai `[Assumption]`) |
| OQ-P98c | Mockup 15 tidak memuat "Total 100%", "Ratakan porsi", "Saran AI", nama tugas, dan "Hapus hari": total dan Ratakan hanya tampil bila belum 100%; Saran AI (RULE-P081), sisa jatah, dan Hapus hari dipertahankan | Tidak | Open (dipakai `[Assumption]`) |
| OQ-P98e | Mockup 16 tidak memuat "Sisa jatah Bagi dengan AI hari ini: n kali.": teks dipertahankan kecil di bawah daftar. Mockup 17 tidak memuat "Ubah isian" terpisah: diganti "Ubah" di kartu "Tugas yang kamu isi" | Tidak | Open (dipakai `[Assumption]`) |
| OQ-P98d | Hari bentrok pertama terbuka sendiri saat pratinjau tampil (mockup 15 menampilkannya terbuka); yang lain tertutup | Tidak | Open (dipakai `[Assumption]`) |
| OQ-P77 | Pengingat per tugas (mockup 11): (a) kosong = ikut Pengaturan > Pengingat tenggat (dibangun sementara, agar tugas lama tidak berubah), atau kosong = tanpa pengingat; (b) satu pilihan per tugas (dibangun) atau boleh beberapa; (c) nasib baris global di Pengaturan | Perilaku pengingat | Diputuskan sementara |
| OQ-P78 | Saklar "Pengingat alarm" (mockup 11, layar penuh meski HP terkunci) butuh izin layar penuh yang tidak ada di daftar izin RULE-P041 dan Architecture 10; tidak dibangun, barisnya tidak ditampilkan | Baris alarm di sheet | Open |
| OQ-P79 | Detail tugas (mockup 12): (a) baris Ingatkan hanya tampil bila tugas punya pengingat sendiri, atau juga menampilkan bawaan Pengaturan; (b) chip "Dari AI" di baris Ingatkan mengikuti asal tugas (`source = ai`), bukan asal pengingat; (c) "Catatan belajar" menampilkan semua catatan bertaut tugas (belum dibatasi jumlah) | Tidak ada | Open |
| OQ-P80 | Bagi dengan AI berjam (mockup 13 dan 15). **Diputuskan founder 2026-12-16:** server memberi jam tiap bagian (mengubah FR-P012 dan FR-P013 saat P096); "Ingatkan saya" mengisi `reminder_offsets` tiap tugas hasil, dan bila tidak dipilih tugas ikut pengingat tenggat global (Pengaturan), jadi tidak ada pilihan bawaan (mockup memilih 30 menit; pilihan dapat dikosongkan); pengingat dihitung dari jam selesai blok tugas harian. **Masih perlu:** (a) rentang jam, `[Assumption]` dipakai di P096 (usulan): Pagi mulai 08.00 (jendela 06.00 sampai 12.00), Siang 13.00 (12.00 sampai 15.00), Sore 16.00 (15.00 sampai 18.00), Malam 19.00 (18.00 sampai 21.00); blok yang tidak muat digeser lebih awal agar selesai di batas jendela; bawaan Pagi seperti mockup, boleh dilepas (tanpa jam, seperti sekarang); jam tidur ditangani klien (FR-P026), server tidak menerimanya (RULE-P082); (b) bentrok di pratinjau (P074b, OQ-P42e, OQ-P55c) | P096 s.d. P098 | Sebagian diputuskan |
| OQ-P81 | Lampiran. **Diputuskan founder 2026-12-16 (menjawab sebagian OQ-P8):** unggah dari Detail tugas dan formulir Tambah tugas (catatan ikut, FR-P030); kuota total 50 MB per pengguna; bila penuh, pengguna menyimpan tautan dengan deskripsi (tabel baru); batas per berkas tetap 5 MB dan 3 per tugas atau catatan (FR-P032); tipe berkas jpeg, png, pdf, **xlsx, docx** (daftar putih Schema ENT-P09 diperluas di P099); unggah dari formulir yang belum tersinkron antre sampai tugas ada di server. **Masih perlu:** (c) tautan: batas jumlah, hanya http(s), ikut `pull` sinkron (dipakai di P099 `[Assumption]`: maks. 10 per pemilik, url maks. 2000, deskripsi wajib maks. 200, entitas sinkron `link`); (d) berkas terhapus tidak dihitung kuota `[Assumption]`; (e) "3 per tugas" berlaku untuk berkas saja, tautan dihitung terpisah `[Assumption]` | P099 s.d. P101 | Sebagian diputuskan |
| OQ-P83 | Pemilih berkas untuk P101. **Diputuskan founder 2026-12-17:** hanya `file_picker` (pemilih sistem; jpg, jpeg, png tetap bisa dipilih lewat filter ekstensi); `image_picker` tetap dilarang. Dikerjakan bersama P101: audit mengecualikan `file_picker` saja (manifest gabungan tetap diperiksa), catatan di RULE-P041, buang izin ikutan bila ada lewat `tools:node="remove"` | P101 | Diputuskan |
| OQ-P84 | Membuka lampiran. **Diputuskan founder 2026-12-17:** membuka lampiran adalah fitur dan diizinkan, sebagai aturan (RULE-P031 dan P041 diubah di Rules 0.5), bukan pengecualian sementara. Paket pembuka (mis. `open_filex`) dan pengecualian `privacy_audit` dikerjakan di P101 (manifest gabungan tetap diperiksa). Gambar boleh dipratinjau di dalam aplikasi. **Mockup UI lampiran:** founder akan memberi saat P101 dimulai; P101 menunggu mockup itu (RULE-P056) | P101 | Diputuskan |
| OQ-P85 | Mockup P101: (a) "Ambil foto" butuh kamera (dilarang RULE-P041, `image_picker` dilarang); (b) batas "10 MB" vs 5 MB (sementara 5 MB, FR-P032). Bagian (c) sub-sheet dan fitur yang belum ada di PRD dipindah ke P103, P104, OQ-P87 | P101 | Open |
| OQ-P88 | Mockup tautan: (a) deskripsi "0/80" di mockup vs 200 di data (OQ-P81c); sementara formulir 80, data tetap 200; (b) **dijawab mockup 2026-12-17: kartu Penyimpanan selalu tampil (P101e)**; (c) menu titik tiga hanya "Hapus tautan"; (d) tautan baru pada tugas atau catatan baru ditampung dan disimpan bersama formulir; (e) tautan tampil di daftar Lampiran Detail tugas padahal mockup 12 belum memuatnya | P101d | Open |
| OQ-P89 | Estimasi (mockup 10, P103): (a) langkah stepper 30 menit dan batas bawah 30 menit; (b) "Seharian" = 8 jam (480 menit); (c) mengetuk pilihan cepat yang aktif melepas estimasi (mockup tidak menggambar cara menghapus); (d) chip Subtugas, Estimasi menampilkan jumlah atau nilainya (mockup 10 formulir utama belum menunjukkan) | P103 | Open |
| OQ-P90 | Mockup 18: arti bendera dan bulan di strip tanggal, sumber "Deadline · Sab 19 Des" (tugas punya tenggat selain tanggal), kolom lokasi tugas, dan aturan ikon kanan kartu (kotak centang, bendera, tetes air) | Fase 2 | Open |
| OQ-P91 | Mockup 22 sampai 25: apakah timer berjalan menyembunyikan navigasi bawah dan di mana pengaturan Pomodoro berada; apa arti "diatur ulang" pada dialog keluar (buang sesi atau catat sebagian); apakah tugas masih bisa diedit dari layar timer; (d) "Mulai lagi" setelah sesi dihentikan (mockup 26): ulang sesi yang sama atau lanjut siklus berikutnya (sekarang lanjut). Mockup 26 menyiratkan sebagian waktu dicatat; dibangun begitu | Fase 2 | Open |
| OQ-P92 | Mockup 29 dan 30. **Diputuskan founder 2026-12-17:** izin layar penuh diizinkan (RULE-P041). Asumsi asisten: tombol notifikasi membuka aplikasi (tanpa proses latar), Tunda 10 menit; kebijakan Play untuk `USE_FULL_SCREEN_INTENT` ditinjau di TASK-P062 | Tidak memblokir | Diputuskan |
| OQ-P90 | Kartu Penyimpanan saat pemakaian belum diketahui (offline, gagal, memuat): sementara disembunyikan agar tidak menampilkan "0 MB" yang keliru; mockup tidak menggambar keadaan ini | P101e | Open |
| OQ-P97 | Ubah profil (mockup 39), fitur yang diinginkan founder tetapi belum ada di PRD: (a) Nama panggilan vs Nama lengkap, sedangkan server hanya punya satu kolom `name`: kolom baru atau turunan; (b) `PATCH /me` untuk `name`, `institution_name`, `major` (OQ-P25) dan `GET /me` mengirim `institution_name`, `major`; (c) Ubah kata sandi saat masuk (belum ada rute); (d) Ganti foto (`avatar_updated_at` ada di server; kamera dilarang) | P108 | Open |
| OQ-P96 | Tidur & istirahat (mockup 38), fitur yang diinginkan founder tetapi belum ada di PRD: \"Atur akhir pekan\" (jam tidur dan target berbeda untuk Sabtu dan Minggu): (a) tulis FR; (b) layar tujuan dan kolom `settings` baru (Drift skema baru); (c) pengaruhnya ke pengingat dan dialog bentrok (SCR-P32); (d) apakah catatan saran gaya hidup tetap di bawah daftar, sebab mockup tidak menggambarkannya | P083 | Open |
| OQ-P95 | Tema (mockup 37), fitur yang diinginkan founder tetapi belum ada di PRD: (a) tulis FR Tema; (b) nilai heksadesimal resmi tiap tema (sekarang perkiraan di `RbThemeSwatch`); (c) token mana yang berganti (primary, pastel, tombol navigasi) dan kontras teks tiap tema (RULE-P052); (d) pilihan disimpan lokal saja (kolom di `settings`, Drift skema baru) atau disinkronkan ke server; (e) apakah \"Pratinjau\" cukup sebagai kartu atau tema berlaku langsung saat dipilih | P106, P107 | Open |
| OQ-P94 | Pengaturan (mockup 36), fitur yang diinginkan founder tetapi belum ada di PRD: (a) Ubah profil + peran/jurusan (\"Mahasiswa · Teknik Kimia\"; OQ-P25, belum ada rute server); (b) Kebiasaan sehat (minum air tiap 2 jam; TL-P04); (c) Tema (Lavender dan lainnya); (d) Cara menilai prioritas (Eisenhower; OQ-P74); (e) Kategori saya (kelola kategori); (f) Bantuan & umpan balik (belum ada tujuan; OQ-P26); (g) status \"Aktif\" di Notifikasi; (h) letak pengaturan yang tidak digambar mockup (kelompok \"Lainnya\"): pindahkan ke dalam layar lain, atau tetap | P083 | Open |
| OQ-P93 | Tracker (mockup 35): (a) label ubin "Tersimpan" untuk 6 catatan, padahal hitungan kode adalah catatan minggu ini (dipertahankan); apakah ubin harus menghitung semua catatan; (b) mockup menulis "4 dari 7 hari" tetapi menandai 2 hari (kode menghitung hari yang ditandai) | P083 | Open |
| OQ-P86 | Penampil Dokumen. **Diputuskan founder 2026-12-17:** Unduh boleh (Rules 0.6) dan "Mulai fokus" memulai Fokus untuk tugas pemilik lampiran; keduanya dikerjakan di P102. **Masih Open:** Bagikan dan Salin tautan masih bertentangan dengan RULE-P031 (berbagi massal dan salinan keluar aplikasi); pratinjau PDF dalam aplikasi (gulir, "3 dari 12", pencarian) butuh paket render PDF baru (dependency dan pustaka native); ikon cari dan bagikan di bar bawah mengikuti keduanya | P102 | Open |
| OQ-P87 | Diputuskan founder 2026-12-17: tanpa toolbar format (teks biasa); batas tetap 2.000 (bukan 500); satu tugas banyak catatan belajar, satu catatan satu tugas (P104b, FR-P004a). Tersisa: kartu "Estimasi membantu Bagi dengan AI" | P104 | Sebagian dijawab |
| OQ-P82 | Pratinjau berjam: saat pengguna mengubah porsi sehingga menit bagian berubah, jam mulai tetap dan jam selesai = mulai + menit (paling akhir 23.59) `[Assumption]`. Perlu keputusan founder bila jam harus tetap, atau digeser seperti server | P097, P098 | Open |
| OQ-P75 | Beranda mockup 8: (a) strip prioritas hanya warna tanpa teks kasatmata (RULE-P052 meminta ikon atau teks): terima, atau tambah penanda; (b) chip kategori memfilter di tempat, bukan membuka Tugas | Penutupan P083 Beranda | Open |
| OQ-P74 | Eisenhower (mockup 29), fitur Fase 4: bangun sekarang sebagai task baru atau tunda sampai Fase 4 disusun | Task Eisenhower | Open |
| OQ-P45 | Alur slide terakhir Onboarding: tetap "Buat akun" (usulan), atau "Lanjut" ke Daftar, atau Penyiapan sebelum akun | Alur slide terakhir | Open |
| OQ-P44 | Dialog tidur: "geser ke besok pagi" (tanggal berikutnya) dan pencarian slot kosong otomatis belum dibangun | Perilaku SCR-P32 | Open |
| OQ-P42e, OQ-P55c | Arti bentrok di pratinjau AI (rencana AI tanpa jam) | TASK-P074b | Open |
| OQ-P63a-c | Fokus berjalan: tombol jeda, tombol lompat, kartu "Setelah sesi ini" | Tidak memblokir | Open ((d) diputuskan sementara) |
| OQ-P59c | Arti ikon bulan sabit dan bendera di kisi Jadwal bulan | Tidak memblokir | Open |
| OQ-P75 | Gambar akhir tiap slide Onboarding (ikon sementara dipakai) | Tidak memblokir | Diputuskan sementara; gambar akhir Open |
| OQ-P36 | Aturan server Fase 2 yang ditulis asisten (blok tidak lewat tengah malam, sesi fokus disinkron setelah berakhir, batas detik) | Tidak memblokir | Open (usulan: diterima) |
| OQ-P14 | Enkripsi disk atau cadangan hosting | TASK-P062 | Ditunda |
| OQ-P21 | Teks Ketentuan dan Privasi adalah draf asisten; ditinjau di P062 | TASK-P062 | Diputuskan sementara |
| OQ-P33 | Batas waktu AI (server sampai sekitar 40 detik, klien 50 detik) | Tidak memblokir | Open |
| OQ-P34 | `minutes_per_day`: `/split` 1..1440 vs mutasi `plan` 15..720 | Tidak memblokir | Open |
| OQ-P32 | Prompt `todo` ditulis asisten (pengecualian RULE-P036) | Tidak memblokir | Open |
| OQ-P16 | 401 menghapus data lokal; antrean belum terkirim hilang | Tidak memblokir | Open |
| OQ-P18 | Server tidak membatasi jumlah baris Relaxplan per pengguna | P062 | Open |
| OQ-P19 | Kursor tidak berlaku (410, 422): baris lokal tidak dihapus | Tidak memblokir | Open |
| OQ-P20 | Data pull tanpa `created_at` | Tidak memblokir | Open |
| OQ-P24 | Jam pengingat tenggat tanpa jam: sementara 09.00 | Tidak memblokir | Open |
| OQ-P25 | Tidak ada `PATCH /me`; profil hanya baca | Tidak memblokir | Open |
| OQ-P26 | "Bantuan dan umpan balik" belum punya tujuan | Tidak memblokir | Open |
| OQ-P11 | Bawaan saklar "sembunyikan judul" di notifikasi | Tidak memblokir | Open |

Selain yang tercantum di atas, semua OQ-P37 s.d. OQ-P76 berstatus **Diputuskan** atau **Diputuskan sementara** (asumsi yang dibangun; ubah bila tidak cocok). Daftar dan alasannya ada di arsip OQ. Ditutup: OQ-P35 (tautan RelaxMate dibatalkan 2026-12-15), OQ-DP2, OQ-P5, OQ-P27, OQ-P28, dan yang lebih lama (OQ-P1, P2, P3, P6, P9, P12, P13, P15, P17, P23, P29, P30, P31, OQ-S1, OQ-AP2 s.d. AP5).

---

## 5. Catatan Teknis (yang masih berlaku)

- Flavor dev: `flutter run --flavor dev -t lib/main_dev.dart --dart-define=API_BASE_URL=http://10.0.2.2:8000`. Pemeriksaan format di Windows: `dart format --output=none --set-exit-if-changed lib test` (jangan dari root; path `build\` terlalu panjang).
- Sandbox asisten tidak punya Flutter dan Laravel: `pub get`, `analyze`, `test`, `migrate`, Postman, dan uji perangkat hanya dijalankan founder. Sandbox dapat memasang PHP CLI lewat `apt` (dipakai untuk `php -l` dan harness stub), tanpa vendor Laravel, dan Dart SDK dari conda-forge (paket `dart-sdk`) yang hanya cukup untuk `dart format` dan pemeriksaan sintaks (pub.dev tidak dapat diakses, jadi `pub get`, `analyze`, dan `test` tetap tidak bisa). Hasil per butir uji manual biasanya tidak dirinci.
- Tes `reminder_scale_test` (10.000 tugas) sempat melewati batas 5000 ms pada suite penuh; tidak terkait perubahan kode lain. Jalankan sendiri bila gagal.
- Tes widget yang mengetuk widget di luar layar uji (800 x 600): `tester.ensureVisible` hanya memindahkan posisi gulir tanpa `pump`, jadi `tap` langsung sesudahnya masih memakai posisi lama dan gagal (peringatan "would not hit test"). Pakai urutan `ensureVisible`, `pumpAndSettle`, `tap` (helper `_tapVisible`, sudah ada di `tasks_screen_test`, `task_detail_screen_test`, dan `month_screen_test`).
- Pengingat: batas 200 alarm dalam jendela 30 hari (Architecture 6.16). Pengingat tidur (TASK-P077) mengambil jatah tetap paling banyak 28 alarm (14 hari x 2) lebih dulu; tugas mengisi sisanya, jadi kapasitas tugas menjadi 172 saat dua pengingat tidur menyala (Architecture 6.29).
- Kontak bantuan memakai nomor asli Healing119.id (RULE-P008); nomornya harus dicoba ditelepon sebelum rilis.
- APK universal `prodRelease` 65,2 MB (NFR-P04 menargetkan <= 40 MB); ukuran unduhan nyata dari AAB diukur di TASK-P062.
- Penandatanganan rilis masih memakai kunci debug sampai TASK-P062 (audit `--release` menandainya FAIL, sudah diketahui).
- Prompt `todo-split` (versi `2026-12-11.1`) ditulis asisten; judulnya memuat pokok tugas pendek. Sesuaikan bila nama rencana ditambahkan di depan judul.
- Teks consent, Ketentuan, dan Privasi adalah draf asisten (OQ-P21).
- Tes: jalankan hanya folder tes yang terkait task (aturan di Workflow.md bagian 5); `flutter test` penuh hanya pada titik yang disebut di sana.

---

## 6. Log Sesi

Simpan 5 entri terakhir, satu baris pendek tiap entri. Entri lama dipindah ke `archive/` (Workflow.md bagian 7).

| Tanggal | Ringkasan |
|---|---|
| 2026-12-18 | Statistik Bulan ini lolos uji tes dan manual (founder); P083 Done. Next: P082 (belum dikerjakan). |
| 2026-12-18 | Dialog Keluar lolos uji (founder). P083 Statistik, tab Bulan ini dibangun dari data lokal (ringkasan, per minggu, kalender, kategori, sorotan), menunggu uji; selisih di OQ-P113. |
| 2026-12-18 | Kebijakan privasi lolos uji (founder). P083 Dialog Keluar diselaraskan (dialog khusus, tombol Batal utama), menunggu uji; selisih di OQ-P112. |
| 2026-12-18 | Kotak anotasi lolos uji (founder). P083 Kebijakan privasi diselaraskan (kartu "Singkatnya"; layar legal dipakai bersama Syarat), menunggu uji; selisih di OQ-P111. |
| 2026-12-18 | P083 kotak "Catatan desain & aksesibilitas" (anotasi mockup) dihapus dari layar dan `app_texts.dart`: Eisenhower, Penilaian, Kanban, Bantuan, Kirim masukan, Tentang, Ubah kata sandi; menunggu uji. |
| 2026-12-18 | Pencarian lolos uji (founder); Done. P083 Cara menilai prioritas dibangun hanya tampilan (pilihan tidak disimpan, OQ-P74), menunggu uji. |
| 2026-12-18 | TASK-P116 lolos uji (founder); Done. P083 Pencarian diselaraskan (tugas, catatan, nama lampiran), menunggu uji; selisih di OQ-P103. |
| 2026-12-18 | TASK-P115 lolos uji (founder); Done. TASK-P116 Notifikasi belum aktif dan galat umum (mockup 46, 47) dibangun, menunggu uji. Next: P082. |
| 2026-12-17 | TASK-P114 lolos uji (founder); Done. TASK-P115 Beranda offline (mockup 45) dibangun, menunggu uji. |
| 2026-12-17 | TASK-P113 lolos uji (founder); Done. TASK-P114 sheet Bagikan ke (tampilan saja) dibangun, menunggu uji. |
| 2026-12-17 | TASK-P112 Rekap minggu (mockup 44) lolos uji dan tes (founder); Done. Fitur di OQ-P100. Next: P082. |
| 2026-12-17 | TASK-P083 Pengaturan (mockup 36) lolos uji (founder); enam baris belum berfungsi (OQ-P94). |

---

## 7. Arsip

| Berkas | Isi |
|---|---|
| `archive/task-board-2026-12-15.md` | Status Proyek lama, Roadmap, Task Board dengan catatan rinci tiap task Done |
| `archive/selisih-mockup-2026-12-15.md` | Daftar Selisih Mockup lengkap, semua kelompok P083 |
| `archive/oq-2026-12-15.md` | Semua Pertanyaan Terbuka beserta teks lengkap dan status |
| `archive/log-sesi-2026-12-15.md` | Log Sesi 2026-12-12 s.d. 2026-12-15 |
| `archive/progress-arsip-2026-12-12.md` | Arsip lama: Catatan Teknis per task, keputusan, hasil verifikasi, Log Sesi sampai 2026-12-12 |
