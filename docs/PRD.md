# Relaxplan Mobile - PRD
Version: 0.102 | Status: Draft | Last updated: 2026-12-21
Depends on: PRD RelaxBoss (web), PRD RelaxMate Mobile, Architecture RelaxBoss (web), Rules RelaxBoss (web) | Owner: Founder (solo developer)

Label klaim: `[Verified]` = ada sumber yang dicek, `[Inference]` = kesimpulan dari konteks, `[Assumption]` = asumsi yang bisa diubah. Kedalaman: **Lite**.

Dokumen ini adalah PRD aplikasi To-Do + Pomodoro yang disebut di PRD RelaxMate Mobile ("punya PRD sendiri nanti"). Dokumen ini terpisah dari PRD RelaxBoss (web) dan PRD RelaxMate Mobile; tidak mengubah ruang lingkup keduanya (RULE-003 web). Ide di luar dokumen ini ditulis di `TODO-LATER.md`.

---

## 1. Overview

**Masalah.** Mahasiswa, terutama yang aktif di organisasi, memegang banyak tugas dengan jadwal yang berantakan. Tugas besar sering dikerjakan sekaligus di hari terakhir, lalu waktu istirahat dan tidur ikut dikorbankan. Aplikasi to-do biasa hanya menyimpan daftar; tidak membantu membagi beban dan tidak menjaga ritme istirahat. `[Inference]`

**Visi.** Relaxplan adalah aplikasi manajemen waktu dan belajar yang membantu mahasiswa **mengatur tugas dengan tenang**: tugas dicatat sekali, AI membagi tugas besar menjadi cicilan harian, pengingat muncul langsung di HP, dan jeda serta tidur ikut dijaga tanpa menghakimi.

**Pitch satu kalimat.** Aplikasi to-do untuk mahasiswa dengan AI pembagi tugas per hari, pengingat yang langsung muncul di HP, timer fokus, dan pengingat istirahat yang hangat.

**Tagline.** "Atur tugas, tetap tenang."

**Konteks.** Bagian dari ekosistem RelaxBoss: RelaxBoss (web, pusat), RelaxMate (chatbot pendamping), Relaxplan (to-do dan manajemen waktu). Memakai **backend Laravel RelaxBoss yang sama dan akun yang sama**. Dibangun oleh satu developer dengan Flutter. Desain visual memakai token yang sama dengan RelaxBoss dan RelaxMate. Layar sudah dirancang di Stitch (Onboarding, Beranda, Bagi dengan AI, Jadwal, Fokus, Catatan, Pengaturan, Eisenhower dan Kanban, Statistik, Akun, Pencarian, kondisi khusus) dan menjadi acuan visual, bukan spesifikasi akhir (Design bagian 2).

---

## 2. Goals, Non-goals, Metrik

**Goals**
- G1: Pengguna dapat mencatat dan mengatur tugas dengan cepat, bahkan tanpa internet.
- G2: Tugas besar dapat dibagi menjadi cicilan harian dengan satu alur (input, pratinjau, edit, **Terapkan**).
- G3: Pengingat tugas dan istirahat muncul langsung di HP tanpa server push.
- G4: Nada aplikasi hangat dan tidak menghakimi; tidak ada tekanan, streak, atau perbandingan dengan orang lain.
- G5: Satu akun untuk RelaxBoss, RelaxMate, dan Relaxplan.
- G6: Layak dipamerkan sebagai portofolio dan lolos kebijakan toko.

**Non-goals (rilis ini)**
- Tidak ada kolaborasi tugas kelompok, berbagi tugas, atau komentar.
- Tidak ada sinkron Google Calendar, widget layar HP, atau mode gelap.
- Tidak ada push notification dari server (Firebase/FCM); pengingat memakai notifikasi lokal.
- Tidak ada login Google, pembayaran, atau tab komunitas.
- Tidak ada chat AI di dalam Relaxplan. Menanam chat berarti Crisis Response harus berlaku juga di sini, jadi tidak dibangun.
- Tidak ada diagnosis atau klaim medis. Pengingat tidur adalah saran gaya hidup, bukan layanan kesehatan.
- Tidak ada streaming, WebSocket, atau antrean di server (RULE-034 web).

**Metrik** (target `[Assumption]`, sesuaikan setelah ada baseline)

| ID | Metrik | Target |
|---|---|---|
| M-P1 | Aktivasi: akun baru membuat >= 1 tugas pada hari pertama | >= 60% |
| M-P2 | Adopsi AI: pengguna aktif dalam 14 hari menekan "Terapkan" >= 1 kali | >= 30% |
| M-P3 | Retensi: pengguna aktif di >= 3 hari berbeda dalam 7 hari | >= 35% |
| M-P4 | Keandalan pengingat: pengingat terjadwal yang muncul dalam 2 menit dari waktunya, pada perangkat uji (termasuk Oppo dan Xiaomi) | >= 95% |
| M-P5 | Sinkron: mutasi yang berhasil terkirim tanpa intervensi pengguna | >= 99% |
| M-P6 | Stabilitas: sesi bebas crash | >= 99% |
| M-P7 | Kecepatan: pembagian tugas oleh AI (p95) | <= 10 detik (batas keras 20 detik) |

---

## 3. Pengguna dan Platform

| Persona | Konteks | Kebutuhan utama |
|---|---|---|
| Mahasiswa aktif organisasi | Dominan HP; jadwal kuliah, rapat, dan tugas bercampur; sering larut malam | Melihat semua tugas di satu tempat, dibantu membagi beban, diingatkan tepat waktu, dan tidak merasa dihakimi |
| Admin (founder) | Tetap lewat web | Tidak ada tampilan isi tugas atau catatan pengguna; monitoring hanya agregat tanpa identitas |

**Platform.** Flutter, **Android dulu** (iOS menyusul). Prioritas dari awal: aplikasi HP, bukan web. Web jarang dibuka, sehingga tidak ada versi web Relaxplan di rilis ini. `[Assumption]` (keputusan format "mobile murni atau PWA" dari rangkuman awal: mobile murni, mengikuti RelaxMate).

---

## 4. Karakter dan Pengalaman

- **Nada:** hangat, afirmatif, "kamu", tidak menggurui. Contoh: "Kamu sudah melakukan yang terbaik hari ini." dan "Kamu berharga."
- **Tidak menghakimi:** tugas terlambat tidak pernah merah; teksnya mengajak mengatur ulang ("Geser jadwal?"). Hari yang kurang ideal (tidur kurang, tugas belum selesai) tidak ditandai sebagai kegagalan. Tidak ada streak yang putus dan tidak ada perbandingan dengan pengguna lain.
- **Mengingatkan, bukan memblokir:** pengingat tidur, jeda Pomodoro, dan dialog bentrok jam tidur selalu bisa diabaikan; pengguna yang memutuskan.
- **Hadiah kecil:** centang tugas, progres harian, dan rekap mingguan memberi rasa puas yang tenang, tanpa konfeti dan tanpa gerak berlebihan.
- **Batas:** tidak mengaku punya perasaan, tidak mengklaim efek kesehatan, tidak memakai kalimat yang menimbulkan rasa bersalah.

---

## 5. Scope dan Fase (MoSCoW)

| Fase | Isi | Prioritas |
|---|---|---|
| **1 - MVP** | Akun dan consent AI; onboarding dan penyiapan; to-do (tambah, ubah, hapus, prioritas, kategori bawaan, subtugas, tenggat, estimasi); Beranda dengan progres harian; pengingat deadline lokal; **sinkron offline-first**; **Bagi dengan AI + Terapkan**; Pengaturan dasar; hapus akun | Must |
| **2 - Waktu dan istirahat** | Jadwal (minggu, bulan, timeline, deteksi bentrok); Pomodoro dengan jeda pengingat; pengingat tidur dan dialog bentrok jam tidur; kotak Notifikasi; pencarian | Must (rilis berikutnya) |
| **3 - Belajar dan ringkasan** | Catatan belajar per tanggal dan tracker; lampiran file; statistik mingguan dan rekap; kategori kustom | Should |
| **4 - Tampilan lain** | Tampilan Eisenhower (termasuk penilaian Penting dan Mendesak) dan Kanban | Could (dikerjakan sebelum rilis, keputusan founder 2026-12-19) |
| **5 - Pengingat acara dan pengulangan** | Pengingat acara (tabel sendiri, sinkron) dan pengulangan untuk acara dan tugas (FR-P055, FR-P056) | Should (dikerjakan sebelum rilis, keputusan founder 2026-12-21) |
| **Won't** | Lihat Non-goals | - |

`[Assumption]` urutan fase mengikuti prioritas rangkuman awal: tinggi = to-do, skala prioritas, AI pembagi tugas, notifikasi HP; sedang = Pomodoro, pengingat tidur, lampiran; pelengkap = catatan belajar. Jadwal dengan deteksi bentrok masuk Fase 2 karena butuh jam pada tugas dan jam tidur. Pada Fase 1, pembagian AI membuat tugas per **hari** (tanpa jam), dengan estimasi menit.

---

## 6. User Stories

| ID | Cerita | Acceptance Criteria |
|---|---|---|
| US-P01 | Sebagai pengguna, saya masuk dengan akun RelaxBoss yang sama. | **Given** akun terverifikasi **When** masuk **Then** saya sampai di Beranda; data RelaxMate saya tidak terpengaruh. |
| US-P02 | Sebagai pengguna, saya menambah tugas dengan cepat. | **When** saya mengisi nama, kategori, prioritas, dan tenggat lalu menyimpan **Then** tugas muncul di Beranda seketika (tanpa menunggu server) dan tersinkron nanti. |
| US-P03 | Sebagai pengguna, saya melihat tugas hari ini dan progresnya. | **Given** ada tugas bertenggat hari ini **Then** Beranda menampilkan jumlah selesai, persentase, dan daftar dalam tab Belum, Dikerjakan, Selesai. |
| US-P04 | Sebagai pengguna, saya diingatkan sebelum tenggat tanpa membuka aplikasi. | **Given** tugas bertenggat dan izin notifikasi aktif **When** waktu pengingat tiba, termasuk saat offline **Then** notifikasi muncul di HP. |
| US-P05 | Sebagai pengguna, saya meminta AI membagi tugas besar per hari. | **When** saya mengisi tugas dan rentang waktu **Then** saya melihat pratinjau per hari yang bisa saya ubah, lalu **Terapkan** memasukkan semuanya ke daftar sekaligus. |
| US-P06 | Sebagai pengguna, saya tetap bisa menjadwalkan saat AI gagal. | **Given** AI tidak tersedia **Then** pesan ramah tampil, input saya tetap tersimpan, dan saya bisa menerapkan pembagian tanpa deskripsi AI atau mengaturnya sendiri. |
| US-P07 | Sebagai pengguna, saya memakai aplikasi tanpa internet. | **Given** offline **When** saya menambah, mengubah, atau menyelesaikan tugas **Then** perubahan tersimpan dan tersinkron otomatis saat online. |
| US-P08 | Sebagai pengguna, saya menghapus akun dari aplikasi. | **When** konfirmasi kata sandi **Then** seluruh data pribadi terhapus (FR-019 web); dialog menyebut bahwa akun dipakai juga di RelaxBoss dan RelaxMate. |
| US-P09 | Sebagai pengguna, saya fokus dengan timer lalu beristirahat. | **When** sesi fokus selesai **Then** notifikasi muncul dan jeda menawarkan minum, peregangan, atau istirahat mata tanpa mewajibkan apa pun. (Fase 2) |
| US-P10 | Sebagai pengguna, saya diingatkan tidur dengan lembut. | **Given** jam tidur diatur **When** jam tiba **Then** saya menerima pengingat; di titik tengah tidur pengingat afirmasi dikirim tanpa suara. (Fase 2) |
| US-P11 | Sebagai pengguna, saya mencatat apa yang saya pelajari dan menghubungkannya ke tugas. | **When** saya menyimpan catatan **Then** muncul di daftar per tanggal dan tertaut ke tugasnya. (Fase 3) |

---

## 7. Functional Requirements

**Akun dan consent**

| ID | Requirement | Prioritas |
|---|---|---|
| FR-P001 | Pengguna MUST dapat mendaftar, verifikasi email, masuk, keluar, dan reset sandi dengan aturan yang sama seperti RelaxMate (API-M001 s.d. M005); akun sama dengan web dan RelaxMate. Tanpa login Google. | Must |
| FR-P002 | Sebelum fitur AI pertama (Bagi dengan AI), pengguna MUST menyetujui consent AI yang menyebut bahwa judul, kategori, tanggal, dan catatan tugas yang diisi diproses penyedia AI. Teks dan versinya dari server. Consent Relaxplan **terpisah** dari consent RelaxMate (OQ-P2, diputuskan 2026-12-10) dan **tanpa pilihan pelatihan data** (OQ-P13, diputuskan 2026-12-11). | Must |
| FR-P003 | Pengguna MUST dapat menghapus akun dari aplikasi dengan konfirmasi kata sandi (API-M017); tautan Kebijakan Privasi dan Ketentuan MUST tersedia. | Must |

**Tugas**

| ID | Requirement | Prioritas |
|---|---|---|
| FR-P004 | Pengguna MUST dapat membuat, mengubah, menyelesaikan, dan menghapus tugas: nama (maks. 120), deskripsi opsional (maks. 2.000), kategori, prioritas (Tinggi, Sedang, Rendah), tenggat tanggal dan jam opsional, estimasi menit opsional, status (Belum, Dikerjakan, Selesai). Semua bekerja offline. | Must |
| FR-P004a | Sheet Catatan tugas SHOULD menampilkan hitungan karakter (maks. 2.000, teks biasa tanpa format) dan dapat menghubungkan beberapa catatan belajar ke tugas. Satu catatan hanya milik satu tugas; memindahkan dari tugas lain perlu konfirmasi. | Should |
| FR-P005 | Tugas MUST dapat memiliki subtugas (checklist, maks. 20); kemajuan subtugas tampil di kartu. | Should |
| FR-P006 | Aplikasi MUST menyediakan empat kategori bawaan: Kuliah, Organisasi, Pribadi, Istirahat dan Kesehatan. Kategori selalu tampil dengan ikon dan teks, tidak hanya warna. | Must |
| FR-P007 | Beranda MUST menampilkan sapaan, progres harian (selesai/total dan persentase), kartu "Sedang dikerjakan", pintasan kategori, daftar tugas hari ini dalam tab status, dan kartu ajakan "Bagi dengan AI". | Must |
| FR-P008 | Tugas selesai MUST dilipat ke grup "Selesai"; menyelesaikan tugas menampilkan konfirmasi hangat dengan "Batalkan". Tugas terlambat MUST ditandai dengan teks dan ikon (bukan merah) serta tautan "Geser jadwal?". | Should |
| FR-P009 | Definisi "hari" tampilan (Hari ini, progres harian) MUST mengikuti jam awal hari yang dapat diatur (bawaan 04.00, `[Assumption]` sama dengan RelaxMate); tenggat disimpan sebagai tanggal dan jam lokal mengambang (ADR-P05). | Must |

**Pengingat**

| ID | Requirement | Prioritas |
|---|---|---|
| FR-P010 | Aplikasi MUST menjadwalkan pengingat tenggat bertingkat sebagai **notifikasi lokal** (bawaan: 1 hari sebelum, 1 jam sebelum, dan saat tenggat; dapat diatur), tetap muncul saat offline dan setelah HP dihidupkan ulang, dan dijadwalkan ulang saat tugas berubah atau tersinkron. | Must |
| FR-P011 | Aplikasi MUST menjelaskan izin yang dibutuhkan (notifikasi; alarm tepat waktu) sebelum memintanya, dan menampilkan panduan ramah bila izin ditolak atau penghemat baterai perangkat menunda pengingat. Pengguna dapat menyembunyikan judul tugas di notifikasi; judul diganti teks netral (OQ-P11, OQ-P30). | Must |

**Bagi dengan AI**

| ID | Requirement | Prioritas |
|---|---|---|
| FR-P012 | Pengguna MUST dapat mengisi: nama tugas, kategori, tanggal mulai, deadline, waktu per hari (menit), hari yang dilewati, jam belajar favorit opsional (Pagi, Siang, Sore, Malam), dan catatan opsional. Validasi di server: rentang maks. 31 hari (`[Assumption]`), deadline tidak di masa lalu, catatan maks. 500 karakter. | Must |
| FR-P012a | Formulir Bagi dengan AI SHOULD menerima **estimasi tugas** opsional (menit total, 1 sampai 1440, sama dengan sheet Estimasi). (1) Bila dibuka dari formulir tugas yang punya estimasi, waktu per hari terisi dengan estimasi dibagi jumlah hari tersedia, dibulatkan ke atas ke kelipatan 5 menit dan dibatasi 15 sampai 720, dan dihitung ulang saat tanggal mulai, tenggat, atau hari dilewati berubah, selama pengguna belum mengubah kolom itu sendiri; setelah diubah manual, nilainya tidak pernah ditimpa. (2) Server MUST membandingkan estimasi dengan total menit hasil pembagian dan, bila total lebih kecil, mengembalikan kekurangannya sebagai peringatan; peringatan tidak menolak permintaan (RULE-P023 hanya untuk validasi bentuk). (3) Estimasi juga diteruskan ke AI hanya sebagai konteks judul dan deskripsi. Pembagian menit dan jam tetap dihitung server dari waktu per hari (FR-P013); AI tidak menghitung. | Should |
| FR-P013 | Server MUST menghitung **porsi per hari secara deterministik** (persentase dan menit, memperhatikan hari yang dilewati) dan, bila jam belajar favorit dipilih, jam mulai dan selesai tiap bagian (jam yang sama setiap hari; jendela tiap periode di Architecture web; blok yang tidak muat digeser lebih awal), dan memakai AI hanya untuk menyusun judul dan deskripsi tiap bagian (AI tidak menghitung jam). Bila AI gagal atau melewati 20 detik, server tetap mengembalikan pembagian dengan judul "Bagian n dari N" dan menandai `ai_text=false` (US-P06). | Must |
| FR-P014 | Pratinjau MUST dapat diedit sebelum diterapkan: ubah porsi, pindah hari, hapus hari; total tetap 100% dan divalidasi di klien. AI selalu berlabel "Saran AI". | Must |
| FR-P015 | **Terapkan** MUST membuat seluruh tugas hasil pembagian dalam satu operasi lokal (semua atau tidak sama sekali) dengan `plan_id`, lalu menyinkronkannya; "Batalkan" dalam 10 detik MUST menghapus semua tugas dari rencana itu. | Must |
| FR-P016 | Batas beban AI MUST diatur server: permintaan per hari per pengguna (10, OQ-P3; satuannya permintaan pembagian, bukan pesan chat), 3 per menit, timeout 20 detik; kelebihan ditolak dengan pesan ramah dan sisa kuota tampil. Server tidak menyimpan isi permintaan. | Must |
| FR-P017 | Teks metode pembagian di antarmuka MUST hanya menyebut metode dan klaim yang terverifikasi dengan rujukan (OQ-P1). Diputuskan 2026-12-10: metode adalah bagi rata per hari kerja tanpa nama teori; antarmuka hanya menjelaskan cara kerjanya dengan kata netral dan tidak memuat klaim ilmiah, efek kesehatan, atau nilai. | Must |
| FR-P018 | Teks tugas, catatan, dan estimasi (FR-P012a) yang dikirim ke AI MUST dibatasi pada isian formulir; tidak ada lampiran, kontak, atau data lain. Teks tidak melewati `CrisisDetector` (OQ-P5 diputuskan tidak, 2026-12-12). | Must |

**Sinkron**

| ID | Requirement | Prioritas |
|---|---|---|
| FR-P019 | Aplikasi MUST bersifat **offline-first**: data tugas, subtugas, kategori, dan pengaturan tersimpan di basis data lokal; semua perubahan masuk antrean mutasi dan disinkron otomatis saat online, saat aplikasi dibuka, dan setelah setiap perubahan. Konflik diselesaikan "penulis terakhir menang" per baris (ADR-P03). Status sinkron tampil halus (mis. "Tersimpan", "Menunggu sinkron"). | Must |
| FR-P020 | Pada perangkat baru atau setelah masuk ulang, aplikasi MUST menarik seluruh data akun dari server. Keluar akun MUST menghapus basis data lokal, antrean, dan semua pengingat terjadwal. | Must |

**Jadwal dan waktu (Fase 2)**

| ID | Requirement | Prioritas |
|---|---|---|
| FR-P021 | Jadwal MUST menampilkan minggu (strip tanggal dan timeline) dan bulan; blok memakai warna kategori dengan ikon dan teks; tugas hasil AI berlabel "Dari AI". | Must |
| FR-P022 | Aplikasi MUST mendeteksi dan menandai blok yang bertumpuk ("Bentrok") dengan tautan "Atur ulang", dan blok yang melewati jam tidur, tanpa warna merah dan tanpa memblokir. Deteksi berjalan di klien. | Must |
| FR-P023 | Pomodoro MUST menyediakan timer fokus dan jeda (bawaan 25, 5, dan 15 menit; 4 sesi per siklus; dapat diatur), mengikat sesi ke tugas opsional, menghitung waktu dari cap waktu mulai, dan memberi notifikasi lokal saat sesi berakhir. Tidak memblokir progres pengguna. | Must |
| FR-P023a | Sheet Estimasi tugas SHOULD menampilkan perkiraan sesi Pomodoro: estimasi menit dibagi lama fokus di Pengaturan, dibulatkan ke atas, tanpa menghitung jeda; disembunyikan bila estimasi kosong. | Should |
| FR-P024 | Jeda MUST dapat menampilkan pengingat opsional (minum air, peregangan, istirahatkan mata) yang hanya mengingatkan dan bisa dilewati. | Must |
| FR-P025 | Pengingat tidur MUST mengirim notifikasi pada jam tidur dan notifikasi afirmasi **tanpa suara** di titik tengah tidur (jam tidur + setengah target tidur), dapat dimatikan terpisah. Jam tidur bawaan 21.00 dan target 8 jam (`[Assumption]`). | Must |
| FR-P026 | Saat tugas dijadwalkan melewati jam tidur, aplikasi MUST menawarkan pilihan (geser ke pagi, pindah ke slot lain, tetap) sebagai saran; keputusan tetap di pengguna dan dialog tampil sekali per tugas. | Must |
| FR-P027 | Kotak Notifikasi MUST menampilkan riwayat pengingat lokal 30 hari terakhir (disimpan di perangkat, tidak disinkron) dengan aksi Tunda dan Hapus. Pencarian MUST mencakup tugas dan (Fase 3) catatan serta nama lampiran. | Should |

**Pengingat acara dan pengulangan (dikerjakan sebelum rilis; keputusan founder 2026-12-21)**

| ID | Requirement | Prioritas |
|---|---|---|
| FR-P055 | Pengguna MAY membuat **pengingat acara** (rapat, kuliah, janji, atau acara apa pun) dengan judul, tanggal, jam (atau seharian), catatan opsional, dan selisih pengingat. Pengingat muncul sebagai notifikasi lokal, tetap muncul saat offline dan setelah HP dihidupkan ulang, dan memakai jatah jendela alarm yang sama dengan pengingat tugas (Architecture 6.3). Disimpan di tabel sendiri (Schema ENT-P13) dan **disinkron ke server** seperti tugas (offline-first). Dicatat di Kotak Notifikasi sebagai jenis baru (FR-P027). Pengingat acara **bukan tugas**: tidak punya status selesai dan tidak masuk progres harian, statistik, Eisenhower, Kanban, atau Bagi dengan AI. Belum tampil di timeline Jadwal; tampilannya menyusul dari mockup founder (fungsinya dibangun dulu). Keputusan founder 2026-12-21; ADR-P19. | Should |
| FR-P056 | Pengingat acara dan tugas MAY berulang: harian, mingguan (dengan pilihan hari), bulanan, atau tahunan, dengan akhir (tanpa akhir, tanggal, atau jumlah kali). Pengulangan disimpan sebagai **aturan**, bukan salinan, dan dihitung dari tanggal awal. Bulanan pada tanggal 29 s.d. 31 jatuh pada hari terakhir bulan yang lebih pendek; tahunan 29 Februari jatuh pada 28 Februari di tahun biasa. Ubah dan hapus: "semua kemunculan" dan "kemunculan ini dan seterusnya"; "hanya yang ini" ditunda (TL-P45). Tugas berulang: kemunculan berikutnya dibuat saat tugas diselesaikan. Dibangun setelah spike TASK-P157 dan mengikuti hasilnya; harian dan mingguan lebih dulu. Tampilan pengulangan menyusul dari mockup (fungsinya dulu). ADR-P20 `[Assumption]`. | Should |

**Belajar dan ringkasan (Fase 3)**

| ID | Requirement | Prioritas |
|---|---|---|
| FR-P030 | Catatan belajar MUST dapat dibuat per tanggal dengan topik, isi, kategori, tautan tugas, dan lampiran opsional; daftar dikelompokkan per tanggal. Isian "Seberapa paham kamu hari ini?" bersifat opsional, hanya untuk refleksi diri, dan tidak dinilai. Catatan dapat disematkan. | Should |
| FR-P031 | Tracker belajar MUST menampilkan hari belajar dalam minggu berjalan, jumlah catatan, waktu fokus, dan progres per tugas, tanpa streak dan tanpa tanda untuk hari terlewat. | Should |
| FR-P032 | Lampiran MUST dibatasi (foto, PDF, Excel xlsx, atau Word docx; maks. 5 MB; maks. 3 berkas per tugas atau catatan; kuota total 50 MB per pengguna; bila penuh, pengguna menyimpan tautan http atau https dengan deskripsi; OQ-P8, OQ-P81), disimpan privat di server, dan hanya dapat diakses pemiliknya. | Should |
| FR-P033 | Statistik mingguan (tugas selesai, waktu fokus, rata-rata tidur) dan rekap akhir minggu MUST dihitung di klien dari data lokal, dengan nada apresiasi; perbandingan hanya dengan minggu lalu milik pengguna sendiri; hari yang belum lewat tampil kosong, bukan nol. | Should |
| FR-P034 | Pengguna MUST dapat menambah, mengubah, mengurutkan, dan menghapus kategori kustom (warna dari token, ikon dari set tetap). Kategori bawaan tidak dapat dihapus. | Could |
| FR-P035 | Pengguna MUST dapat mencatat tidurnya secara manual (tanggal bangun, jam tidur, jam bangun; satu catatan per tanggal, dapat diubah dan dihapus). Catatan disimpan di perangkat dan disinkron ke server milik pengguna sendiri; tidak dikirim ke AI. Rata-rata tidur, grafik, dan kebiasaan di Statistik dan Rekap dihitung dari catatan ini (FR-P033); tanpa catatan, tampil "–", bukan nol. Tanpa streak, tanpa tanda untuk malam yang tidak dicatat, tanpa perbandingan dengan orang lain (RULE-P046). | Should |
| FR-P036 | Pengguna MUST dapat memilih satu dari enam tema warna (Lavender bawaan, Ungu, Mawar, Mint, Langit, Persik) di Pengaturan > Tema. Halaman menampilkan kartu pratinjau yang berubah mengikuti pilihan; tema baru berlaku ke seluruh aplikasi hanya setelah "Terapkan tema". Pilihan disimpan di server dan disinkron (`theme`, bawaan `lavender`). Tema hanya mengganti peran warna (primary, soft, tint, ink, inkSecondary, inkMuted, hairline); warna status, titik kategori, bendera prioritas, dan pastel kotak ikon tetap sama di semua tema. Kontras tiap tema mengikuti Design bagian 2 (Tema warna). | Should |

**Tampilan lain dan tautan (Fase 4 dan seterusnya)**

| ID | Requirement | Prioritas |
|---|---|---|
| FR-P040 | Tampilan Eisenhower MUST menampilkan satu kuadran per halaman dengan mini-map. Empat kuadran: Kerjakan sekarang (penting, mendesak), Jadwalkan (penting, tidak mendesak), Delegasikan atau singkat (tidak penting, mendesak), Kurangi (tidak penting, tidak mendesak). Tugas yang belum dinilai ditempatkan dengan aturan turunan: penting = prioritas bukan Rendah, mendesak = tenggat paling lambat besok; tanpa migrasi massal dan tanpa penanda tambahan. | Could |
| FR-P040a | Pengguna memilih **satu** cara menilai prioritas di Pengaturan: `level` (Tinggi, Sedang, Rendah) atau `matrix` (dua pertanyaan Penting dan Mendesak); pilihan disimpan dan disinkron (`priority_method`). Pada cara `matrix`, formulir tugas menyimpan penilaian (`is_important`, `is_urgent`, kosong = belum dinilai) dan prioritas level diturunkan otomatis dari kuadran saat penilaian disimpan atau tugas dipindah kuadran (Kerjakan sekarang = Tinggi, Jadwalkan dan Delegasikan atau singkat = Sedang, Kurangi = Rendah); tidak dihitung ulang saat tenggat berubah. Mengubah cara tidak menghapus penilaian maupun mengubah prioritas yang sudah ada. Memilih Eisenhower di Pilih tampilan saat cara = `level` membuka Cara menilai prioritas lebih dulu. | Could |
| FR-P040b | Pengguna MUST dapat memindahkan tugas antar kuadran dengan seret dan lewat sheet "Pindahkan tugas" sebagai alternatif; memindah mengubah penilaian (dan prioritas turunan), bukan tenggat. "Hari berat?" (TL-P03), tombol "Bagi dengan AI" di layar Eisenhower, dan kontrol empat tab bukan bagian FR ini. | Could |
| FR-P041 | Tampilan Kanban MUST menampilkan satu kolom per halaman dengan tiga kolom sesuai status tugas (Belum, Dikerjakan, Selesai), menyediakan seret kartu antar kolom dan sheet "Pindahkan tugas" sebagai alternatif. Pindah ke Selesai mengisi `completed_at`; kembali ke kolom lain mengosongkannya (aturan Schema ENT-P03). Batas jumlah kolom Dikerjakan (3) hanya saran. Avatar kolaborator tidak dibangun (TL-P07). | Could |

**Lintas fitur**

| ID | Requirement | Prioritas |
|---|---|---|
| FR-P050 | Layar yang menyentuh tidur dan istirahat MUST memuat catatan "saran gaya hidup, bukan layanan medis", dan aplikasi MUST menyediakan akses ke Kontak bantuan (API-M011, tersimpan di perangkat) dari Pengaturan. | Must |
| FR-P051 | Pengaturan MUST mencakup profil, notifikasi, jam tidur dan istirahat, Pomodoro, tampilan awal, cara menilai prioritas, kategori, bantuan, tentang, keluar, dan hapus akun. | Must |
| FR-P052 | Aplikasi MUST memeriksa versi minimum dari `GET /config` (API-M007) dengan pola gagal-terbuka dan menampilkan layar "Perbarui aplikasi" bila perlu. | Must |
| FR-P053 | Selama timer Fokus (sesi fokus atau istirahat) berjalan dan layar Fokus terbuka, layar perangkat MUST tetap menyala; dilepas begitu sesi berhenti atau layar ditutup. Kegagalan mengaktifkannya tidak boleh mengganggu timer (OQ-P145 diputuskan founder). | Should |
| FR-P054 | Pengguna MAY membagikan kartu rekap mingguan sebagai gambar (bagikan lewat sheet sistem atau simpan ke galeri). Secara bawaan kartu hanya memuat data umum. Tiga switch (Nama tugas, Data tidur, Namaku) MUST OFF setiap kali layar Bagikan dibuka dan tidak diingat antar sesi; pratinjau MUST sama dengan gambar yang dibagikan; gambar dibuat di perangkat (OQ-P151b diputuskan founder). | Could |

---

## 8. Non-Functional Requirements

| ID | Requirement |
|---|---|
| NFR-P01 | **Privasi:** RULE-040 s.d. RULE-049 web dan Rules RelaxMate berlaku. Judul tugas, deskripsi, catatan, dan data tidur adalah data pribadi: tidak dicatat di log, tidak dikirim ke analitik (tidak ada SDK analitik atau crash pihak ketiga), tidak ikut cadangan (`allowBackup=false`), dan tidak tampil ke admin. Basis data lokal hanya di penyimpanan privat aplikasi; enkripsi basis data: OQ-P4. |
| NFR-P02 | **Keamanan:** TLS saja; token Sanctum di penyimpanan aman perangkat; dapat dicabut (logout, hapus akun, nonaktif oleh admin); rate limit di server untuk sinkron dan AI. |
| NFR-P03 | **Aksesibilitas:** TalkBack (label, urutan fokus), target sentuh >= 48dp, teks utuh pada skala 200%, hormati pengurangan gerak, makna tidak bergantung pada warna. Grafik punya padanan teks. |
| NFR-P04 | **Performa:** cold start <= 3 detik dan daftar 500 tugas tetap lancar `[Assumption]`; ukuran unduhan <= 40 MB `[Assumption]`. |
| NFR-P05 | **Offline:** semua fitur inti (tugas, pengingat, Pomodoro, tidur, catatan, statistik) bekerja tanpa internet. Hanya masuk atau daftar, consent, AI, sinkron, dan unggah lampiran yang butuh internet. |
| NFR-P06 | **Keandalan pengingat:** terjadwal dalam jendela bergulir (ADR-P06), tahan hidup ulang, dan diuji di >= 2 merek yang agresif menghemat baterai (Oppo, Xiaomi) sebelum rilis. |
| NFR-P07 | **Baterai:** tanpa layanan latar belakang permanen; tanpa polling; sinkron hanya saat aplikasi aktif. |
| NFR-P08 | **Kebijakan toko:** memenuhi kebijakan aplikasi, konten AI, penghapusan akun, formulir keamanan data, serta izin notifikasi dan alarm tepat waktu. Detail dicek saat persiapan rilis `[Assumption]`. |

---

## 9. Tech Stack (usulan)

| Lapisan | Pilihan | Catatan |
|---|---|---|
| Framework | Flutter (Dart), Android dulu | Sama dengan RelaxMate |
| Navigasi dan state | `go_router`, Riverpod | Sama dengan RelaxMate |
| Jaringan | `dio` | Hanya ke API Laravel sendiri |
| Basis data lokal | Drift (SQLite) | Offline-first; ADR-P01 |
| Notifikasi | `flutter_local_notifications` + `timezone` | Tanpa FCM; ADR-P06 |
| Token | `flutter_secure_storage` | Seperti RelaxMate |
| Backend | Laravel RelaxBoss yang sama, `/api/v1/relaxplan/*` | Controller tipis di atas Action/Service (RULE-022 web); Sanctum |
| AI | Lewat `ChatCompletionClient` server; prompt milik founder | Aplikasi tidak memegang API key; server memakai kumpulan kunci khusus `GROQ_KEYS_TODO`; kuota 10 permintaan pembagian per pengguna per hari |

Rincian dan alasan per paket di Architecture bagian 12.

---

## 10. Prasyarat

- Aplikasi RelaxMate dan backend sudah berjalan dan stabil `[Verified: progress RelaxMate, MM1 selesai]`.
- OQ-P1 (metode pembagian: bagi rata, tanpa klaim) dan OQ-P2 (consent AI terpisah) sudah diputuskan 2026-12-10. OQ-P6 (zona waktu) sudah ditutup: mengambang.
- Nama "Relaxplan" sudah dicek founder di Play Store, domain, dan media sosial (TASK-P002, tidak ada yang sama); pemeriksaan akhir di Play Console saat TASK-P062.
- Prompt pembagi tugas disusun founder (RULE-036 web) dan tidak dimuat di aplikasi.
- Aturan kerja mobile (Rules ini) dan Doc Sync berlaku.

---

## 11. Risiko

| ID | Risiko | Mitigasi |
|---|---|---|
| R-P1 | Pengingat tertunda atau dibunuh oleh penghemat baterai OEM dan izin alarm tepat waktu | Panduan ramah di aplikasi, jendela penjadwalan bergulir, uji di Oppo dan Xiaomi, jalur izin dijelaskan sebelum diminta |
| R-P2 | Konflik sinkron menimpa perubahan (dua perangkat, penulis terakhir menang) | Mutasi idempoten, tombstone, satu perangkat utama diasumsikan; konflik langka dicatat sebagai risiko yang diterima (ADR-P03) |
| R-P3 | Kuota AI (Groq) cepat habis | Porsi dihitung deterministik di server, AI hanya untuk teks; batas harian di config; fallback tanpa AI |
| R-P4 | Klaim "berdasarkan teori manajemen waktu" tanpa rujukan | FR-P017 dan OQ-P1; tidak ada klaim publik sebelum terverifikasi (RULE-049 web) |
| R-P5 | Pengingat tidur dan afirmasi dianggap klaim kesehatan | Disclaimer, nada saran, tanpa diagnosis, akses Kontak bantuan |
| R-P6 | Dua aplikasi (RelaxMate dan Relaxplan) satu akun saling mencabut token | Nama dan kemampuan token berbeda per aplikasi (ADR-P02) |
| R-P7 | Ruang lingkup terlalu besar untuk satu developer (layar yang dirancang jauh lebih banyak dari MVP) | Fase 1 sengaja sempit; ide baru ke `TODO-LATER.md`; satu task pada satu waktu (RULE-P002) |
| R-P8 | Perubahan skema lokal merusak data pengguna saat pembaruan | Migrasi Drift bernomor, diuji manual dari versi sebelumnya sebelum rilis |
| R-P9 | Lampiran membebani hosting bersama | Batas ukuran dan jumlah, penyimpanan privat, ditunda ke Fase 3 (OQ-P8) |
| R-P10 | Basis data lokal tidak terenkripsi memuat data pribadi | Penyimpanan privat aplikasi, tanpa cadangan, keputusan enkripsi sebelum Fase 3 (OQ-P4) |

---

## Assumptions

- A-P1: Flutter dan Android dulu; iOS menyusul. Tidak ada versi web Relaxplan.
- A-P2: Satu akun bersama dengan RelaxBoss dan RelaxMate; tanpa login Google (sama dengan RelaxMate).
- A-P3: Pengingat memakai notifikasi lokal tanpa FCM; sinkron hanya saat aplikasi aktif.
- A-P4: Statistik dihitung di klien dari data lokal.
- A-P5: Pada Fase 1, pembagian AI menghasilkan tugas per hari, tanpa jam.
- A-P6: Jam awal hari bawaan 04.00 (sama dengan RelaxMate).
- A-P7: Pengguna memilih satu cara menilai prioritas (level biasa atau Eisenhower) di Pengaturan.
- A-P8: Tombol "Lanjutkan dengan Google" dan layar chat dalam mockup Stitch tidak dibangun.

## Open Questions

| ID | Pertanyaan | Dampak | Status |
|---|---|---|---|
| OQ-P1 | Teori atau metode pembagian tugas yang dipakai (mis. time blocking, spaced distribution) dan rujukannya | Aturan porsi di server, teks UI, klaim toko | **Diputuskan 2026-12-10:** bagi rata per hari kerja (`even_spread`), deterministik di server, tanpa nama teori dan tanpa klaim; time blocking dan spaced distribution ditunda (TL-P30) |
| OQ-P2 | Consent AI: dipakai bersama dengan RelaxMate (teks diperluas, versi naik) atau terpisah untuk Relaxplan | Alur consent, pengguna RelaxMate diminta menyetujui ulang | **Diputuskan 2026-12-10:** consent terpisah untuk Relaxplan (teks, versi, dan catatan persetujuan sendiri); pengguna RelaxMate tidak diminta menyetujui ulang |
| OQ-P3 | Kuota harian AI pembagi tugas dan apakah terpisah dari kuota chat RelaxMate | Config server | **Diputuskan 2026-12-06:** 10 permintaan per pengguna per hari, terpisah dari kuota chat; kunci Groq dari `GROQ_KEYS_TODO` (ADR-P14) |
| OQ-P4 | Apakah basis data lokal dienkripsi (SQLCipher) | Dependensi, performa, ukuran | Diputuskan 2026-12-14: tidak dienkripsi; teks Privasi tidak mengklaim enkripsi |
| OQ-P5 | Apakah teks tugas dan catatan yang dikirim ke AI melewati `CrisisDetector` server | Keselamatan, biaya | **Diputuskan 2026-12-12:** tidak; teks tugas tidak melewati `CrisisDetector` (RULE-P047 tidak berlaku); prompt `todo` tetap menjawab netral untuk isi berbahaya |
| OQ-P6 | Zona waktu: tenggat mengambang di zona waktu perangkat (usulan) atau tetap WIB | Penjadwalan pengingat, pengguna WITA dan WIT | **Closed 2026-12-06:** mengambang (ADR-P05) |
| OQ-P7 | Palet pastel: kode website saat ini mengalias sky, mint, dan peach ke lavender; apakah website dan RelaxMate diperbarui agar keempat pastel berbeda | Pembeda kategori secara visual | Open (Design OQ-DP1) |
| OQ-P8 | Penyimpanan lampiran di hosting bersama: batas ukuran, kuota total, dan lokasi | Fase 3 | Open |
| OQ-P9 | Nama final "Relaxplan": ketersediaan di Play Store, domain, dan media sosial | Identitas, ID aplikasi | **Diputuskan 2026-12-10:** "Relaxplan" dipakai (pencarian founder tidak menemukan yang sama); periksa lagi di Play Console (TASK-P062) |
| OQ-P10 | Gaya transisi pembagian: tugas hasil AI dibuat sebagai tugas terpisah per hari (usulan) atau satu tugas dengan subtugas per hari | Model data dan tampilan | Open, usulan: tugas terpisah dengan `plan_id` |
| OQ-P11 | Judul tugas di notifikasi: tampil bawaan (usulan) dengan opsi sembunyikan (OQ-P30: bila disembunyikan, diganti teks netral) | Privasi | Open |

---

## Change Log

| Versi | Tanggal | Perubahan |
|---|---|---|
| 0.1 | 2026-12-06 | Draf awal: berdasarkan rangkuman kebutuhan, mockup Stitch, dan pola dokumen RelaxMate Mobile; fase, FR, NFR, risiko, dan pertanyaan terbuka. |
| 0.2 | 2026-12-06 | Kuota AI diputuskan 10 permintaan per pengguna per hari (FR-P016, OQ-P3 ditutup); kunci Groq khusus `GROQ_KEYS_TODO`. |
| 0.3 | 2026-12-06 | OQ-P6 ditutup: tenggat mengambang. |
| 0.4 | 2026-12-10 | FR-P011 dan OQ-P11: judul disembunyikan di notifikasi dengan teks netral, bukan hanya di layar kunci (OQ-P30, TASK-P063). |
| 0.5 | 2026-12-10 | OQ-P1 (bagi rata tanpa klaim), OQ-P2 (consent terpisah), dan OQ-P9 (nama dipakai) diputuskan; FR-P002, FR-P017, dan prasyarat disesuaikan. Hanya docs. |
| 0.6 | 2026-12-11 | FR-P002: tanpa pilihan pelatihan (OQ-P13). Hanya docs. |
| 0.8 | 2026-12-14 | FR-P030: sematkan catatan (OQ-P66). OQ-P4 diputuskan. |
| 0.9 | 2026-12-15 | FR-P042 (Hubungkan Relaxmate) dihapus; tautan ke RelaxMate dihapus dari Fase 2 dan FR-P051; chat AI bukan lagi ide tertunda. Hanya docs. |
| 0.92 | 2026-12-17 | FR-P032: tipe xlsx dan docx, kuota 50 MB per pengguna, tautan bila penuh (OQ-P81). |
| 0.95 | 2026-12-18 | FR-P035: catatan tidur manual, disinkron ke server (OQ-P99a, OQ-P115a diputuskan founder). |
| 0.96 | 2026-12-19 | FR-P012a: estimasi tugas menjadi masukan opsional Bagi dengan AI (keputusan founder, menutup P104 sebagai TASK-P126 s.d. P128); FR-P018 menyebut estimasi. Cara pakai diputuskan founder 2026-12-19: isi awal waktu per hari dan peringatan kekurangan (OQ-P121). |
| 0.97 | 2026-12-19 | Fase 4 dimajukan sebelum rilis (keputusan founder, OQ-P74 diputuskan): FR-P040 diperinci, FR-P040a (cara menilai prioritas disimpan, penilaian di tugas) dan FR-P040b (pindah kuadran) baru, FR-P041 diperinci (seret dan status). Asumsi di OQ-P130 (progress). Hanya docs. |
| 0.98 | 2026-12-19 | OQ-P130 diputuskan (founder memilih rekomendasi asisten): label `[Assumption]` pada FR-P040 dan FR-P040a dihapus; turunan prioritas, perilaku saat cara = `level`, dan yang tidak dibangun dipastikan. Hanya docs. |
| 0.99 | 2026-12-19 | FR-P036 (Tema warna): enam tema, pilihan disimpan di server, pratinjau berupa kartu, berlaku setelah "Terapkan tema" (OQ-P95 diputuskan founder). |
| 0.100 | 2026-12-19 | FR-P053 (layar menyala saat timer Fokus) dan FR-P054 (kartu berbagi rekap, privasi bawaan mati): OQ-P145 diputuskan founder. |
| 0.101 | 2026-12-19 | FR-P054 diperinci: data pribadi tidak tampil kecuali dinyalakan; tiga switch OFF tiap layar Bagikan dibuka (OQ-P151b diputuskan). |
| 0.102 | 2026-12-21 | FR-P055 (pengingat acara, tabel sendiri, disinkron, bukan tugas) dan FR-P056 (pengulangan acara dan tugas, setelah spike) ditambahkan; Fase 5 dikerjakan sebelum rilis (keputusan founder). Hanya dokumen. |
