# Relaxplan Mobile - Workflow Sesi
Version: 1.1 | Status: Living document | Last updated: 2026-12-19
Depends on: Rules Relaxplan Mobile, progress.md | Owner: Founder (solo developer)

Prosedur kerja asisten pada setiap sesi. Dibaca sekali per sesi; prompt harian cukup menunjuk ke berkas ini. Aturan proyek tetap di `Rules.md` (RULE-P...), berkas ini hanya mengatur urutan kerja dan format serah-terima.

---

## 1. Hemat token

- `Architecture` 6.x ada di `docs/arch/<nomor>.md`; buka hanya berkas yang dirujuk. OQ di `open-questions.md`, selisih di `selisih-mockup.md` (grep, jangan baca penuh).
- Berkas Dart panjang: grep dulu, baca potongan yang diubah saja.

- `progress.md`: baca bagian 1 (Status Proyek), baris task yang dikerjakan, dan OQ yang disebut task. Jangan baca `docs/archive/` kecuali perlu menelusuri keputusan lama.
- `Rules.md`: cari RULE yang relevan dengan Grep (UI: bagian 6; pengingat: bagian 8; AI: bagian 9). Jangan baca penuh.
- `Architecture`, `Design`, `PRD`, `Schema`: baca hanya bagian yang dirujuk task.
- Jangan Glob atau Grep seluruh repo. Kerjakan berkas yang disebut task dan tes terkaitnya.
- Repo web dibaca hanya bila task menyentuh API, sinkron, atau migration.
- Jawab ringkas; jangan mengulang isi berkas di obrolan.

## 2. Mulai sesi

1. Clone atau pull repo mobile (hanya baca; asisten tidak bisa push). Repo web hanya bila perlu.
2. Baca `docs/progress.md` bagian 1.
3. Tentukan task sesi ini:
   - Bila founder meminta sesuatu secara eksplisit di pesannya (mis. "redesign halaman X", "lanjut", mockup terlampir), itu task sesi ini. Untuk UI atau mockup, catat sebagai kelompok baru di TASK-P083 (bagian 4).
   - Bila tidak ada permintaan, kerjakan task berstatus `Next`.
   - Bila `Next` kosong, tetapkan sendiri (bagian 3), tandai di `progress.md`, lalu kerjakan. Jangan bertanya.
   - Berhenti dan minta persetujuan sebelum menulis kode **hanya** bila `progress.md` kosong, tidak ada task yang layak jadi `Next`, atau semua kandidat terblokir Open Question.
4. Satu task per sesi.

## 3. Menentukan Next

Dipakai saat sebuah task selesai atau `Next` kosong. Pilih satu task dari Task Board, urutan prioritas:

1. Task yang membuka blokir task lain atau pasti dibutuhkan task berikutnya (cek "Urutan" di Task Board).
2. Lanjutan langsung dari fitur yang baru selesai, mengikuti urutan milestone.
3. Task kecil yang tidak mengubah perilaku (rapikan, dokumen) bila tidak ada yang mendesak.

Tidak ada uji per fase: TASK-P082 (uji akhir semua fase, beberapa penguji) hanya menjadi `Next` setelah semua fitur selesai, dan tidak dipakai sebagai pengisi saat `Next` kosong. Lewati task `Blocked` atau yang bergantung pada OQ yang belum diputuskan; catat alasannya. Tulis di `progress.md`: baris "Berikutnya" di Status Proyek dan status `Next` di Task Board, beserta alasan satu sampai dua kalimat. Pilihan tidak diserahkan ke founder; founder hanya mengoreksi bila tidak setuju.

Task berstatus `Doing` karena menunggu uji founder belum `Done`. Tetap tetapkan `Next` berikutnya sebagai antrean, dan kerjakan hanya setelah founder mengonfirmasi hasil uji.

## 4. Mode redesign UI (TASK-P083)

- Satu kelompok = satu layar, atau beberapa layar yang terkait, dari mockup yang diserahkan. Tata letak, komposisi, urutan, dan teks mengikuti mockup; warna, ukuran, dan radius tetap dari token kode (RULE-P050, RULE-P056).
- Bila mockup memuat fitur yang belum dibangun, atau bertentangan dengan perilaku yang sudah didokumentasikan: **laporkan langsung di obrolan**, jangan membangunnya diam-diam. Catat satu sampai dua kalimat di `selisih-mockup.md`, dan buat OQ bila perlu keputusan founder.
- Tampilan yang sudah selaras tidak dirinci di dokumen. Cukup status kelompok dan satu baris Log Sesi.
- Tanpa fitur di luar PRD (RULE-P003). Ide baru masuk `docs/TODO-LATER.md`.
- Bila dokumen ambigu atau bertentangan, catat sebagai OQ; jangan menebak (RULE-P006).

## 5. Strategi tes (hemat waktu)

Latar: tes berjumlah sekitar 1.100 kasus di 131 berkas. Hanya sekitar 40% (42 berkas widget test) yang bergantung pada tampilan; sisanya logika, data, sinkron, dan pengingat yang tidak berubah oleh redesign. Redesign tetap bisa mematahkan widget test (pencari teks, struktur widget, skala teks 200%); log menunjukkan hampir tiap kelompok P083 memunculkan 1 sampai 4 tes gagal. Jadi tes tidak dilewati, tetapi dijalankan secara terbatas.

Asisten menulis folder tes yang harus dijalankan di panduan uji; founder menjalankan:

| Yang diubah | Perintah |
|---|---|
| Satu layar (`lib/features/X/ui`) | `flutter test test/features/X` |
| Satu tes yang sedang diperbaiki | `flutter test test/features/X/nama_test.dart --plain-name "nama tes"` |
| Widget bersama (`lib/shared`) | `flutter test test/shared test/features/X` ditambah fitur lain yang memakai widget itu |
| `AppTexts`, token tema (`core/theme`), router, atau model dan provider yang dipakai banyak layar | `flutter test` penuh |

`flutter analyze` tetap dijalankan setiap task (cepat). `flutter test` penuh dijalankan: (a) saat menutup satu rangkaian kelompok P083 sebelum menandai Done, (b) sebelum TASK-P082, (c) sebelum rilis (TASK-P062). Rules bagian 10 tidak mensyaratkan tes otomatis, jadi cakupan ini tidak melanggar Definition of Done.

`reminder_scale_test` (10.000 tugas) sempat melewati batas 5000 ms pada suite penuh; berkasnya ada di `test/core/`, jadi tidak ikut pada jalan terbatas di atas.

## 6. Serah-terima (satu pesan, singkat)

1. **ZIP** berisi hanya berkas baru atau berubah, path relatif dari root project. Satu ZIP per repo yang berubah, bernama jelas (`relaxplan_mobile_<TASK>.zip`, `relaxboss_web_<TASK>.zip`). Docs yang berubah ikut di ZIP yang sama; tidak ada ZIP docs terpisah.
2. **Panduan uji** di chat, tidak masuk docs (RULE-P009): maksimal 8 baris. Urutan command (`flutter pub get`; `dart run build_runner build --delete-conflicting-outputs` hanya bila berkas terbangkit berubah; `flutter analyze`; tes terbatas sesuai bagian 5; `flutter run --flavor dev -t lib/main_dev.dart --dart-define=API_BASE_URL=http://10.0.2.2:8000`), lalu paling banyak 5 langkah uji manual dengan hasil yang diharapkan.
3. **Git** per repo yang berubah, satu blok: `git add`, `git commit -m "<pesan Inggris singkat>"`, `git push origin main` (RULE-P010 s.d. P012).
4. **Ringkasan jujur**, maksimal 5 baris: apa yang diverifikasi di sandbox dan apa yang belum. Sandbox asisten tidak punya Flutter, jadi `analyze` dan `test` hanya dijalankan founder; jangan mengklaim lolos bila tidak dijalankan.
5. Akhiri dengan satu baris: "Next: TASK-xxx, karena ...".

Tidak ada secret, API key, keystore, `.env`, atau data nyata di ZIP atau docs (RULE-P013, RULE-P014).

## 7. Doc Sync ringan (menafsirkan RULE-P005)

Wajib setiap task:
- Status task di Task Board dan baris "Berikutnya" di `progress.md`.
- Satu baris di Log Sesi (satu kalimat pendek).

Hanya bila perlu:
- Bagian `Architecture` 6.x: hanya bila struktur kode, rute, tabel Drift, provider, atau dependency berubah. Redesign tampilan murni tidak menulis bagian 6.x baru.
- `Design`, `PRD`, `Schema`, Postman, docs web: hanya bila perilaku, data, atau endpoint berubah.
- `selisih-mockup.md` dan `open-questions.md`: hanya fitur yang belum ada atau yang bertentangan dengan dokumen.

Perawatan `progress.md` agar tetap kecil:
- Log Sesi: simpan 5 entri terakhir. Saat lebih dari 5, pindahkan sisanya ke `docs/archive/log-sesi-<tanggal>.md` apa adanya.
- Selisih mockup yang sudah selaras dan OQ yang sudah diputuskan: pindahkan ke `docs/archive/` bila bagian itu melebihi satu layar.
- Bila `progress.md` melewati 12 KB, arsipkan bagian terpanjang sebelum menutup task.

## 8. Penutup task

Bila founder sudah mengonfirmasi hasil uji task sebelumnya:
1. Tandai `Done` di `progress.md` (kedua repo bila perlu).
2. Catat konfirmasinya di Log Sesi (satu baris).
3. Tetapkan `Next` sesuai bagian 3.

## 9. Batasan

- Satu task per sesi; tanpa fitur di luar PRD.
- Tidak ada secret atau data nyata di ZIP atau docs.
- Dokumen ambigu atau bertentangan: tanyakan atau catat sebagai OQ; jangan menebak.
- Asisten tidak bisa push; semua commit dan push dilakukan founder.
