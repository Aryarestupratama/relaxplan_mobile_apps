# Relaxplan Mobile - Rules (Aturan Proyek)
Version: 0.14 | Status: Draft | Last updated: 2026-12-23
Depends on: PRD Relaxplan Mobile, Architecture Relaxplan Mobile, Schema Relaxplan Mobile, Design Relaxplan Mobile, Rules RelaxMate Mobile, Rules RelaxBoss (web) | Owner: Founder (solo developer)

Dokumen ini adalah panduan kerja founder sebagai pengembang tunggal untuk **repo mobile Relaxplan (Flutter)**; bantuan AI boleh dipakai dengan tetap mengikuti seluruh aturan, melakukan verifikasi manual, dan tidak menganggap keluaran otomatis sebagai bukti kebenaran. Untuk pekerjaan di **repo web** (task backend `TASK-P01x` dan sejenisnya), `Rules.md` web tetap berlaku penuh; aturan di sini hanya menambah. Kata MUST, MUST NOT, SHOULD dipakai secara tegas. Kedalaman: **Lite**. Prinsip: sederhana, fungsi dulu, aman dulu.

Dokumen ini sengaja pendek: **catatan pemeriksaan per task dan log sesi ditulis di `progress.md`, bukan di sini.**

---

## 1. Proses

| ID | Aturan |
|---|---|
| RULE-P001 | Sebelum mulai bekerja, baca `docs/progress.md` (bagian Status Proyek) dan ikuti `docs/Workflow.md`. Mulai dari task berstatus `Next`, kecuali founder meminta task lain secara eksplisit. |
| RULE-P002 | Kerjakan satu task pada satu waktu. Kutip dengan ID (misalnya `TASK-P031`). |
| RULE-P003 | Dilarang menambah fitur di luar PRD. Ide baru ditulis di `docs/TODO-LATER.md`. |
| RULE-P005 | **Doc Sync:** setiap perubahan perilaku, endpoint, data, atau keputusan memperbarui dokumen terkait dan `progress.md` pada akhir task yang sama, sebelum task ditandai `Done`. Cakupan minimum per jenis task (termasuk task UI murni) diatur di `docs/Workflow.md` bagian 7. |
| RULE-P006 | Bila dokumen ambigu atau bertentangan, catat sebagai Open Question di `progress.md` dan putuskan sebelum melanjutkan; jangan menebak lalu menulisnya seolah fakta. |
| RULE-P007 | **Desain:** token dan komponen di `Design.md` adalah acuan; **nilai kode (bukan mockup Stitch) menang** bila berbeda (Design bagian 2). Tata letak layar yang belum ditulis dibangun sederhana (fungsi dulu); jangan berhenti menunggu desain final. |
| RULE-P008 | **Data:** sebelum rilis, data uji memakai akun dummy bertanda jelas (`example.test`). Kontak bantuan memakai kontak publik asli Healing119.id (keputusan OQ-P27, 2026-12-12), karena nomor palsu di layar bantuan berisiko; nomor tetap dicoba ditelepon sebelum rilis. Build `prod` tidak boleh memuat data dummy lain (RULE-P048). |
| RULE-P009 | **Panduan uji manual** diberikan di obrolan pada setiap task (command dan langkah uji), tidak disimpan sebagai berkas di `docs/`. |

---

## 2. Git dan Dokumen

| ID | Aturan |
|---|---|
| RULE-P010 | Satu branch saja: `main`. Kerja langsung di `main`. |
| RULE-P011 | Alur setiap update: commit, lalu push. Tanpa branch, pull request, CI, atau hook. |
| RULE-P012 | Pesan commit MUST dalam bahasa Inggris, singkat dan jelas (misalnya `add task detail screen`). |
| RULE-P013 | Tidak boleh masuk repo: keystore (`*.jks`, `*.keystore`), `key.properties`, `.env`, `google-services`, kunci apa pun, ekspor data, `*.jsonl`, basis data lokal (`*.sqlite`, `*.db`), tangkapan layar yang memuat data pengguna nyata. Daftar ada di `.gitignore`. |
| RULE-P014 | **Dokumen proyek ada di `docs/` dan ikut di-commit** (PRD, Architecture, Schema, Design, Rules, `progress.md`, `TODO-LATER.md`). Dokumen MUST NOT memuat secret, data pengguna nyata, nomor telepon pribadi, atau isi percakapan. Di repo juga ada `README.md` ringkas, kode, aset, dan `tool/` untuk alat bantu pengembangan (A-RP2). |

---

## 3. Kode

| ID | Aturan |
|---|---|
| RULE-P020 | Dart mengikuti gaya resmi (`dart format`), `analysis_options.yaml` ketat (`flutter_lints`, `strict-casts`, `strict-inference`, `strict-raw-types`, dan lint `always_declare_return_types`, `always_use_package_imports`, `avoid_dynamic_calls`, `avoid_print`, `prefer_single_quotes`, `unawaited_futures`; `android/` dan platform lain dikecualikan); `flutter analyze` bersih sebelum push (dijalankan manual, bukan gerbang). Berkas terbangkit (`*.g.dart`) dikecualikan dari analisis. |
| RULE-P021 | Hindari `dynamic`, `!` (null-bang) tanpa alasan, dan `// ignore:`. `dynamic` hanya sebagai argumen tipe yang dipaksa API pustaka. Model data bertipe; JSON diparse di satu tempat (lapisan `data/`). |
| RULE-P022 | Widget tipis: tampilan saja. Panggilan jaringan hanya lewat repository atau `SyncEngine`; akses basis data hanya lewat repository atau DAO; logika lewat provider atau controller. Widget tidak memanggil `dio` atau Drift langsung. |
| RULE-P023 | Semua input pengguna tetap divalidasi di server. Validasi klien hanya untuk kemudahan. |
| RULE-P024 | Satu fitur satu folder (`features/<nama>/{data,state,ui}`); widget bersama di `shared/widgets/`; satu widget publik per berkas; nama berkas `snake_case`, kelas `PascalCase`. |
| RULE-P025 | Identifier berbahasa Inggris, teks untuk pengguna Bahasa Indonesia. |
| RULE-P026 | Konstanta produk (batas teks, URL, nama preferensi, jam awal hari, jendela pengingat) hanya dari `core/config`; nilai dari server (batas, versi) tidak digandakan di klien selain sebagai nilai cadangan yang diberi nama. URL API hanya lewat `--dart-define`. |
| RULE-P027 | Tidak ada kode mati, `print`, `debugPrint` berisi data pengguna, atau TODO tanpa ID task yang tertinggal saat push. Bentuk TODO: `TODO(TASK-Pxxx)`. |

---

## 4. Arsitektur dan Data

| ID | Aturan |
|---|---|
| RULE-P030 | Aplikasi hanya berbicara ke API `/api/v1` milik sendiri. Dilarang memanggil Groq atau layanan AI lain langsung; dilarang menyimpan API key apa pun di aplikasi. |
| RULE-P031 | Token hanya di `flutter_secure_storage`. Data tugas dan catatan hanya di basis data lokal privat aplikasi (Drift) dan di server; dilarang ditulis ke penyimpanan bersama, cache berkas lain, preferensi, log, papan klip otomatis, atau ekspor. **Pengecualian lampiran (FR-P032, 2026-12-17):** berkas lampiran boleh disimpan di folder privat aplikasi (cache unduhan dan salinan antrean unggah) dan dibuka dengan aplikasi lain atas ketukan pengguna pada satu berkas (izin baca sementara, mis. FileProvider); itu fitur, bukan ekspor. **Unduh (founder, 2026-12-17):** pengguna boleh menyimpan satu berkas lampiran ke tempat pilihannya lewat dialog simpan sistem (tanpa izin penyimpanan), atas ketukan pada satu berkas. Berbagi massal, menyalin ke penyimpanan bersama tanpa dialog tersebut, dan membuka tanpa aksi pengguna tetap dilarang. **Pengecualian kartu rekap (founder, 2026-12-19, OQ-P145, FR-P054):** gambar kartu rekap mingguan dibuat di perangkat dan hanya keluar atas ketukan pengguna, lewat sheet bagikan sistem atau simpan ke galeri; data pribadi (nama tugas, data tidur, nama) hanya ikut bila sakelarnya dinyalakan pengguna pada layar Bagikan itu (selalu OFF saat dibuka, tidak diingat); tidak ada berkas gambar disimpan oleh aplikasi sendiri. Pengaturan non-sensitif boleh di `shared_preferences`. **Pengecualian Pencarian terakhir (founder, 2026-12-18, OQ-P103a):** teks kueri pencarian (maks. 5) boleh di `shared_preferences` (`recent_searches`), per perangkat, dibuang lewat "Hapus" dan saat keluar akun; tidak boleh masuk log (RULE-P040). |
| RULE-P032 | Tidak ada proses permanen di server untuk kebutuhan mobile: tanpa streaming, WebSocket, push server, atau antrean (RULE-034 web). Pengingat memakai notifikasi lokal. |
| RULE-P033 | **Waktu:** tenggat, jam tidur, dan tanggal catatan adalah tanggal dan jam lokal mengambang (ADR-P05), tidak dikonversi ke UTC. Cap waktu kejadian nyata (`created_at`, `updated_at`, `completed_at`, `started_at`) UTC ISO-8601. "Hari" tampilan mengikuti `day_start_hour`. Logika tanggal hanya lewat `core/time` (`DayClock`). |
| RULE-P034 | **Offline-first:** UI membaca dari Drift. Setiap tulis pengguna MUST melalui repository dalam **satu transaksi** yang menulis baris lokal dan baris `outbox`; dilarang menulis langsung ke API dari UI atau menunggu server untuk menampilkan perubahan. |
| RULE-P035 | **Sinkron:** mutasi idempoten (`mutation_id`), ID UUID dibuat klien, urutan mutasi induk sebelum anak, penulis terakhir menang (ADR-P03). Tidak ada pengulangan otomatis tanpa batas; pemicu sinkron hanya yang tercantum di Architecture 6.1. Mutasi yang ditolak server tidak diulang. |
| RULE-P036 | Prompt AI tetap di backend (RULE-036 web); aplikasi tidak memuat prompt. Prompt `todo` boleh ditulis asisten (diputuskan founder 2026-12-18, OQ-P32); founder dapat meninjau dan mengubahnya. |
| RULE-P037 | **Basis data lokal:** skema berversi dengan migrasi Drift bernomor; setiap perubahan skema diuji manual dari versi aplikasi sebelumnya. Data lokal tidak boleh dihapus otomatis kecuali saat keluar akun, hapus akun, atau pemulihan yang dikonfirmasi pengguna. |
| RULE-P038 | Waktu dari server ISO-8601; kursor sinkron diperlakukan buram dan diteruskan apa adanya. |
| RULE-P039 | Tangani 401 dengan menghapus token dan kembali ke Masuk; jangan menampilkan galat teknis, jejak tumpukan, atau isi respons. |

---

## 5. Keamanan dan Privasi

| ID | Aturan |
|---|---|
| RULE-P040 | Dilarang mencatat di log perangkat (`logcat`, konsol, pelaporan): judul atau deskripsi tugas, isi catatan, data tidur, token, email, sandi. Log hanya kode, ID, rute, dan durasi. Tidak ada SDK analitik atau pelaporan crash pihak ketiga. |
| RULE-P041 | **Izin minimum.** Hanya yang tercantum di Architecture 10 (internet, notifikasi, alarm tepat waktu, boot, getar, layar penuh untuk pengingat tugas). Dilarang mikrofon, kamera, lokasi, kontak, overlay, `AccessibilityService`, dan penyimpanan luas. **Pengecualian simpan ke galeri (founder, 2026-12-19, OQ-P152c):** `WRITE_EXTERNAL_STORAGE` boleh dengan `android:maxSdkVersion="28"` (Android 8 dan 9), diminta hanya saat pengguna mengetuk \"Simpan ke galeri\"; tanpa batas itu tetap dilarang. **Pemilih berkas sistem (2026-12-17):** `file_picker` boleh dipakai untuk memilih lampiran karena tidak memerlukan izin penyimpanan; `image_picker` tetap dilarang. Izin ikutan di manifest hasil gabungan tidak boleh ada (dibuang bila perlu). Izin diminta hanya setelah penjelasan dan atas aksi pengguna. |
| RULE-P043 | Secret hanya di berkas lokal yang di-ignore (`key.properties`); dilarang di kode, commit, tangkapan layar, atau pesan error. Salinan keystore disimpan terpisah; kehilangannya berarti tidak bisa memperbarui aplikasi. |
| RULE-P044 | Rate limit dan penanganan 429 ditampilkan ramah; klien tidak mencoba ulang otomatis tanpa batas (maks. satu percobaan ulang manual oleh pengguna). |
| RULE-P045 | Judul tugas selalu tampil di notifikasi (keputusan founder 2026-12-18, OQ-P11; saklar "sembunyikan judul" dihapus); payload notifikasi hanya berisi ID. Riwayat notifikasi lokal dibuang setelah 30 hari dan saat keluar akun. |
| RULE-P046 | Aplikasi tidak memuat saran atau catatan medis (keputusan founder 2026-12-23; layar lama yang masih memuat `LifestyleNote` dibersihkan saat diselaraskan). Kalimat penyemangat boleh. Aplikasi tidak mengaku punya perasaan, tidak mendiagnosis, dan tidak memicu rasa bersalah (tanpa streak, tanpa perbandingan dengan orang lain). |
| RULE-P047 | **Tidak berlaku** (OQ-P5 diputuskan tidak, 2026-12-12): teks tugas yang dikirim ke AI tidak melewati `CrisisDetector`. Aturan ini hidup lagi bila keputusan itu diubah. |
| RULE-P048 | **Pengaman rilis:** build `prod` tidak boleh dirilis bila preflight mobile gagal: flavor bukan `prod`, `debuggable=true`, cleartext aktif, `allowBackup` aktif, kontak bantuan fallback kosong atau dummy, versi consent tidak cocok, akun atau endpoint `dev` masih tertanam, atau pengingat belum diuji di >= 2 perangkat nyata. |
| RULE-P049 | Klaim publik (di toko dan aplikasi): hanya yang terkonfirmasi dan benar (teori manajemen waktu dan rujukannya, dampak tidur, jumlah pengguna, enkripsi). Nama, karakter, dan ilustrasi MUST orisinal; tidak meniru aplikasi atau merek pihak lain. Teks consent dan Privasi menyebut setiap pihak ketiga yang memproses isi tugas. |

---

## 6. UI

| ID | Aturan |
|---|---|
| RULE-P050 | Warna, ukuran teks, radius, dan bayangan hanya dari token di `core/theme` (`RbColors`, `RbText`, `RbSpace` sebagai ThemeExtension; `RbRadius`, `RbSize`, `RbShadow`, `RbMotion` sebagai kelas konstanta). Dilarang nilai heksadesimal, `Color(0x...)`, `Colors.*`, dan angka ukuran atau jarak lepas di widget; warna transparan diturunkan dari token. **Nilai token mengikuti kode website (`app.css`) lewat Design RelaxMate**, bukan mockup Stitch. Widget mengakses token lewat `context.rbColors`, `context.rbText`, dan `context.rbSpace`. Pemetaan `color_key` kategori ke token lewat satu fungsi. Nilai tujuh peran warna tema (primary, soft, tint, ink, inkSecondary, inkMuted, hairline) mengikuti tema pilihan pengguna (FR-P036); akses tetap lewat `context.rbColors`. |
| RULE-P051 | Satu set ikon (Lucide untuk Flutter), satu cara animasi komponen: Flutter bawaan (`AnimationController`, `CustomPainter`, `TweenAnimationBuilder`; `flutter_animate` opsional untuk stagger; Lottie, Rive, konfeti, dan `BackdropFilter` di dalam daftar dilarang). Loop tak hingga hanya tiga (bintang Onboarding, awan Galat umum, napas cincin timer Fokus; keputusan founder 2026-12-19). Menambah library lain dicatat di Architecture bagian 12. |
| RULE-P052 | Teks pada permukaan pastel MUST memakai token teks navy; jangan mengandalkan warna saja untuk kategori, prioritas, status, atau makna lain (selalu ada ikon atau teks). Tugas terlambat dan bentrok MUST tidak memakai `danger` atau warna merah. Satu pengecualian (keputusan founder 2026-12-19): di Pratinjau Bagi dengan AI (SCR-P15) bentrok dan tenggat memakai `#D92D20`, tetap disertai ikon atau teks. |
| RULE-P053 | Setiap layar punya status memuat, kosong, galat, sukses, dan offline (Design bagian 4). |
| RULE-P054 | Teks UI pendek diambil dari bank teks Design yang diwujudkan di `core/texts/app_texts.dart` (`AppTexts`); teks panjang (privasi, ketentuan) dari `assets/texts`; teks baru mengikuti nada yang sama ("kamu", hangat, tidak menghakimi). |
| RULE-P055 | Setiap layar: `Semantics` untuk kontrol, target sentuh >= 48dp, teks tetap utuh pada skala 200%, hormati pengurangan gerak (`MediaQuery.disableAnimations`), padanan teks untuk grafik dan cincin; diperiksa dengan TalkBack saat mengerjakan UI. |
| RULE-P056 | **Selaras mockup (TASK-P083):** tata letak, komposisi komponen, urutan, dan teks layar mengikuti mockup yang diserahkan founder; nilai token (warna, ukuran, radius) tetap dari kode (RULE-P007, RULE-P050). Bila mockup memuat **fitur atau perilaku yang belum dibangun** di kode, atau **bertentangan dengan perilaku yang sudah didokumentasikan**, asisten MUST langsung memberi tahu founder di obrolan pada sesi itu, mencatatnya di "Daftar Selisih Mockup" di `progress.md` (dan sebagai Open Question bila butuh keputusan), dan tidak membangunnya diam-diam (RULE-P003, RULE-P006). Mockup tidak disimpan di repo bila memuat data pengguna nyata (RULE-P013). |

---

## 7. Dependency

| ID | Aturan |
|---|---|
| RULE-P060 | Menambah paket cukup dicatat dengan alasan satu kalimat di Architecture bagian 12. Paket di daftar "Tidak dibawa" (Firebase/FCM, SDK analitik atau crash pihak ketiga, library chat UI, `AccessibilityService`, foreground service, `workmanager`) tidak ditambahkan tanpa alasan tercatat. Pilih paket yang dirawat aktif; dependensi memakai batas `^` di `pubspec.yaml` dan versi dikunci di `pubspec.lock`. |

---

## 8. Pengingat dan Notifikasi

| ID | Aturan |
|---|---|
| RULE-P070 | Pengingat hanya notifikasi lokal. Daftar pengingat dibangun dari data lokal oleh fungsi murni `ReminderPlanner`; `ReminderScheduler` hanya mencocokkan dan menjadwalkan. Tidak ada jadwal pengingat yang dihitung di server. |
| RULE-P071 | Saluran notifikasi: `deadline`, `focus`, `sleep`, `event`, dan `sleep_affirmation` (tingkat penting rendah: tanpa suara, tanpa getar, tanpa heads-up). Afirmasi tengah tidur MUST memakai saluran `sleep_affirmation`. |
| RULE-P072 | Jendela penjadwalan bergulir (tugas maks. 30 hari; acara tanpa batas hari; total maks. 200 pengingat, terdekat didahulukan). `replan()` dipanggil setelah mutasi lokal, pull yang mengubah tugas atau pengaturan, pembukaan aplikasi, dan perubahan zona waktu. Keluar akun membatalkan semua pengingat. |
| RULE-P073 | Pengingat tidur dan istirahat bernada saran, tidak menghakimi, tanpa klaim kesehatan; dapat dimatikan terpisah. Dialog bentrok jam tidur muncul sekali per tugas dan tidak memblokir. |
| RULE-P074 | Izin notifikasi dan alarm tepat waktu dijelaskan sebelum diminta; penolakan ditangani dengan kartu penjelasan dan jalur pengaturan, bukan galat. |
| RULE-P075 | Timer fokus dihitung dari cap waktu mulai dan jam sistem (ADR-P07); dilarang bergantung pada penghitung di dalam proses yang bisa mati. |
| RULE-P076 | Sebelum rilis, pengingat diuji di >= 2 perangkat nyata, termasuk Oppo dan Xiaomi: muncul tepat waktu, bertahan setelah hidup ulang, dan setelah aplikasi dimatikan paksa dari daftar terbaru (hasil dicatat di `progress.md`). |

---

## 9. AI (Bagi dengan AI)

| ID | Aturan |
|---|---|
| RULE-P080 | **Porsi per hari dihitung deterministik di server**; AI hanya menyusun judul dan deskripsi. Fallback tanpa AI MUST selalu tersedia dan dapat diterapkan. |
| RULE-P081 | Hasil AI MUST berlabel "Saran AI", dapat diedit, dan **tidak pernah diterapkan otomatis**; hanya aksi "Terapkan" yang membuat tugas. |
| RULE-P082 | Hanya isian formulir yang dikirim ke AI (nama tugas, kategori, tanggal, waktu per hari, hari dilewati, catatan, dan estimasi tugas opsional, FR-P012a). Dilarang mengirim lampiran, daftar tugas lain, catatan belajar, atau data tidur. |
| RULE-P083 | Server MUST NOT menyimpan isi permintaan atau keluaran AI (ADR-P10); hanya catatan penggunaan untuk kuota. |
| RULE-P084 | Nama metode dan klaim keilmuan di antarmuka hanya setelah rujukan terverifikasi (OQ-P1); sebelum itu, teks netral tanpa klaim. |
| RULE-P085 | Pembatalan 10 detik setelah "Terapkan" MUST menghapus seluruh tugas dari rencana itu dalam satu transaksi. |

---

## 10. Definition of Done

Sebuah task selesai bila:
1. Perilaku sesuai FR yang dirujuk dan sudah dicoba manual di perangkat atau emulator (alur utama dan kasus gagal yang disebut di Task Board), termasuk mode offline bila relevan; untuk task sinkron atau pengingat, termasuk skenario ganti jaringan dan hidup ulang.
2. Tidak ada data pribadi di log (RULE-P040) dan `flutter analyze` bersih; `flutter build apk --debug` berhasil bila task menyentuh kode native, izin, atau manifest.
3. Dokumen terkait dan `progress.md` sudah diperbarui (RULE-P005).
4. Sudah di-commit dan di-push ke `main`.

Tidak ada syarat test otomatis, CI, atau staging. Task backend mengikuti Definition of Done web (termasuk uji manual alur web yang tersentuh).

---

## 11. Daftar Larangan Cepat

Jangan: menambah fitur di luar PRD, memanggil Groq atau layanan AI langsung dari aplikasi, menulis ke API langsung dari UI (lewati antrean), mencatat judul tugas, isi catatan, atau token di log, memakai FCM atau layanan latar belakang permanen, meminta izin yang tidak perlu, memakai warna atau ukuran langsung di widget, memakai merah untuk urgensi atau keterlambatan, menerapkan hasil AI tanpa "Terapkan", menyimpan isi permintaan AI di server, menampilkan streak atau perbandingan dengan pengguna lain, memasukkan keystore atau data nyata ke repo, merilis build dengan kontak dummy atau tanpa uji pengingat di perangkat nyata, meniru aplikasi atau merek pihak lain, menebak saat dokumen ambigu.

---

## Assumptions

- A-RP1: Aturan ini berlaku untuk founder sebagai pengembang tunggal; bila ada kontributor lain, berlaku sama.
- A-RP2: Folder `tool/` boleh memuat alat bantu pengembangan (mis. `mock_api.mjs`, `privacy_audit.mjs`) yang tidak ikut aplikasi, tanpa dependensi, dan tanpa data pengguna atau rahasia.
- A-RP3: `dart format` dan `flutter analyze` dijalankan manual di lokal dan tidak menjadi gerbang CI.
- A-RP4: Nomor RULE-P mengikuti pola RULE-M RelaxMate; nomor yang dilewati (P004, P042) sengaja tidak dipakai.

## Change Log

| Versi | Tanggal | Perubahan |
|---|---|---|
| 0.1 | 2026-12-06 | Draf awal: adaptasi Rules RelaxMate untuk Relaxplan (offline-first, sinkron, pengingat lokal, AI pembagi tugas); dokumen di `docs/` ikut di-commit; catatan pemeriksaan dipindah ke `progress.md`. |
| 0.3 | 2026-12-14 | RULE-P056: aturan menyelaraskan UI dengan mockup dan melaporkan selisih fitur ke founder (TASK-P083). |
| 0.4 | 2026-12-15 | RULE-P001 dan RULE-P005 merujuk `docs/Workflow.md` (prosedur sesi, Doc Sync ringan, strategi tes). Tidak ada perubahan aturan lain. |
| 0.5 | 2026-12-17 | RULE-P031: pengecualian lampiran (cache privat dan membuka berkas atas ketukan pengguna). RULE-P041: `file_picker` boleh, `image_picker` tetap dilarang. Audit dan dependency menyusul di TASK-P101. |
| 0.6 | 2026-12-17 | RULE-P031: Unduh satu berkas lampiran lewat dialog simpan sistem diizinkan (keputusan founder). Dikerjakan di TASK-P102. |
| 0.9 | 2026-12-19 | RULE-P082: estimasi tugas (FR-P012a) boleh dikirim ke AI sebagai isian formulir; keputusan founder. Lampiran, catatan belajar, dan data tidur tetap dilarang. |
| 0.10 | 2026-12-19 | RULE-P050: warna peran mengikuti tema (FR-P036). RULE-P052: pengecualian merah di Pratinjau Bagi dengan AI. |
| 0.11 | 2026-12-19 | RULE-P051: animasi memakai Flutter bawaan (`flutter_animate` opsional); tiga loop tak hingga diizinkan (OQ-P144, keputusan founder). |
| 0.14 | 2026-12-23 | RULE-P071: saluran `event`. RULE-P072: acara tanpa batas hari (TASK-P159). |
| 0.12 | 2026-12-19 | RULE-P031: pengecualian kartu rekap (bagikan atau simpan ke galeri atas ketukan pengguna; FR-P054). |
| 0.13 | 2026-12-19 | RULE-P041: pengecualian `WRITE_EXTERNAL_STORAGE` dengan `maxSdkVersion` 28 untuk simpan ke galeri (OQ-P152c). |
