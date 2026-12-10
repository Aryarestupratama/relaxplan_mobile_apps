# Relaxplan Mobile - TODO Later
Version: 0.10 | Last updated: 2026-12-10
Depends on: PRD Relaxplan Mobile, Rules Relaxplan Mobile | Owner: Founder (solo developer)

Tempat menaruh ide di luar PRD (RULE-P003). Item di sini **bukan komitmen**: tidak boleh dikerjakan sebelum masuk PRD dengan ID FR dan prioritas. Format: ide, alasan, dan catatan yang perlu diputuskan lebih dulu.

| ID | Ide | Alasan | Catatan |
|---|---|---|---|
| TL-P01 | Chat Relaxmate di dalam Relaxplan (layar R1 di mockup) | Bertanya cepat dari dalam aplikasi ("minggu ini aku harus ngapain dulu?") | Harus membawa Crisis Response yang sama dengan RelaxMate (RULE-M047) dan aturan consent; aksi seperti "Tambahkan ke jadwal" tetap lewat tombol, tidak otomatis |
| TL-P02 | Tugas berulang (kuliah mingguan, rapat rutin) | Mahasiswa punya jadwal berulang; belum ada di PRD | Butuh model data pengulangan dan aturan pengingat; menyentuh Schema dan sinkron |
| TL-P03 | Mode "hari berat": AI menyarankan mana yang didahulukan dan mana yang digeser | Ada di mockup Eisenhower dan rangkuman awal | Butuh FR dan keputusan apakah dihitung di server (AI) atau klien (aturan); terkait OQ-P1 |
| TL-P04 | Kebiasaan sehat di luar sesi Pomodoro (minum air tiap 2 jam) | Baris "Kebiasaan sehat" ada di mockup Pengaturan | Menambah beban jendela pengingat (200) dan izin; tidak ada FR |
| TL-P05 | Sinkron Google Calendar | Mahasiswa memakai kalender yang sudah ada | Butuh OAuth, kebijakan data, dan penanganan konflik; Non-goal rilis ini |
| TL-P06 | Widget layar HP (tugas hari ini, timer) | Akses cepat tanpa membuka aplikasi | Modul native; judul tugas di layar utama perlu aturan privasi (OQ-P11) |
| TL-P07 | Kolaborasi tugas kelompok (undang orang, avatar, komentar) | Ada di mockup Kanban dan Detail tugas | Mengubah model privasi dan kepemilikan secara mendasar; Non-goal rilis ini |
| TL-P08 | Mode gelap | Kenyamanan malam hari, sejalan dengan fokus tidur | Menunggu token gelap di website dan RelaxMate |
| TL-P09 | iOS | Satu basis kode Flutter | Pengingat lokal, izin, dan kebijakan toko berbeda; batas jadwal notifikasi iOS lebih kecil (ADR-P06 perlu ditinjau) |
| TL-P10 | Push server (FCM) untuk sinkron antar-perangkat yang lebih cepat | Perubahan dari perangkat lain tampil tanpa membuka aplikasi | Bertentangan dengan RULE-P032; butuh keputusan arsitektur dan kebijakan privasi |
| TL-P11 | Sinkron latar belakang berkala (WorkManager) | Pengingat tidak habis bila aplikasi lama tidak dibuka | Menambah dependensi dan konsumsi baterai (RULE-P060); alternatif: perpanjang jendela penjadwalan |
| TL-P12 | Paket tema bersama untuk RelaxMate dan Relaxplan | Menghindari salin manual token (ADR-P09) | Layak bila beban sinkron manual terasa |
| TL-P13 | Ekspor data (tugas dan catatan) | Hak pengguna atas data | Format dan lokasi berkas; terkait privasi dan RULE-P031 |
| TL-P14 | Enkripsi basis data lokal (SQLCipher) | Data pribadi di perangkat | Keputusan OQ-P4; dampak ukuran dan performa |
| TL-P15 | Tema musik atau suara latar untuk fokus (mockup referensi memuat) | Referensi visual awal | Hak cipta dan izin; di luar tujuan produk saat ini |
| TL-P16 | Sinkron nama ke satu paket "akun Relaxboss" (profil, avatar, preferensi lintas produk) | Satu akun untuk tiga produk | Butuh desain bersama; bergantung kematangan backend |
| TL-P17 | Pengingat kepada orang terdekat atau komunitas (misalnya ajak belajar bersama) | Dukungan sosial | Mengubah model privasi; tidak dalam rangka PRD ini |
| TL-P18 | Ubah nama subtugas dan urutkan ulang subtugas (seret) | Checklist yang rapi; repository sudah punya `rename`, tetapi layar belum memakainya | Tidak ada FR; urutkan ulang perlu aturan `sort_order` saat sinkron |
| TL-P19 | "Batalkan" setelah menghapus subtugas | Hapus subtugas langsung berlaku (tidak ada konfirmasi) dan mudah tersentuh | Butuh `restore` di `SubtaskRepository` (mutasi `upsert` ulang dan tombstone server); tidak ada FR |
| TL-P20 | Beranda berganti hari otomatis saat jam awal hari terlewat (tanpa perlu membuka ulang aplikasi) | Progres dan daftar "hari ini" tetap benar bila aplikasi dibiarkan terbuka semalaman | Butuh pewaktu yang menghitung ulang `todayModelProvider` pada jam awal hari; tidak ada FR |
| TL-P21 | Atur ulang kata sandi di dalam aplikasi (tautan email membuka aplikasi lewat deep link) | Pengguna tidak berpindah ke browser | Butuh App Links dan perubahan email serta rute di backend bersama RelaxMate; tidak ada FR |
| TL-P22 | Cek verifikasi email otomatis (deep link atau pemeriksaan berkala) tanpa menekan "Saya sudah verifikasi" | Alur lebih mulus | Deep link butuh perubahan backend; pemeriksaan berkala menambah panggilan jaringan (RULE-P044) |
| TL-P23 | Tombol "Buka Play Store" di layar Perbarui aplikasi | Pengguna tidak perlu mencari aplikasinya sendiri | Butuh halaman toko (TASK-P062) dan paket pembuka tautan, misalnya `url_launcher` (RULE-P060); FR-P052 hanya meminta layarnya |
| TL-P24 | Kurangi biaya penyegaran penuh pengingat saat proses dimulai (jadwal ulang hanya yang perlu, atau sekali per boot) | Plugin menulis ulang seluruh cache jadwal pada setiap panggilan (Architecture 6.16); 200 panggilan per pembukaan dapat terasa di HP lambat | Hanya bila uji perangkat TASK-P042 menunjukkan masalah; penyegaran penuh sengaja ada untuk memulihkan alarm yang hilang (6.14), jadi pengurangannya harus tetap memulihkannya |
| TL-P25 | Pintu masuk Kontak bantuan dari layar Masuk dan layar "Perbarui aplikasi" | Bantuan tetap terjangkau saat belum masuk atau aplikasi terblokir versi lama | FR-P050 hanya meminta akses dari Pengaturan; layar "Perbarui aplikasi" mengganti seluruh navigator (Architecture 6.13), jadi perlu rancangan tersendiri |
| TL-P26 | Pemantau koneksi (mis. `connectivity_plus`) agar status "Offline" dan `OfflineBanner` muncul dan hilang seketika, lalu memicu sinkron saat koneksi kembali | Saat ini offline baru terlihat setelah putaran sinkron gagal dan hilang setelah putaran berikutnya berhasil (Architecture 6.19) | Paket baru (RULE-P060) dan pemicu sinkron baru harus dicatat di Architecture 6.1 (RULE-P035); status koneksi bukan jaminan server terjangkau |
| TL-P27 | Pemeriksaan kontras warna otomatis (`textContrastGuideline`) dan tinjauan kontras token pastel di atas teks navy | NFR-P03 meminta makna tidak bergantung pada warna, tetapi rasio kontras belum diukur; P036 hanya memeriksa target sentuh, label, dan skala teks | Panduan Flutter memeriksa dari tangkapan layar dan sering menandai keadaan nonaktif atau teks samar (`textMuted`); butuh keputusan ambang (AA 4,5:1) dan mungkin penyesuaian token (Design 2) |
| TL-P28 | Periksa APK atau AAB hasil build (izin akhir, `debuggable`, jejak dev) dengan alat Android SDK (`aapt2`, `bundletool`) di preflight rilis | `tool/privacy_audit.mjs` hanya membaca sumber dan manifest gabungan (Architecture 6.21); artefak akhir bisa berbeda | Butuh Android SDK di mesin rilis sehingga tidak lagi tanpa dependensi; putuskan saat TASK-P062 |
