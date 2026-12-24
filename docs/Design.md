# Relaxplan Mobile - Design System dan Spesifikasi Layar
Version: 0.79 | Status: Draft | Last updated: 2026-12-19
Depends on: PRD Relaxplan Mobile, Architecture Relaxplan Mobile, Design RelaxMate Mobile, Design RelaxBoss (web) | Owner: Founder (solo developer)

Label: `[Verified]` ada sumber, `[Assumption]` bisa diubah. Kedalaman: **Lite**. Platform: Android (phone) dulu, mode terang, portrait saja. Tata letak layar yang tidak tertulis dibangun sederhana (fungsi dulu) memakai token dan komponen di dokumen ini (RULE-P007). **Layar yang sudah dibangun: SCR-P18 (Pengaturan, Fase 1), SCR-P09 (Beranda), SCR-P10 (Tambah dan ubah tugas), SCR-P11 (Detail tugas), dan SCR-P12 (Tugas, tampilan Daftar), dan SCR-P03 s.d. SCR-P06 (Daftar, Masuk, Lupa kata sandi, Cek email), SCR-P20 (Hapus akun), SCR-P47 (teks Ketentuan dan Privasi), SCR-P22 (Perbarui aplikasi), SCR-P07 (Penyiapan, notifikasi dan jam tidur), SCR-P31 (Pengaturan tidur dan istirahat), SCR-P21 (Kontak bantuan), dan SCR-P02 (Onboarding); lihat bagian 4.**

---

## 1. Prinsip Desain

1. **Tenang dan lega.** Banyak ruang putih, kartu pastel lembut, satu aksi utama per layar. Nada "kamu", hangat, tidak menekan.
2. **Aman secara emosi.** Terlambat, kurang tidur, atau tugas menumpuk tidak pernah ditampilkan sebagai kegagalan: tanpa merah untuk urgensi, tanpa streak, tanpa perbandingan dengan orang lain.
3. **Tetap nyaman saat tugas banyak.** Kelompokkan (tab status, hari, kategori), lipat yang selesai, tampilkan satu kuadran atau kolom per halaman, dan jangan menampilkan semuanya sekaligus.
4. **Mengingatkan, bukan memblokir.** Pengingat, saran bentrok, dan jeda selalu bisa diabaikan.
5. **Makna tidak bergantung pada warna.** Kategori, prioritas, dan status selalu punya ikon dan teks.
6. **Seluruhnya satu keluarga.** Token sama dengan RelaxBoss dan RelaxMate; Relaxplan terasa bersaudara dengan keduanya.

---

## 2. Token

Nilai token **mengikuti kode** (sama dengan Design RelaxMate, yang mengikuti `app.css` website), bukan tabel di dokumen Design web yang belum sinkron (RULE-P050). Tema Flutter disalin dari RelaxMate dengan nama `Rb*` yang sama (ADR-P09).

### Warna `[Verified: Design RelaxMate 0.49]`

| Token | Nilai | Pemakaian di Relaxplan |
|---|---|---|
| `primary` | `#0A2244` | Tombol utama, ikon utama, fokus, teks utama (`text` = `primary`), isian progres, titik indikator aktif |
| `onPrimary` | `#FFFFFF` | Teks di atas `primary` |
| `pageBg` / `card` | `#FFFFFF` | Latar layar dan kartu |
| `textSecondary` | `#42506A` | Teks pendukung |
| `textMuted` | `#555B72` | Keterangan, placeholder (hanya di atas putih atau `surfaceAlt`) |
| `border` | `#D5DCE8` | Garis dekoratif kartu, lintasan progres, titik indikator tidak aktif; tetap di semua tema (bukan peran tema; OQ-P136b) |
| `inputBorder` | `#76819A` | Batas input, kotak centang, saklar mati |
| `surfaceAlt` | `#EEF2F8` | Panel sekunder, baris saklar, chip netral, kontrol segmen tidak aktif |
| `softLavender` | `#DED4FF` | Pastel kategori Lavender (kartu pastel, kotak ikon kategori); tetap di semua tema, terpisah dari `soft` tema (OQ-P136d) |
| `softSky` / `softMint` / `softPeach` | `#C9E2F8` / `#CDEEDD` / `#FBDCCD` (token sendiri sejak TASK-P138; bukan alias lagi) | Kartu pastel dan kotak ikon; tetap di semua tema |
| `brandSoft` | `#C3B1FF` | Hanya tint 30% di balik item navigasi aktif; saat Tema dibangun, pindah ke peran `soft` tema (OQ-P136d, TASK-P142) |
| `success` | `#047857` | Teks atau ikon sukses kecil |
| `warning` | `#B45309` | Teks atau ikon peringatan kecil (terlambat, bentrok) |
| `danger` | `#DC2626` | Aksi merusak dan galat kolom; bukan untuk urgensi tugas |
| `crisisBg` / `crisisText` | `#FEF2F2` / `#991B1B` | Hanya banner bantuan (bila ada) |
| `navHover` | `#163A6B` | Keadaan tekan tombol navy; saat Tema dibangun, diturunkan dari `primary` lewat `RbColors.navHoverFor` (lightness primary < 0,2 dicerahkan 0,10, selainnya digelapkan 0,08; Lavender konstanta `#163A6B`; putih di atasnya >= 4,5 di semua tema) |

Warna mood (`mood1..5`) **tidak dipakai** di Relaxplan.

**Aturan:** teks di atas pastel selalu `primary`/navy; teks putih dilarang di atas pastel. `textMuted` dan `primary` sebagai teks dilarang di atas `softLavender` bila kontras tidak terpenuhi (periksa dengan tabel kontras Design RelaxMate bagian 8 sebelum memakai pasangan baru). Keadaan terpilih = tepi 2dp `primary` + latar `softLavender` + ikon centang atau teks tebal. Tanpa gradien di komponen; satu pengecualian: latar gradien tenang untuk Onboarding dan layar tamu seperti RelaxMate (`SoftGradientBackground`).

### Tema warna (FR-P036) `[Verified: nilai dari founder 2026-12-19; kontras dihitung asisten]`

Tabel Warna di atas adalah tema **Lavender** (bawaan). Lima tema lain hanya mengganti tujuh peran di bawah; selebihnya tetap.

| Tema | primary | soft | tint | ink | inkSecondary | inkMuted | hairline |
|---|---|---|---|---|---|---|---|
| Lavender (bawaan) | `#0A2244` | `#DED4FF` | `#F4F1FF` | `#0A2244` | `#42506A` | `#555B72` | `#E3E7F0` |
| Ungu | `#5B3FC4` | `#E4DBFF` | `#F6F3FF` | `#1E1540` | `#4A4466` | `#5C5778` | `#E8E3F5` |
| Mawar | `#B02A62` | `#FFDCE8` | `#FFF4F8` | `#3B1024` | `#6B3A52` | `#7A4C62` | `#F3E3EA` |
| Mint | `#1F6B54` | `#CFEFE2` | `#F0FAF5` | `#0E2A22` | `#3F5F54` | `#51685F` | `#DCEBE3` |
| Langit | `#1D5FA8` | `#D2E6FA` | `#EFF6FD` | `#0C2540` | `#3F5B7A` | `#52687F` | `#DEE9F4` |
| Persik | `#A2441A` | `#FFE0D1` | `#FFF6F0` | `#3A1C0E` | `#6A4A3A` | `#7A5C4D` | `#F2E5DC` |

**Peran.** `primary`: tombol utama, tombol "+" di bilah bawah, ikon dan label tab aktif, isi progres, border pilihan terpilih; teks di atasnya selalu `#FFFFFF`. `soft`: latar chip terpilih, pil tab aktif, avatar, lintasan progres, kotak ikon. `tint`: latar halus layar Fokus, keadaan kosong, kartu info, banner; tidak di belakang teks panjang. `ink`: judul dan teks utama. `inkSecondary`: teks pendukung. `inkMuted`: keterangan kecil dan metadata, hanya di atas putih atau `tint`, tidak di atas `soft`. `hairline`: garis pemisah 1dp dan border chip atau kartu.

**Tetap di semua tema.** Status: peringatan (terlambat, bentrok) `#B45309`, berhasil `#047857`, hapus `#DC2626`. Titik kategori: Kuliah `#6C8EBF`, Organisasi `#9A86C9`, Pribadi `#6FAF95`, Istirahat & Kesehatan `#D99A7B`. Bendera prioritas: Tinggi `#D92D20`, Sedang `#B7791F`, Rendah `#15803D`. Latar halaman dan sheet `#FFFFFF`. Pastel kotak ikon kategori: Sky `#C9E2F8`, Lavender `#DED4FF`, Mint `#CDEEDD`, Peach `#FBDCCD` (token sendiri; dibangun di TASK-P138, OQ-DP1 diputuskan; teks navy di atasnya minimal 11,29:1). Bendera prioritas lewat token `priorityHigh`, `priorityMedium`, `priorityLow`. Pengecualian: di Pratinjau Bagi dengan AI (SCR-P15) bentrok dan tenggat memakai `#D92D20` (Rules RULE-P052).

**Kontras (dihitung asisten, WCAG).** Putih di atas `primary`: 6,26 (Mawar, terendah) s.d. 15,85 (Lavender); batas desain 5,8 terpenuhi. `ink` di atas `soft`: minimum 11,29 (Lavender); batas 11 terpenuhi. `primary` sebagai teks di atas `soft` (label tab aktif): minimum 4,97 (Mawar). `inkMuted` di atas putih minimum 5,76 dan di atas `tint` minimum 5,29 (Langit). Catatan: bendera Sedang `#B7791F` di atas putih hanya 3,64, jadi dipakai sebagai ikon dan selalu bersama teks, bukan sebagai teks (RULE-P052).

**Pratinjau dan penyimpanan.** Layar Tema (SCR-P48) menampilkan kartu pratinjau (tugas contoh, chip, tombol utama) yang berubah saat memilih; aplikasi berganti hanya setelah "Terapkan tema", yang menyimpan ke server. 

**Peta peran ke token kode** (OQ-P136 diputuskan founder 2026-12-19). (a) `text`, `textSecondary`, `textMuted` mengikuti `ink`, `inkSecondary`, `inkMuted`. (b) `border` tetap `#D5DCE8` di semua tema; `hairline` token baru terpisah per tema (Lavender `#E3E7F0`) dan tidak menggantikan `border`; `hairline` hanya untuk pemisah baris (OQ-P138a, diterapkan P142c); border kartu, chip, dan input tetap `border`. Kartu info dan banner memakai `tint` (OQ-P138b); pastel kategori tetap. Titik tugas di strip minggu dan kisi bulan memakai `primary` (putih di tanggal terpilih), bukan `soft` (OQ-P138c). (c) `inputBorder` (`#76819A`) dan `surfaceAlt` (`#EEF2F8`) tetap sama di semua tema; `tint` token baru. (d) `brandSoft` pindah ke `soft` per tema (di Lavender nilainya menjadi `#DED4FF` bukan `#C3B1FF`; periksa tampilan di P142); `navHover` diturunkan dari `primary` lewat satu fungsi. Pastel kategori (`softLavender`, `softSky`, `softMint`, `softPeach`) **dipisah dari `soft` tema**: tetap di semua tema, `softLavender` tidak berganti warna. Pemakaian yang sesuai definisi peran `soft` (chip terpilih, pil tab aktif, avatar, lintasan progres, kotak ikon, hari ini) pindah ke `soft`; pemakaian sebagai pastel kategori atau panel hias tetap `softLavender`; audit P142 mencatat tiap pemakaian. Tema sebelum masuk dan saat offline (OQ-P137): tema dibaca dari `user_settings.theme` lokal; Lavender di Onboarding, Masuk, Daftar, dan setelah keluar akun; di perangkat baru tema berganti saat sinkron pertama selesai.

### Selisih antara mockup Stitch dan kode (penting)

Mockup Stitch dibuat dari tabel Design web yang tidak sinkron dengan kode. Bangun dari **nilai kode**; mockup dipakai untuk tata letak, struktur, dan teks.

| Hal | Mockup Stitch | Dibangun (kode) |
|---|---|---|
| Navy utama | `#192338` | `#0A2244` |
| Navy tekan | `#0A2244` | `#163A6B` |
| Teks utama | `#232524` (abu gelap) | `primary` (navy) |
| Teks sekunder, muted | `#4D4F4C`, `#63655F` | `#42506A`, `#555B72` |
| Garis kartu, garis input | `#D9D5CB`, `#797B75` | `#D5DCE8`, `#76819A` |
| Pastel sky, mint, peach | `#C9E2F8`, `#CDEEDD`, `#FBDCCD` (berbeda) | Sama dengan mockup sejak TASK-P138 (bukan alias lagi) |
| Target sentuh | 44 px | 48dp |
| Font | Plus Jakarta Sans, cadangan Poppins | Plus Jakarta Sans dibundel, tanpa `fontFamilyFallback` |
| Berat font judul | H1 600 | H1 800 (tabel di bawah) |
| Radius | 8, 12, 24, pil | 8, 12, 20 (gelembung), 24, pil |

Sejak TASK-P138 keempat pastel kategori berbeda warna (OQ-DP1 diputuskan founder 2026-12-19; website dan RelaxMate tidak diubah oleh task ini). Kategori tetap berikon dan bernama (RULE-P052). `color_key` di database (`lavender`, `sky`, `mint`, `peach`) dipetakan ke token lewat satu fungsi; begitu token berbeda tersedia, tampilan berubah tanpa migrasi data.

### Tipografi `[Verified: Design RelaxMate 0.49]`

Plus Jakarta Sans (400 sampai 800), dibundel sebagai aset (`assets/fonts`, lisensi SIL OFL). Ukuran dalam `sp`.

| Peran | Ukuran | Berat | Tinggi baris |
|---|---|---|---|
| Teks isi | 16 | 500 | 1,5 |
| Teks kecil | 14 | 400 | 1,5 |
| Keterangan | 12 | 400 | 1,4 |
| H3 | 18 | 600 | 1,4 |
| H2 | 22 | 700 | 1,3 |
| H1 | 28 | 800 | 1,2 |
| Tombol | 16 | 700 | 1,2 |
| Angka timer (Fase 2) | 56 | 700 | 1,1, angka tabular |

Pemetaan ke `TextTheme` Material (diterapkan di `RbTheme`, TASK-P025): `headlineMedium` = H1, `titleLarge` = H2, `titleMedium` = H3, `bodyLarge` = teks isi, `bodyMedium` = teks kecil, `bodySmall` = keterangan, `labelLarge` = tombol. Peran lain memakai bawaan Material. Warna teks: isi dan judul `primary`, teks kecil `textSecondary`, keterangan `textMuted`. Teks layar penting tidak lebih kecil dari 16sp. Judul tugas dipotong 2 baris dengan elipsis.

### Jarak, bentuk, bayangan, gerak

- Jarak (basis 4): 4, 8, 12, 16, 24, 32, 48. Padding sisi layar 16 (24 untuk Onboarding dan layar tamu). Antar bagian 24, antar kartu 12, di dalam kartu 16.
- Radius: 8 (input dan kontrol kecil), 12 (kartu), 24 (panel, sheet, dialog, wadah ilustrasi besar), pil penuh (chip, tombol, saklar).
- Bayangan diturunkan dari `primary`: kartu (6%) blur 12 offset (0, 4); panel dan sheet (12%) blur 24 offset (0, 8) (`RbShadow.card`, `RbShadow.panel`). Tanpa kaca buram.
- Gerak: 150 ms ease-out untuk umpan balik; transisi layar 250 ms; animasi centang tugas di bawah 300 ms; tanpa konfeti. Animasi berulang otomatis dilarang kecuali tiga loop tak hingga yang ditetapkan (bintang Onboarding slide 4, awan Galat umum, napas cincin timer Fokus; keputusan founder 2026-12-19, OQ-P144), masing-masing dibungkus `RepaintBoundary`, berhenti saat halaman tidak terlihat atau pengurangan gerak. Hormati `MediaQuery.disableAnimations` (RULE-P055).
- Target sentuh minimal **48 x 48 dp**; jarak antar target >= 8dp. Hanya portrait.
- Ikon: Lucide (`lucide_icons_flutter`), stroke 2, 24dp (20dp dalam chip).

---

## 3. Komponen

Komponen yang sudah ada di RelaxMate (`AuthScaffold`, `PasswordField`, `EmptyState`, `ErrorAlert`, `Snack`, `SurfaceCard`, `SoftGradientBackground`, `SplashView`, `UpdateRequiredScreen`, dock navigasi) disalin dan disesuaikan, bukan dibuat ulang. ID `CMP-P` di bawah adalah komponen yang spesifik Relaxplan atau disesuaikan.

| ID | Komponen | Spesifikasi | Fase |
|---|---|---|---|
| CMP-P01 | `PrimaryButton`, `SecondaryButton`, `GhostButton` | Pil, tinggi 48dp. Utama: latar `primary`, teks `onPrimary`, tekan `navHover`. Sekunder: tepi 1,5dp `primary`, teks `primary`. Ghost: tanpa tepi. Keadaan memuat: teks "Memproses..." dan nonaktif | 1 |
| CMP-P02 | `AppChip` | Pil 32dp: ikon + teks. Varian: kategori (pastel), prioritas (Tinggi: ikon bendera terisi; Sedang: bendera; Rendah: bendera garis, latar `surfaceAlt`), tenggat (ikon jam), status, "Dari AI" (ikon kilau), "Bentrok" (teks `warning` + ikon jam). Terpilih: tepi 2dp + latar `softLavender` + centang Varian rapat 24dp dipakai di kartu timeline. | 1 |
| CMP-P03 | `TaskCard` | Kartu putih radius 12: kotak centang bulat (24dp tampak, area 48dp), judul (H3, maks. 2 baris), baris meta (kategori, prioritas, tenggat, lampiran, hitungan subtugas), bilah progres tipis bila ada subtugas atau bagian AI, tombol putar kecil ke Fokus (Fase 2). Selesai: judul dicoret, `textSecondary`. Terlambat: teks `warning` + ikon jam + tautan "Geser jadwal?" | 1 |
| CMP-P04 | `CategoryTile` | Kartu pastel radius 12; baris atas ikon di lingkaran putih 32dp dan "n Tugas", nama di bawahnya (mockup B); lebar 120dp dalam baris gulir horizontal dengan intipan item berikutnya | 1 |
| CMP-P05 | `ProgressRing`, `ProgressBar` | Cincin: lintasan `border`, isian `primary`, persentase di tengah. Bar: tinggi 8dp. Selalu disertai teks ("3 dari 5 tugas selesai") | 1 |
| CMP-P06 | `BottomNavBar` | Bar putih dengan bayangan atas lembut dan tombol "+" bulat 52dp `primary` di tengah (membuka Tambah tugas). Item aktif: ikon + label tebal `primary` dengan tint `brandSoft` 30%; tidak aktif `textSecondary`; label selalu tampil. **Diputuskan 2026-12-13 (OQ-DP2), mengikuti desain Stitch founder:** Beranda (ikon rumah), Jadwal (kalender), "+" di tengah, Fokus (stopwatch), Catatan (buku dan pena); item aktif bertint pil lavender di belakang ikon | 1 |
| CMP-P07 | `AppSegmentedControl` | Pil di atas `surfaceAlt`; tab aktif putih berbayang dan label tebal; dipakai untuk status (Belum, Dikerjakan, Selesai), tampilan, dan rentang | 1 |
| CMP-P08 | `AppBottomSheet` | Sudut atas radius 24, pegangan seret, tombol tutup, bayangan panel; dipakai untuk Tambah tugas, Pilih tampilan, Pindahkan tugas, Kategori baru | 1 |
| CMP-P09 | `AppDialog` | Radius 24, ikon di lingkaran pastel, judul H2, tombol pil; fokus awal pada aksi aman; aksi merusak tepi dan teks `danger`, nonaktif sampai kata konfirmasi diketik | 1 |
| CMP-P10 | `DateTimePill` | Pil bertepi `inputBorder` berisi ikon kalender atau jam, nilai, dan panah kecil; membuka pemilih sistem | 1 |
| CMP-P11 | `AiHintCard` | Kartu `softLavender` dengan ikon kilau di lingkaran putih 60%, judul, satu kalimat, tombol sekunder kecil ("Bagi dengan AI"). Teks `primary`/navy, bukan di atas pastel gelap | 1 |
| CMP-P12 | `DayPlanCard` | Kartu hari pada pratinjau AI: tanggal, persentase, deskripsi, estimasi menit, tombol ubah; garis waktu tipis di kiri; hari dilewati berupa kartu `softLavender`/pastel dengan ikon bulan dan teks "Hari istirahat"; keadaan edit: stepper porsi dan "Pindahkan ke hari lain"; **catatan**: chip "Bentrok" baru di Fase 2 | 1 |
| CMP-P13 | `SettingsTile` (semula `SettingsRow`; diganti nama karena bentrok dengan kelas data Drift) dan `SettingsGroup` | Baris 56dp: kotak ikon pastel 40dp, judul, nilai (keterangan), panah; kelompok dalam kartu putih dengan label keterangan di atas | 1 |
| CMP-P14 | `SwitchRow` | Baris di `surfaceAlt` radius 12 dengan label terlihat, teks bantu, dan saklar (mati `inputBorder`, hidup `primary`); target 48dp | 1 |
| CMP-P15 | `SyncStatusChip` | Chip kecil di Beranda atau Pengaturan: "Tersimpan", "Menunggu sinkron", "Offline" (ikon + teks; tanpa warna merah) | 1 |
| CMP-P16 | `OfflineBanner` | Kartu `surfaceAlt` dengan ikon wifi-off di kotak pastel, pesan, tautan "Mengerti" | 1 |
| CMP-P17 | `PageIndicator` | 4 titik: aktif pil memanjang `primary`, tidak aktif lingkaran `border`; teks tersembunyi "Langkah n dari N" | 1 |
| CMP-P18 | `InputField` | Tinggi 48dp, radius 8, tepi 1dp `inputBorder`, label terlihat di atas, galat di bawah dengan ikon + teks `danger`; fokus: cincin `primary` | 1 |
| CMP-P19 | `WeekStrip` | Baris tanggal (pil 48dp): hari ini = `softLavender` + tebal; terpilih = `primary` + putih; titik kategori maks. 3 di bawahnya dan teks tersembunyi jumlah **Mockup 13 (TASK-P083):** latar mengisi seluruh kolom hari; geser mendatar mengganti minggu. | 2 |
| CMP-P20 | `TimelineBlock` | Blok pastel dengan aksen kiri 4dp, judul, rentang waktu, ikon status; berdampingan setengah lebar bila bertumpuk, dengan chip "Bentrok"; penanda "Waktu tidur" berupa garis tipis dan area di bawahnya `surfaceAlt`. **Dibangun sebagian (TASK-P078):** karena timeline berupa daftar, blok yang melewati jam tidur diberi chip "Lewat jam tidur" (ikon bulan, teks `warning`) dan tautan "Atur ulang"; garis dan area "Waktu tidur" menunggu timeline kisi (TL-P39) **Mockup 13 (TASK-P083):** dua blok bentrok kini berdampingan; jam tidur ditandai baris "Waktu tidur". | 2 |
| CMP-P21 | `FocusRing` | Cincin ~260dp, lintasan `border`, isian `primary`, angka 56sp di tengah, "+5 menit" pil di bawah, kontrol: berhenti (sekunder 52dp), putar atau jeda (utama 72dp), lewati (sekunder 52dp) | 2 |
| CMP-P22 | `BreakReminderCard` | Kartu putih dengan kotak ikon pastel, judul, deskripsi satu baris, dan tombol centang bulat 48dp; hanya penanda tampilan | 2 |
| CMP-P23 | `NotificationRow` + `NotificationSwipe` | Kartu putih: kotak ikon pastel 40dp per saluran (tenggat peach dengan bendera, fokus mint dengan penghitung waktu, tidur sky dengan bulan), judul (maks. 2 baris), satu baris deskripsi, waktu di bawahnya (relatif hari ini, "Kemarin 21.00"), titik belum dibaca `primary` di kanan. **Geser ke kiri** membuka dua tombol selebar 72dp (Tunda berlatar lavender, Hapus berteks `danger`, keduanya berikon dan berteks); satu baris terbuka sekaligus, ketuk saat terbuka hanya menutup. Aksi yang sama tersedia sebagai aksi TalkBack pada baris (RULE-P055). **Dibangun (TASK-P079, diselaraskan di TASK-P083 kelompok N)**; item ditunda memakai ikon jam dan teks "Ditunda sampai ..."; judul item yang sudah dibaca memakai `textSecondary` | 2 |
| CMP-P24 | `NoteCard`, `DateHeader` | Kartu catatan (topik, kutipan 2 baris, chip kategori dan tugas tertaut); header tanggal yang menempel saat gulir | 3 |
| CMP-P25 | `ChartCard` | Batang `primary` di atas kartu putih, garis kisi `border`, label nilai di atas batang, pita `softLavender` untuk hari ini, hari mendatang berupa placeholder garis, padanan teks satu baris di bawah grafik | 3 |
| CMP-P26 | `MatrixMiniMap` dan `QuadrantPage` | Kartu 2x2 petak kuadran (ikon, nama pendek, jumlah), satu kuadran per halaman dengan indikator halaman; geser antarkuadran | 4 |
| CMP-P27 | `KanbanColumnPage` dan `MoveTaskSheet` | Penyeleksi kolom berupa chip dengan hitungan, satu kolom per halaman, kartu dengan aksen kiri dan pegangan seret; sheet "Pindahkan tugas" sebagai alternatif seret | 4 |
| CMP-P28 | `MonthGrid` | Kisi bulan: baris nama hari, lalu satu baris per minggu (7 sel >= 48dp). Sel = pil angka 40dp (hari ini = `softLavender` + tebal, terpilih = `primary` + putih), titik penanda `brandSoft` maks. 3, dan ikon jam `warning` bila ada blok bertumpuk (label pembaca layar menyebut "ada bentrok"). Sel bulan lain kosong. **Dibangun (TASK-P074)** | 2 |

**SCR-P25 selaras mockup 14 (TASK-P083, kelompok J2)** `[Verified]`: baris "Desember 2026" (pemilih tanggal) dan "Minggu | Bulan" di satu baris; kisi tanggal di dalam kartu (geser mendatar ganti bulan, tanpa panah); sel bulan lain angka abu-abu; judul hari "Jumat, 4 Desember" dengan "n tugas" di kanan; tiap tugas satu kartu (jam, judul, chip "Dari AI" dan kategori, kotak centang bulat); tombol garis "Tambah tugas di hari ini" di bawah. Tanpa timeline dan baris "Waktu tidur" (milik SCR-P24). Ikon bulan dan bendera di sel kisi pada mockup belum dibangun (OQ-P59).

---

## 4. Status Standar (semua layar)

| Status | Perilaku |
|---|---|
| Memuat | Skeleton sebentuk konten; tombol menampilkan "Memproses..." dan nonaktif. Data lokal tampil seketika; tidak ada spinner penuh layar untuk daftar yang sudah ada di perangkat |
| Kosong | `EmptyState` dengan placeholder ilustrasi, pesan hangat, dan satu aksi |
| Galat validasi | Pesan di bawah kolom (ikon + teks); fokus ke kolom pertama yang salah; diumumkan ke TalkBack |
| Galat sistem | `ErrorAlert` dengan "Coba lagi"; input pengguna tetap |
| Sukses | `Snack` singkat atau perubahan status yang jelas |
| Offline | Banner halus; semua fitur inti tetap dapat dipakai; fitur yang butuh internet nonaktif dengan keterangan |
| Menunggu sinkron | `SyncStatusChip` "Menunggu sinkron"; tidak mengganggu pemakaian |

Penerapan per layar yang sudah dibangun:

| Layar | Memuat | Kosong | Galat | Sukses | Offline |
|---|---|---|---|---|---|
| SCR-P09 Beranda | Tanpa spinner; data lokal tampil seketika | Tidak ada tugas hari ini: `EmptyState` "Belum ada tugas hari ini" dengan aksi "Tambah tugas"; daftar tanpa hasil filter: satu baris teks hangat; kartu progres disembunyikan bila tidak berlaku | `ErrorAlert` dengan "Coba lagi" (memuat ulang aliran) | `Snack`: "Tugas ditambahkan.", "Perubahan tersimpan.", "Kerja bagus! Satu tugas selesai." dengan "Batalkan" | `SyncStatusChip` di bawah sapaan ("Menunggu sinkron", "Offline"; "Tersimpan" tidak ditampilkan sejak mockup 8); `OfflineBanner` saat sinkron terakhir tidak menjangkau server, "Mengerti" menutupnya sampai offline berikutnya; selama offline dan daftar tidak kosong, kartu `AiOfflineCard` ("Bagi dengan AI butuh internet.", tidak dapat diketuk; mockup 45) tampil di atas daftar tugas; semua fitur tetap jalan (TASK-P035) |
| SCR-P34 Pencarian | Tanpa spinner; data lokal tampil seketika | Belum mengetik: "Cari tugasmu"; tanpa hasil: "Tidak ada yang cocok" dengan aksi "Hapus pencarian" | `ErrorAlert` dengan "Coba lagi" (memuat ulang aliran) | Jumlah hasil (liveRegion); selesaikan tugas memakai `Snack` yang sama dengan layar Tugas | Tidak berlaku: sepenuhnya lokal |
| SCR-P12 Tugas (Daftar) | Tanpa spinner; data lokal tampil seketika | `EmptyState` "Belum ada tugas" dengan aksi "Tambah tugas" | `ErrorAlert` dengan "Coba lagi" (memuat ulang aliran) | `Snack`: "Tugas ditambahkan.", "Perubahan tersimpan.", "Tugas dihapus.", "Kerja bagus! Satu tugas selesai." dengan "Batalkan" | Tidak berlaku: layar sepenuhnya lokal |
| SCR-P11 Detail tugas | Tanpa spinner; data lokal tampil seketika | Bagian subtugas: teks ajakan "Belum ada subtugas. Pecah tugas jadi langkah kecil, ya."; tugas tidak ada: `EmptyState` "Tugas tidak ditemukan" dengan aksi "Kembali" | `ErrorAlert` dengan "Coba lagi" (memuat ulang aliran); galat kolom di bawah isian subtugas | `Snack`: "Subtugas dihapus.", "Perubahan tersimpan.", "Tugas dihapus.", "Kerja bagus! Satu tugas selesai." dengan "Batalkan" | Tidak berlaku: layar sepenuhnya lokal |
| SCR-P20 Hapus akun | Tombol "Memproses..." dan nonaktif saat menghapus | - | Galat sandi di bawah kolom (ikon + teks `danger`); admin terakhir dan galat lain sebagai `ErrorAlert`; isian tetap | Pindah ke Masuk dengan pesan "Akunmu sudah dihapus." | Pesan `errorOffline` pada kartu galat; tombol tetap dapat dicoba lagi |
| SCR-P47 Teks hukum | Tanpa spinner; teks dibaca dari aset | Tidak berlaku | `ErrorAlert` dengan "Coba lagi" bila aset gagal dibaca | - | Tidak berlaku: teks ada di perangkat |
| SCR-P22 Perbarui aplikasi | Tombol "Memproses..." dan nonaktif saat "Cek lagi" | Tidak berlaku | Pemeriksaan yang gagal tidak menampilkan galat; layar tetap dengan "Versi ini masih perlu diperbarui." | Layar tertutup dan aplikasi tampil lagi | Layar ini tidak muncul bila server tidak terjangkau saat dibuka (gagal-terbuka); bila sudah tampil, tetap tampil |
| SCR-P10 Formulir tugas | Tombol "Memproses..." dan nonaktif saat menyimpan | - | Galat kolom (ikon + teks `danger`) dan `ErrorAlert` di atas formulir; input tetap | Sheet menutup, `Snack` di layar Tugas | Tidak berlaku: menyimpan ke basis data lokal |
| SCR-P01 Pembuka (layar tunggu) | Nama aplikasi di tengah selama sesi dibaca dari penyimpanan aman (tanpa jaringan) | Tidak berlaku | Penyimpanan rusak dianggap belum masuk (Architecture 6.9); tanpa layar galat | Pindah ke Onboarding, Masuk, Cek email, atau Beranda | Tidak berlaku: tanpa jaringan |
| SCR-P02 Onboarding | Tanpa spinner; slide lokal | Tidak berlaku | Tidak berlaku (tanpa jaringan dan tanpa isian) | Pindah ke Masuk ("Lewati", "Saya sudah punya akun") atau Daftar ("Buat akun"); tidak tampil lagi di perangkat ini | Tidak berlaku: sepenuhnya lokal |
| SCR-P03 s.d. P06 Akun | Tombol "Memproses..." dan nonaktif | Tidak berlaku | Galat kolom di bawah isian; galat lain `ErrorAlert` netral; isian tetap | Pindah layar (Beranda, Cek email, kartu "Cek emailmu") | Pesan `errorOffline` pada kartu galat; tombol tetap dapat dicoba lagi |
| SCR-P07 Penyiapan | Status izin "Memeriksa..." saat dibaca | Tidak berlaku | Izin ditolak bukan galat: kartu penjelasan dan tombol ke pengaturan sistem (RULE-P074) | Saklar notifikasi menyala; "Mulai pakai" atau "Nanti saja" membuka Beranda | Tidak berlaku: izin dan pengaturan perangkat |
| SCR-P18 Pengaturan | Tanpa spinner; data lokal | Tidak berlaku | `ErrorAlert` dengan "Coba lagi" bila data lokal gagal dibaca | Perubahan terlihat seketika | Tidak berlaku (Hapus akun mengikuti SCR-P20) |
| SCR-P21 Kontak bantuan | Tanpa spinner; salinan atau aset tampil seketika | Daftar tidak pernah kosong (aset bawaan) | `ErrorAlert` dengan "Coba lagi" bila salinan dan aset gagal dibaca; galat membuka telepon atau situs memuat nomor atau alamatnya | Penyegaran dari server mengganti daftar diam-diam | Daftar tersimpan tetap tampil; penyegaran dicoba lagi saat layar dibuka |

Komponen yang sudah dibangun: CMP-P04 `CategoryTile` (tanpa panah kecil dan tanpa intipan item berikutnya yang dirancang; baris dapat digulir), CMP-P05 `ProgressRing` (selain `ProgressBar`), CMP-P02 `AppChip`, CMP-P03 `TaskCard` (dengan `TaskCheckbox`, `TaskMetaChips`, `TaskOverdueRow`, dan bilah progres subtugas lewat `ProgressBar`), CMP-P07 `AppSegmentedControl`, CMP-P08 `AppBottomSheet`, CMP-P09 `AppConfirmDialog` (tanpa kata konfirmasi ketik; cukup untuk satu tugas), CMP-P10 `DateTimePill`, CMP-P18 `InputField`. `SurfaceCard` mendapat `onTap`. TASK-P035: CMP-P15 `SyncStatusChip` (latar `surfaceAlt`, ikon + teks `textSecondary`; galat server tampil "Menunggu sinkron", bukan merah), CMP-P16 `OfflineBanner`, CMP-P17 `PageIndicator` (titik 8dp, pil aktif 24dp, label "Langkah n dari N") dan varian segmen `StepProgressBar` (tiga segmen 4dp untuk Bagi dengan AI, TASK-P083). Selisih terhadap spesifikasi: prioritas dibedakan dengan teks, ikon bendera, dan latar (Tinggi `softPeach`, Sedang `softLavender`, Rendah `surfaceAlt`; mockup B; `softPeach` masih alias lavender sampai OQ-DP1) karena Lucide tidak punya ikon terisi; tombol "+" yang semula `FloatingActionButton.extended` kini berada di navigasi bawah. TASK-P072: CMP-P06 dibangun sebagai `AppBottomNavBar` (+ `AppNavItem`): empat item dan tombol "+" bulat 52dp di tengah; item aktif ikon dan label tebal `primary` dengan pil tint `brandSoft` 30% di belakang ikon; label menyusut (`FittedBox`) agar utuh pada teks 200%; bayangan atas `RbShadow.navBar`.

---

## 5. Inventaris Layar

**Selaras mockup (TASK-P083, RULE-P056):** layar yang dibangun tanpa mockup (label `[Assumption: tata letak sederhana, tanpa mockup ...]`) diselaraskan dengan mockup yang diserahkan founder, bertahap per kelompok di bawah. Selisih fitur dicatat di "Daftar Selisih Mockup" di `progress.md`; token tetap dari kode.

Kolom "Mockup" merujuk ke kelompok prompt Stitch (O: Onboarding, B: Beranda, A: Bagi dengan AI, J: Jadwal, F: Fokus, C: Catatan, P: Pengaturan dan tidur, E: Eisenhower dan Kanban, S: Statistik, X: Akun masuk, K: Akun dan kustomisasi, R: pencarian, Z: Kondisi khusus).

| ID | Layar | Akses | Rujukan | Fase | Mockup |
|---|---|---|---|---|---|
| SCR-P01 | Pembuka dan cek versi | Semua | FR-P052 | 1 | (RelaxMate) |
| SCR-P02 | Onboarding (4 slide) | Tamu | PRD 4 | 1 | O1-4 |
| SCR-P03 | Daftar, selaras mockup 5 (TASK-P083 kelompok X): judul "Buat akunmu" tanpa nama aplikasi di atasnya, keterangan, kolom "Nama panggilan", Email, Kata sandi, kotak syarat kata sandi ("Minimal 8 karakter" dengan lingkaran bercentang bila terpenuhi; tanpa baris huruf dan angka, OQ-P76), persetujuan "Aku setuju dengan Syarat & Ketentuan serta Kebijakan Privasi" (tautan tebal bergaris bawah, tiap tautan tombol 48dp), tombol "Buat akun", dan "Sudah punya akun? Masuk" di dasar layar; tanpa "atau" dan Google | Tamu | FR-P001 | 1 | 5 |
| SCR-P04 | Masuk (dan keadaan galat), selaras mockup 6 (TASK-P083 kelompok X): judul "Masuk ke Relaxplan" tanpa nama aplikasi di atasnya, keterangan "Satu akun untuk Relaxboss dan Relaxplan.", Email, Kata sandi, "Lupa kata sandi?" di kanan, tombol "Masuk", dan "Belum punya akun? Daftar" di dasar layar; tanpa "atau" dan Google | Tamu | FR-P001 | 1 | 6 |
| SCR-P05 | Lupa kata sandi | Tamu | FR-P001 | 1 | X4 |
| SCR-P06 | Cek email | Login | FR-P001 | 1 | X5 |
| SCR-P07 | Penyiapan (notifikasi dan jam tidur); mockup 7: saklar notifikasi dan jam tidur di dua kartu terpisah, "Kamu bisa mengubah ini di Pengaturan." tepat di bawah kartu, "Mulai pakai Relaxplan" dan "Nanti saja" di dasar layar | Login, sekali | FR-P011, FR-P025 | 1 (jam tidur: F2) | O5, 7 |
| SCR-P08 | Consent AI | Login | FR-P002 | 1 | (RelaxMate). Dibangun sebagai gerbang `AiConsentGate` (TASK-P022) di dalam alur Bagi dengan AI, bukan layar tersendiri: judul H1, teks dari server, "Setuju dan lanjut" (utama) dan "Nanti saja" (teks); tampilan sederhana `[Assumption]`. Status: memuat (indikator), galat (`ErrorAlert` + "Coba lagi"; offline memakai `errorOffline`), gagal mencatat (`ErrorAlert`, teks tetap). Dipasang di TASK-P050 |
| SCR-P09 | Beranda (dan keadaan kosong) | Login | FR-P007 | 1 | B1-2 |
| SCR-P10 | Tambah tugas (sheet) | Login | FR-P004 | 1 | B3 |
| SCR-P11 | Detail tugas | Login | FR-P004, P005 | 1 | J3 |
| SCR-P12 | Tugas (host tampilan, mulai dengan Daftar) | Login | FR-P007 | 1 | E (kerangka) |
| SCR-P13 | Bagi dengan AI: input | Login + consent | FR-P012 | 1 | A1 |
| SCR-P14 | Bagi dengan AI: memuat | Login | FR-P013 | 1 | A2 |
| SCR-P15 | Bagi dengan AI: pratinjau dan edit | Login | FR-P014 | 1 (bentrok: F2) | A3 |
| SCR-P16 | Bagi dengan AI: sukses dan batalkan | Login | FR-P015 | 1 | A4 |
| SCR-P17 | Bagi dengan AI: AI belum bisa | Login | FR-P013 | 1 | Z4 |
| SCR-P18 | Pengaturan | Login | FR-P051 | 1 | P1 |
| SCR-P19 | Ubah profil | Login | FR-P051 | 1 | K1 |
| SCR-P20 | Hapus akun | Login | FR-P003 | 1 | K4 |
| SCR-P47 | Ketentuan penggunaan dan Kebijakan privasi (teks dari aset; tanpa mockup) | Semua | FR-P003 | 1 | (tanpa mockup) |
| SCR-P21 | Kontak bantuan | Semua | FR-P050 | 1 | (RelaxMate) |
| SCR-P22 | Perbarui aplikasi | Semua | FR-P052 | 1 | (RelaxMate) |
| SCR-P23 | Kondisi khusus: offline, izin notifikasi, galat umum | Login | NFR-P05 | 1 | Z1-3 |
| SCR-P24 | Jadwal: minggu | Login | FR-P021 | 2 | J1 |
| SCR-P25 | Jadwal: bulan | Login | FR-P021 | 2 | J2 |
| SCR-P26 | Pilih tampilan (sheet) | Login | FR-P021 | 2 | J4 |
| SCR-P27 | Fokus: siap mulai | Login | FR-P023 | 2 | F1 |
| SCR-P28 | Fokus: timer berjalan | Login | FR-P023 | 2 | F2 |
| SCR-P29 | Fokus: istirahat | Login | FR-P024 | 2 | F3 |
| SCR-P30 | Fokus: ringkasan sesi | Login | FR-P023 | 2 | F4 |
| SCR-P31 | Pengaturan: tidur dan istirahat | Login | FR-P025 | 2 | P2 |
| SCR-P32 | Dialog bentrok jam tidur, selaras mockup 28 (TASK-P083 kelompok K): dialog radius 24 berisi kotak ikon bulan lavender, judul tengah "Ini sudah lewat jam tidurmu", kalimat "Tugas ini dijadwalkan pukul 22.30. Mau digeser supaya kamu tetap cukup istirahat?", tiga kartu pilihan (geser ke pagi dengan chip "Disarankan" dan pilihan awal; "Pindah ke slot lain" dengan keterangan; "Tetap pukul 22.30" dengan keterangan; kartu geser tidak tampil bila blok tidak muat), tombol "Terapkan pilihan", tautan "Kembali", kalimat "Kamu yang menentukan. Pengingat ini hanya saran.", lalu `LifestyleNote`. Mengetuk kartu hanya menyorot (terpilih = tepi tebal, latar lavender, centang); hasil baru berlaku saat "Terapkan pilihan"; "Kembali" atau ketuk luar = tidak ada yang tersimpan. Kata "besok" dan "sore ini ... slot kosong" dari mockup belum dipakai (OQ-P44). Tanpa merah `[Assumption: OQ-P73]` | Login | FR-P026 | 2 | P4 |
| SCR-P33 | Notifikasi (kotak masuk), selaras mockup 27 (dikonfirmasi founder 2026-12-15): kepala dengan tombol kembali berlingkaran, judul, dan "Tandai semua dibaca" (hanya bila ada yang belum dibaca); tab "Semua \| Tugas \| Istirahat"; bagian per hari "Hari ini", "Kemarin", atau tanggal (mengikuti jam awal hari); baris `NotificationRow` yang digeser untuk Tunda dan Hapus; kalimat penutup "Itu semua untuk saat ini. Kamu hebat.", catatan retensi 30 hari, dan `LifestyleNote` bila ada pengingat tidur; sheet Tunda (10 menit, 1 jam, besok pagi); dibuka dari lonceng di bar atas Beranda | Login | FR-P027 | 2 | P3 |
| SCR-P34 | Pencarian (hasil dan kosong); dibangun sederhana di TASK-P080 `[Assumption: tanpa mockup R2-3]`: isian di atas, hasil `TaskCard` langsung saat mengetik, dengan jumlah hasil dan grup Selesai terbuka; dibuka dari kaca pembesar di Beranda (sebaris status sinkron) dan di bar atas Tugas | Login | FR-P027 | 2 | R2-3 |
| SCR-P35 | Catatan: daftar | Login | FR-P030 | 3 | C1 |
| SCR-P36 | Catatan baru | Login | FR-P030 | 3 | C2 |
| SCR-P37 | Detail catatan | Login | FR-P030 | 3 | C3 |
| SCR-P38 | Tracker belajar | Login | FR-P031 | 3 | C4 |
| SCR-P39 | Statistik: ringkasan | Login | FR-P033 | 3 | S1 |
| SCR-P40 | Statistik: waktu fokus | Login | FR-P033 | 3 | S2 |
| SCR-P41 | Statistik: tidur | Login | FR-P033 | 3 | S3 |
| SCR-P42 | Rekap minggu | Login | FR-P033 | 3 | S4 |
| SCR-P43 | Kategori saya dan Kategori baru | Login | FR-P034 | 3 | K2-3 |
| SCR-P44 | Eisenhower dan penilaian Penting dan Mendesak | Login | FR-P040 | 4 | E1-2 |
| SCR-P45 | Kanban dan Pindahkan tugas | Login | FR-P041 | 4 | E3-4 |
| SCR-P48 | Tema (`/settings/theme`, mockup 37; sebelumnya tertulis SCR-P38 di progress, bentrok dengan Tracker belajar): kartu pratinjau, enam pilihan, Terapkan tema | Login | FR-P036 | 3 | 37 |

---

## 6. Catatan Membangun dari Mockup

Perubahan yang berlaku saat membangun dari mockup Stitch:

- **Urutan awal:** Onboarding slide 1 sampai 4, lalu Daftar atau Masuk, lalu Penyiapan, lalu Beranda. "Lewati" di slide menuju Daftar atau Masuk. Slide ke-5 di mockup (penyiapan) menjadi SCR-P07 setelah akun ada.

**Dibangun (TASK-P035)** `[Assumption: tata letak sederhana, tanpa mockup O1-O4]`: **Onboarding (SCR-P02,** rute `/welcome`**):** baris atas berisi nama aplikasi dan "Lewati" (tidak ada di slide terakhir); slide dapat digeser, masing-masing berisi wadah ilustrasi sementara (lingkaran `softLavender` 160dp dengan ikon Lucide, disembunyikan dari TalkBack), judul H1, dan keterangan dari bank teks; `PageIndicator` di bawahnya; tombol "Lanjut", dan di slide terakhir "Buat akun" (ke Daftar) serta "Saya sudah punya akun" (ke Masuk). "Lewati" menuju Masuk (layar Masuk punya tautan Daftar). Tampil sekali per perangkat untuk tamu; teks hukum dan Kontak bantuan tetap terbuka. Isi slide dapat digulir untuk skala teks 200%; "Lanjut" berpindah tanpa animasi bila pengurangan gerak aktif. Selisih: tanpa latar gradien (aset `bg-gradient.png` belum ada di repo) dan tanpa keterangan berkurung siku pada placeholder. Slide 3 dan 4 menggambarkan fitur Fase 2 (OQ-P28).

**Didesain ulang (TASK-P083 kelompok O, ulang; mockup Onboarding ulang 2026-12-15)** `[Verified: dikonfirmasi founder 2026-12-15; ilustrasi panel P155 menunggu uji]`: baris atas berisi nama "Relaxplan" sebagai teks (tanpa logo) dan "Lewati"; tiap slide berisi panel berwarna (radius 24, 1:1; lavender, langit, mint, persik) dengan ilustrasi berkode (slide 1 tiga tugas dan satu selesai, slide 2 Saran AI lima hari, slide 3 cincin timer dan dua pengingat, slide 4 bulan, pengingat, dan kalimat penyemangat), dekoratif dan tak dibaca TalkBack. Tiap ilustrasi memutar satu adegan sekali (bukan loop) saat slide muncul (TASK-P155, OQ-P75); tanpa keterangan "[ilustrasi: ...]". Judul dan keterangan rata kiri di tengah sisa ruang di bawah panel, lalu penanda langkah dan tombol "Lanjut". Slide terakhir tetap memakai "Buat akun" dan "Saya sudah punya akun" walau mockup menampilkan "Lewati" dan "Lanjut" (OQ-P45). Tampilan O1 s.d. O4 sebelumnya (logo) digantikan.

**SCR-P07 diselaraskan dengan mockup O5 (TASK-P083)** `[Verified: mockup founder; belum diuji di perangkat]`: lingkaran ikon lonceng (`surfaceAlt`, 56dp) di atas judul "Siapkan pengingatmu" dan penjelasan, rata kiri (hanya saat pertama kali; saat dibuka dari Pengaturan tetap `AppBar` "Pengingat"); satu `SurfaceCard` berisi dua `SetupRow` (kotak ikon pastel, judul, satu kalimat penjelasan, kontrol di kanan): **"Izinkan notifikasi"** dengan `Switch` (keterangan "Untuk pengingat tugas, jeda fokus, dan istirahat") dan **"Jam tidur"** (keterangan "Target tidur 8 jam", pil jam `SetupBedtimePill` dengan panah yang membuka pemilih jam sistem; baris disembunyikan bila pengaturan belum terbaca). Saklar tidak dapat mencabut izin dari aplikasi: saat sudah menyala atau pernah ditolak, mengetuknya membuka pengaturan sistem; setelah ditolak tampil penjelasan "Notifikasi belum menyala..." dan tombol "Buka pengaturan notifikasi" (bukan galat, RULE-P074). Di bawah kartu tetap ada kalimat "Boleh diisi nanti...", `LifestyleNote` (RULE-P046), kartu "Pengingat tepat waktu", dan panduan penghemat baterai (OQ-P46: tidak ada di mockup). "Kamu bisa mengubah ini di Pengaturan.", "Mulai pakai Relaxplan", dan "Nanti saja" menempel di dasar layar bila isi pendek dan ikut tergulir bila isi panjang atau teks 200%. Stepper target tidur tidak lagi di layar ini (ada di SCR-P31).

**SCR-P07 kunjungan pertama mengikuti mockup 7 penuh (2026-12-23, menutup OQ-P46)** `[Unverified]`: hanya dua kartu, kalimat Pengaturan, dan dua tombol (tanpa catatan medis, keputusan founder 2026-12-23). Kartu alarm tepat waktu, panduan baterai, dan kalimat "Boleh diisi nanti..." hanya tampil saat dibuka dari Pengaturan.

**Dibangun (TASK-P021)** `[Assumption: tata letak sederhana, tanpa mockup X1-X5]`: `AuthPage` (nama aplikasi, judul H1, keterangan, isi yang dapat digulir; tombol kembali bila layar dibuka di atas layar lain). **Masuk (SCR-P04):** email, kata sandi (`PasswordField` dengan tombol tampilkan, 48dp), tautan "Lupa kata sandi?", tombol "Masuk", tautan "Daftar"; galat berupa kartu `ErrorAlert` netral (bukan merah, RULE-P052) atau teks di bawah kolom; pesan "Sesimu sudah berakhir..." atau pesan akun nonaktif tampil di atas formulir. **Daftar (SCR-P03):** nama, email, kata sandi, kotak persetujuan Ketentuan dan Privasi (wajib), "Buat akun". **Lupa kata sandi (SCR-P05):** email lalu "Kirim tautan"; sesudahnya kartu "Cek emailmu" dengan tombol "Kembali ke Masuk" (respons server selalu sama). **Cek email (SCR-P06):** kartu berisi email tujuan, "Saya sudah verifikasi", "Kirim ulang email", "Keluar"; peringatan bila email verifikasi gagal terkirim saat daftar. Selama belum terverifikasi hanya layar ini yang tersedia. Beranda mendapat sapaan "Halo, {nama}" dan menu akun sementara (TASK-P024; sebelumnya tombol ikon "Keluar") sampai Pengaturan (TASK-P053). Status layar: memuat = tombol "Memproses..." dan nonaktif; offline = pesan `errorOffline` pada kartu galat; kosong tidak berlaku.
- **Tombol "Lanjutkan dengan Google"** dihapus (PRD Non-goals).
- **Pratinjau Bagi dengan AI pada Fase 1** menampilkan porsi dan estimasi menit per hari tanpa jam dan tanpa chip "Bentrok" (A-DP2). Diwujudkan di TASK-P051: `DayPlanCard` dengan stepper porsi (langkah 5 titik), "Pindahkan ke hari lain", dan "Hapus hari"; status total 100% memakai ikon dan teks, bukan merah; hari dilewati semula hanya hitungan teks; kartu "Hari istirahat" dibuat di TASK-P083 kelompok A (mockup 11).
- **Kategori** berwarna berbeda sejak TASK-P138; ikon dan teks tetap menjadi pembeda utama (OQ-DP1 diputuskan).
- **Navigasi bawah** (diputuskan 2026-12-13, OQ-DP2): mengikuti desain Stitch, lima posisi: Beranda, Jadwal, "+", Fokus, Catatan. **Dibangun di TASK-P072** `[Assumption, OQ-P40]`: bar hanya tampil di empat layar tab (Beranda, Jadwal, Fokus, Catatan); layar lain (Detail tugas, Pengaturan, Pencarian, Bagi dengan AI, Notifikasi) dibuka di atasnya dan menutup bar. Sebelum layarnya ada: Jadwal membuka layar Tugas (sampai P073) dan Catatan menampilkan keadaan kosong "Segera hadir" (sampai Fase 3; rilis menunggu semua fitur, jadi pengguna tidak melihatnya). Pengaturan tidak masuk navigasi (tetap di bar atas Beranda). Tombol "Tambah tugas" mengambang di Beranda dan Tugas serta ikon timer di bar atas Beranda dihapus karena digantikan "+" dan tab Fokus. Layar Tugas tanpa panah kembali bila menjadi tab.
- **Warna dan ukuran** mengikuti bagian 2, bukan nilai di mockup.
- **Teks tugas tertaut ke Detail tugas** dan notifikasi membuka rute dalam aplikasi (Architecture 6.3).

---

## 7. Spesifikasi Layar Utama

### SCR-P09 Beranda
**Dibangun (TASK-P034)** `[Assumption: tata letak sederhana mengikuti urutan di bawah]`: sapaan "Halo!" (tanpa nama sampai masuk dan profil ada) dengan tanggal "hari" tampilan di atasnya; kartu progres harian (cincin, "n/m tugas hari ini", satu kalimat hangat; hanya bila ada tugas bertenggat hari ini); "Sedang dikerjakan" (carousel kartu pastel menurut kategori, hanya bila ada); baris `CategoryTile` yang membuka layar Tugas terfilter (hanya bila ada kategori); "Tugas hari ini" dengan tautan "Lihat semua" ke layar Tugas, `AppSegmentedControl` (Belum, Dikerjakan, Selesai), dan daftar `TaskCard`. Tugas terlambat ikut di tab Belum dengan penanda netral (RULE-P052). Tombol Tambah tugas berupa `FloatingActionButton.extended`. `AiHintCard` (CMP-P11, TASK-P050) kini ada di bawah kartu progres: judul "Tugas menumpuk?", satu kalimat, tombol "Bagi dengan AI" yang membuka SCR-P13. Belum ada: avatar, lonceng, dan navigasi bawah (`SyncStatusChip` sejak TASK-P035). Di flavor dev tanpa kategori tampil tombol kategori contoh.

**Selaras mockup B (TASK-P083, kelompok B)** `[Assumption: perilaku elemen baru, OQ-P47, OQ-P48]`: bar atas berisi tanggal dan sapaan di kiri, lalu ikon kilau (membuka Bagi dengan AI), lonceng, dan avatar huruf awal di lingkaran lavender (membuka Pengaturan; ikon gerigi dihapus). Kartu progres: teks "n/m tugas hari ini" dan kalimat hangat di kiri, cincin di kanan. `AiHintCard` satu baris: ikon di lingkaran putih, judul dan kalimat, tombol "Bagi dengan AI" di kanan (turun ke bawah teks pada skala teks > 130%). "Sedang dikerjakan": kartu pastel dengan chip kategori dan tombol putar bulat di baris atas (membuka Fokus untuk tugas itu), judul, lalu bilah progres subtugas dengan persentase. Baris `CategoryTile` tanpa judul yang terlihat. "Tugas hari ini" dengan ikon daftar di kanan (Lihat semua), `AppSegmentedControl` berlabel jumlah ("Belum 3", "Dikerjakan 2", "Selesai 1"), daftar `TaskCard` ringkas (tenggat hari ini "Hari ini" atau jam saja; terlambat "Terlambat n hari" tanpa tanggal, tautan "Geser jadwal?" bergaris bawah), dan baris lipat "Selesai (n)" di bawah tab Belum dan Dikerjakan. Chip lampiran pada kartu tugas belum ada (Fase 3). Tombol cari, `SyncStatusChip`, `OfflineBanner`, dan kartu pengingat tetap ada walau tidak di mockup.

**Selaras mockup 7, Beranda kosong (TASK-P083, kelompok T)** `[Assumption: OQ-P49]`: bila daftar hari ini kosong, `ProgressCard` tetap tampil ("0/0 tugas hari ini", cincin 0%, "Hari yang tenang. Mulai dari satu langkah kecil."); `AiHintCard`, judul "Tugas hari ini", dan tab status disembunyikan; di bawah kartu progres tampil `HomeEmptyView`: panel pastel radius 24 berisi ikon buku di lingkaran putih (dekoratif), "Belum ada tugas hari ini", "Santai dulu, atau tambahkan yang pertama.", tombol utama "Tambah tugas", dan tombol garis "Bagi dengan AI" berikon kilau. Ubin kategori tetap tampil bila ada tugas di kategori mana pun, dan hilang hanya saat belum ada tugas sama sekali. Tombol cari, chip sinkron, banner offline, dan kartu pengingat tetap seperti biasa (OQ-P48).

**Selaras mockup 8, 9, 45 (2026-12-23)** `[Unverified]`: bar atas berisi tanggal dan nama, avatar, gerigi, lonceng; banner offline satu baris; kolom cari; kartu "Hari ini" ("n dari m", cincin, tugas berikutnya); "Ringkasan minggu ini" (fokus, rata-rata tidur, selesai, catatan); "Tugas hari ini" berupa baris (hanya yang belum selesai) dengan "Lihat semua". Filter status dan chip kategori dihapus dari Beranda; ilustrasi kosong diganti ikon tambah. Menggantikan uraian di atas.

**Rancangan awal:**
Bar atas: keterangan tanggal kecil + "Halo, {nama}" (H2); lonceng (Fase 2) hanya bila fiturnya ada; avatar membuka Pengaturan. Isi, atas ke bawah: kartu progres harian (cincin + "n/m tugas hari ini" + satu kalimat afirmasi), `AiHintCard`, "Sedang dikerjakan" (carousel kartu pastel dengan bilah progres), baris `CategoryTile`, "Tugas hari ini" dengan `AppSegmentedControl` (Belum, Dikerjakan, Selesai) dan daftar `TaskCard`, grup "Selesai" terlipat. Keadaan kosong memakai `EmptyState` dengan dua aksi ("Tambah tugas", "Bagi dengan AI"). `SyncStatusChip` kecil di bar atas.

### SCR-P10 Tambah tugas
**Dibangun (TASK-P032):** juga memuat Deskripsi (FR-P004) dan, pada mode ubah, Status (Belum, Dikerjakan, Selesai) dan "Hapus tugas" dengan konfirmasi. "Bagi dengan AI" (P050) dan lampiran (Fase 3) belum ada. Subtugas dikelola di Detail tugas (SCR-P11), bukan di sheet ini `[Assumption]`: tugas baru dibuat dulu, lalu subtugas ditambahkan di Detail. Mengetuk kartu tugas membuka Detail (P033); formulir ini dibuka dari tombol "Ubah tugas" di Detail dan dari "Geser jadwal?".

Sheet: Nama tugas, Kategori (chip), Prioritas (3 chip), Tanggal dan Jam (`DateTimePill`), Estimasi, Tambah subtugas, Lampirkan file (Fase 3), aksi sekunder "Bagi dengan AI", utama "Simpan tugas". Validasi di klien hanya untuk kemudahan (RULE-P023).

**Selaras mockup 8 (TASK-P083, kelompok T)** `[Assumption: OQ-P50, OQ-P51]`: urutan atas ke bawah: Nama tugas; Kategori (chip kategori, lalu "Tanpa kategori"); Prioritas (chip berlatar: Tinggi peach, Sedang lavender, Rendah abu muda; terpilih berlatar lavender dengan tepi dan centang); dua `DateTimePill` sama lebar tanpa judul dan tanpa panah ("Jumat, 4 Des", "16.00") dengan "Hapus tenggat" di bawahnya bila tanggal ada; "+ Tambah subtugas" (hanya formulir tambah; isian, tombol "Tambah", dan daftar sementara bertombol hapus); baris lipat "Detail lainnya" (Blok waktu, Estimasi, Deskripsi; terlipat pada tambah, terbuka bila sudah ada isinya); saat ubah, Status; tombol garis "Bagi dengan AI" dengan keterangan "Pilih rentang waktu dan AI membagi tugasnya." (hanya tambah tanpa isian awal); lalu "Simpan tugas" (dan "Hapus tugas" saat ubah). "+ Lampirkan file" di mockup belum dibangun (Fase 3).

**Dibangun (TASK-P072)** `[Assumption: tata letak sederhana]`: bagian "Blok waktu (opsional)" di bawah baris tenggat, hanya bila tanggal terisi: satu kalimat bantu, dua `DateTimePill` "Jam mulai" dan "Jam selesai" (pemilih jam sistem, nilai tampil `09.00`), dan "Hapus blok waktu" bila ada isi. Galat (jam selesai tanpa jam mulai, atau tidak setelah jam mulai) tampil di bawah pil dengan ikon dan teks `danger` seperti galat kolom lain. Menghapus tenggat ikut mengosongkan blok.

### SCR-P11 Detail tugas
**Dibangun (TASK-P033)** `[Assumption: tata letak sederhana, tanpa mockup J3]`: bar atas (kembali, "Detail tugas", tombol pensil "Ubah tugas"); judul (H2, dicoret bila selesai); baris chip meta (kategori, prioritas, Dikerjakan, tenggat, estimasi) dan penanda terlambat dengan "Geser jadwal?"; Deskripsi bila ada; Status lewat `AppSegmentedControl` (Belum, Dikerjakan, Selesai); lalu bagian Subtugas: judul dengan hitungan "n/m", bilah progres, daftar dalam `SurfaceCard` (kotak centang, nama, tombol hapus berarea 48dp), dan isian "Tambah subtugas" dengan tombol "Tambah". Pada 20 subtugas isian diganti keterangan batas. Menghapus subtugas langsung berlaku dengan `Snack` tanpa "Batalkan" (TL-P19). Lampiran (Fase 3), waktu fokus (Fase 2), dan kolaborasi (TL-P07) belum ada.

### SCR-P13 s.d. P17 Bagi dengan AI
Langkah 1 dari 3 input (nama, kategori, mulai, deadline, waktu per hari, hari dilewati, catatan); langkah 2 pratinjau berisi `DayPlanCard` dan tombol "Terapkan" dan "Susun ulang"; langkah 3 sukses dengan "Lihat jadwal", "Kembali ke Beranda", dan "Batalkan" (10 detik). Label "Saran AI" selalu terlihat. Tanpa nama teori dan tanpa klaim (OQ-P1 diputuskan 2026-12-10); hanya teks netral "Dibagi rata ke hari-hari yang tersedia". Bila AI gagal: SCR-P17 (input tetap, "Coba lagi", "Atur jadwal sendiri"). Hasil terapan menjadi tugas per hari (OQ-P10).

**Dibangun (TASK-P050)** `[Assumption: tata letak sederhana, tanpa mockup A1, A2, Z4]`: `AppBar` "Bagi dengan AI" dengan tombol kembali, di dalam gerbang consent (SCR-P08). **SCR-P13 (input):** kalimat pengantar; Nama tugas; Kategori (chip); Tanggal mulai dan Tenggat (`DateTimePill`); Waktu per hari (menit); Hari yang dilewati (tujuh chip Sen sampai Min, terpilih = dilewati, label pembaca layar "Lewati hari Senin"); Catatan opsional; satu kalimat "Hanya isian di formulir ini yang dikirim untuk disusun AI."; tombol "Buat pembagian". Galat tampil di bawah kolomnya dan ringkasan "Ada isian yang perlu dicek, ya." di atas tombol. **SCR-P14 (memuat):** indikator dan "Sedang menyusun jadwalmu" (liveRegion). **SCR-P17 (AI belum bisa):** ikon di lingkaran pastel, "AI belum bisa menyusun jadwal", pesan (server untuk 429, teks bank untuk lainnya), "Coba lagi" (tidak untuk jatah harian habis), "Atur jadwal sendiri", "Ubah isian"; warna netral. **Hasil sementara:** daftar baca-saja (`SurfaceCard` per hari) sampai pratinjau SCR-P15 dibangun di TASK-P051; label "Saran AI" hanya bila teks memang dari AI. Pintu masuk: `AiHintCard` di Beranda dan tombol "Bagi dengan AI" (sekunder, di bawah "Simpan tugas") pada formulir tambah tugas, yang membawa nama, kategori, dan tenggat. Status layar: memuat = SCR-P14 (permintaan) atau indikator gerbang; kosong = tidak berlaku; galat = kolom, SCR-P17, atau `ErrorAlert` di gerbang; sukses = hasil; offline = SCR-P17 "Bagi dengan AI butuh internet."

**Dibangun (TASK-P052)** `[Assumption: tata letak sederhana]`: **SCR-P15** mendapat teks sisa jatah ("Sisa jatah Bagi dengan AI hari ini: n kali.") dan tombol "Terapkan" (utama; mati bila total bukan 100%) di atas "Ubah isian"; kegagalan Terapkan tampil sebagai `ErrorAlert` netral. **SCR-P16 (sukses):** ikon centang di lingkaran pastel, "Jadwalmu sudah dibuat", "n tugas sudah masuk ke daftarmu.", sisa jatah, "Lihat tugas" (pengganti "Lihat jadwal" sampai Fase 2), "Kembali ke Beranda", dan "Batalkan (n detik)" yang hilang setelah 10 detik; berhasil dibatalkan kembali ke pratinjau dengan Snack. **SCR-P17:** untuk batas per menit "Coba lagi" mati dengan hitung mundur "Coba lagi dalam n detik"; untuk jatah harian habis tampil "Jatahnya kembali sekitar n jam lagi." Semua status memakai ikon dan teks, bukan merah (RULE-P052).

**Selaras mockup 9 (TASK-P083, kelompok A)** `[Verified: dikonfirmasi founder 2026-12-14]`: **SCR-P13 (input):** kepala dengan tombol kembali, judul, "Langkah 1 dari 3" di kanan, dan tiga segmen (CMP-P17 varian segmen `StepProgressBar`; langkah 2 dan 3 dipakai pratinjau dan sukses, memuat dan gagal tetap langkah 1); Nama tugas; Kategori (chip, "Tanpa kategori" paling akhir); dua pil tanggal sebaris berlabel "Mulai" dan "Deadline" ("Kam, 3 Des", tanpa panah); "Waktu per hari" sebagai stepper bulat ("2 jam", langkah 15 menit, 15 menit sampai 12 jam, bawaan 1 jam) dengan keterangan "Perkiraan waktu yang bisa kamu sisihkan."; "Hari yang dilewati" sebagai tujuh lingkaran dengan centang pada hari terpilih dan keterangan "Misalnya hari kegiatan organisasi atau hari libur."; "Catatan (opsional)"; kalimat privasi; tombol "Buat pembagian" berikon kilau menempel di bawah layar bersama ringkasan galat. Token: `RbSize.stepSegmentHeight`, `iconTiny`, dan `circleButton` (lingkaran hari dan tombol stepper).

**Selaras mockup 10 (TASK-P083, kelompok A, mockup A2)** `[Assumption: belum diuji founder]`: **SCR-P14 (memuat):** kepala langkah 1 dari 3 tetap tampil; panel pastel radius 24 (`softLavender`) berisi lingkaran putih dengan ikon AI; judul "Sedang menyusun jadwalmu" dan keterangan "Sebentar ya, kami membagi tugas dengan porsi yang nyaman." di tengah (liveRegion); tiga baris kerangka statis (kartu `surfaceAlt`, dua batang teks, satu pil); tombol teks "Batal" menempel di bawah layar (>= 48dp). Spinner lingkaran diganti panel dan kerangka (sesuai bagian status "Memuat: skeleton sebentuk konten"). **Batal** (perilaku baru, OQ-P54): kembali ke formulir (langkah 1) dengan isian utuh; jawaban permintaan yang sudah terkirim dibuang saat tiba, sukses maupun galat. **Tidak dibangun:** keterangan placeholder "[Animasi: AI menyusun jadwal]" di mockup; panel dan kerangka tidak bergerak karena `flutter_animate` belum ada di proyek (Architecture 12; OQ-P54).

**Selaras mockup 11 (TASK-P083, kelompok A, mockup A3)** `[Verified: dikonfirmasi founder 2026-12-14]`: **SCR-P15 (pratinjau):** kepala berjudul "Pratinjau jadwal" dengan "Langkah 2 dari 3"; panel `softLavender` berisi chip "Saran AI" (hanya bila judul memang dari AI), nama tugas, dan "n hari · n bagian · sekitar X per hari"; kalimat pengantar "Kamu bisa mengubah porsi atau memindahkan hari sebelum menerapkan."; garis waktu dengan rel di kiri; **CMP-P12** tertutup memuat "Kam, 3 Des · 20%", "± 2 jam", judul, dan tombol ubah (ikon pensil); terbuka (satu kartu sekaligus, tepi `primary`) memuat deskripsi AI, stepper porsi, "Pindahkan ke hari lain", dan "Hapus hari"; hari yang dilewati tampil di urutan tanggalnya sebagai kartu "Hari istirahat" (`softMint`, ikon bulan, "Dilewati sesuai pilihanmu."); di bawah daftar: status total, "Ratakan porsi", catatan "Metode: dicicil bertahap, supaya tugas tidak menumpuk di hari terakhir.", dan sisa jatah; "Terapkan" dan "Susun ulang" menempel di bawah layar. Perkiraan waktu mengikuti porsi saat disunting (OQ-P55d). **Tidak dibangun:** pegangan seret di tiap kartu (TL-P42) dan baris "Bentrok: ..." dengan "Atur ulang" (OQ-P42e, OQ-P55c). Teks "Tugas baru dibuat setelah kamu menekan Terapkan." dihapus (digantikan kalimat pengantar).

**Selaras mockup 12 (TASK-P083, kelompok A, mockup A4)** `[Assumption: belum diuji founder]`: **SCR-P16 (sukses):** kepala langkah 3 dari 3 (tiga segmen terisi); penanda sukses berupa kotak mint radius 24 berisi centang dengan dua titik hias; judul "Jadwal berhasil ditambahkan" dan keterangan "n bagian tugas sudah masuk ke daftar dan jadwalmu."; kartu putih berisi baris bertitik "Kam, 3 Des · judul" (dua baris pertama, lalu "+n lainnya" bila lebih dari tiga bagian); di bawah layar: "Lihat jadwal" (utama, membuka Jadwal minggu), "Kembali ke Beranda" (tombol teks), "Batalkan" (tautan bergaris bawah), dan keterangan "Kamu bisa membatalkan dalam n detik." dengan hitung mundur; keduanya hilang setelah 10 detik. Teks sisa jatah dipertahankan di bawah kartu. Rincian di Architecture 6.42; perilaku di OQ-P56.

### SCR-P18 Pengaturan
Kartu profil, lalu `SettingsGroup`: Pengingat (Notifikasi, Tidur dan istirahat [F2], Fokus dan jeda [F2], Kebiasaan sehat [F3]), Tampilan dan tugas (Tampilan jadwal, Cara menilai prioritas, Kategori saya [F3]), Akun (Bantuan dan umpan balik, Kontak bantuan, Tentang Relaxplan, Keluar), lalu "Hapus akun" (satu-satunya elemen berwarna `danger`).

**Dibangun (TASK-P053)** `[Assumption: tata letak sederhana, tanpa mockup P1 dan K1]`: `AppBar` "Pengaturan" dengan tombol kembali; isi dapat digulir. Dari atas: kartu profil (ikon akun dalam lingkaran pastel, nama, email; hanya baca, OQ-P25), kelompok **Pengingat** (Izin notifikasi dan baterai membuka SCR-P07; Waktu pengingat tenggat membuka sheet kotak centang "1 hari sebelum", "1 jam sebelum", "Saat tenggat" dan selisih lain yang sudah ada; saklar "Sembunyikan judul di notifikasi" (TASK-P063: notifikasi berjudul netral)), kelompok **Tampilan dan tugas** (Jam awal hari membuka sheet pilihan 00.00 s.d. 06.00; Tampilan awal berupa baris informasi "Daftar" tanpa panah), kelompok **Akun** (Ketentuan penggunaan, Kebijakan privasi, Tentang Relaxplan berupa sheet versi, Keluar), lalu kartu terpisah "Hapus akun" (satu-satunya elemen berwarna `danger`). Belum ada: Kontak bantuan (TASK-P054), Bantuan dan umpan balik (OQ-P26), tidur dan istirahat, Fokus dan jeda, Kebiasaan sehat, Cara menilai prioritas, Kategori saya, Hubungkan Relaxmate (fase berikutnya). Pintu masuk: ikon Pengaturan di bar atas Beranda (menggantikan menu akun sementara; avatar menyusul bila ada foto). Status layar: memuat = kosong sesaat (data lokal); kosong = tidak berlaku; galat membaca = `ErrorAlert` "Pengaturan belum bisa dibuka. Coba lagi, ya." dengan "Coba lagi"; sukses = perubahan langsung terlihat; gagal menyimpan = `Snack` "Belum bisa menyimpan. Coba lagi, ya."; offline = tidak berlaku (lokal).

### SCR-P21 Kontak bantuan
**Dibangun (TASK-P054)** `[Assumption: tata letak sederhana, tanpa mockup]`: `AppBar` "Kontak bantuan"; satu kalimat pengantar; satu `SurfaceCard` per kontak (nama, label contoh bila `dummy`, keterangan, nomor yang dapat diseleksi, keterangan ekstensi, tombol "Telepon" dan "Buka situs"); di bawahnya `LifestyleNote` (ikon info + catatan dari bank teks). Warna netral, tanpa merah. Tanpa spinner; galat baca memakai `ErrorAlert` dengan "Coba lagi"; offline menampilkan daftar tersimpan. Pintu masuk: baris pertama kelompok Akun di SCR-P18.

### SCR-P22 Perbarui aplikasi
**Dibangun (TASK-P023)** `[Assumption: tata letak sederhana; repo RelaxMate sebagai acuan tidak tersedia]`: satu layar penuh tanpa `AppBar` dan tanpa tombol kembali: `EmptyState` (ikon unduh, judul "Perbarui aplikasi", pesan untuk memasang versi terbaru tanpa menghapus aplikasi dulu) dan satu tombol "Cek lagi". Dapat digulir agar utuh pada skala teks 200%. Tombol menuju toko belum ada (TL-P23).

### SCR-P20 Hapus akun dan SCR-P47 teks hukum
**Diubah (TASK-P110, mockup 42):** SCR-P20 tampil sebagai dialog di atas layar asal: ikon peringatan, judul, teks peringatan, kolom "Ketik hapus untuk melanjutkan", kolom kata sandi, "Batal" (utama), lalu "Hapus akun" (garis `danger`). Keterangan di bawah ini yang menyebut `AuthPage` sudah tidak berlaku.

**Dibangun (TASK-P024)** `[Assumption: tata letak sederhana, tanpa mockup K4]`: **Hapus akun (SCR-P20)** memakai `AuthPage` (tombol kembali, judul "Hapus akunmu?"): teks peringatan dari bank teks, satu baris keterangan bahwa butuh internet dan tugas di HP ikut terhapus, kolom "Ketik hapus untuk melanjutkan", kolom kata sandi (`PasswordField`), tombol "Hapus akun" berlatar `danger` (nonaktif sampai kedua kolom terisi, "Memproses..." saat berjalan), dan "Batal". Tombol ini bersama teks "Hapus akun" di menu akun adalah elemen berwarna `danger` di alur ini. **Teks hukum (SCR-P47)**: `AppBar` kosong dengan tombol kembali, judul H1, judul bagian (H3, header semantik), paragraf, dan butir; dapat digulir. Pintu masuk: baris "Hapus akun" di Pengaturan (SCR-P18, sejak TASK-P053; sebelumnya menu akun sementara di Beranda), tombol "Hapus akun" di Cek email, tautan teks hukum di Daftar dan di Pengaturan.

### SCR-P27 s.d. P30 Fokus (Fase 2)
Layar timer dan istirahat berada di tab Fokus (navigasi bawah tetap tampil sejak TASK-P072, OQ-P40; tombol tutup tetap ada). Timer dihitung dari cap waktu (ADR-P07). Istirahat memakai latar `softMint`/pastel dengan tiga `BreakReminderCard` bersifat opsional dan teks "Kamu bebas melanjutkan kapan saja."

**Dibangun (TASK-P075)** `[Assumption: tata letak sederhana, tanpa mockup F1, F2, F4]`: `AppBar` "Fokus" dengan tombol tutup (X; menutup tidak menghentikan sesi), isi di tengah dan dapat digulir, tombol utama di dasar. **SCR-P27:** "Satu sesi, n menit" (n dari pengaturan Pomodoro), "Pilih satu hal kecil, lalu mulai pelan-pelan.", kartu tugas opsional ("Tanpa tugas" dengan "Pilih tugas"; bila terikat: judul, "Ganti tugas", "Lepas tugas"; pemilih berupa `AppBottomSheet` berisi tugas belum selesai), "Mulai fokus". **SCR-P28:** cincin 260dp (`FocusTimerDial`: lintasan `border`, isian `primary` bertambah seiring waktu, `mm:ss` bergaya `timer` di tengah), "Pelan-pelan saja, kamu sedang melangkah.", kartu tugas (hanya baca), "Hentikan sesi" (tombol sekunder, tanpa dialog). **SCR-P30:** lingkaran `softMint` 88dp berisi centang, judul "Sesi selesai, kerja bagus!" atau (dihentikan lebih awal) "Sesi dihentikan" dengan isi "Tidak apa-apa. Langkah kecil tetap berarti.", "Fokus selama n menit", kartu tugas, "Selesai" dan "Mulai sesi lagi". Status layar: memuat = tidak ada (data lokal); kosong = tidak berlaku; galat = Snack "Belum bisa memulai" atau "Belum bisa menyimpan sesi"; offline = tidak berlaku. Pembaca layar mendengar sisa menit, bukan tiap detik. Belum ada: tombol putar kecil di `TaskCard` (CMP-P03; tidak termasuk cakupan TASK-P072, OQ-P40e) dan SCR-P29 (istirahat, TASK-P076). Pintu masuk: tombol "Mulai fokus" di Detail tugas dan tab Fokus (ikon timer di bar atas Beranda dihapus di TASK-P072).

**Selaras mockup 20 (TASK-P083)** `[Verified]`: SCR-P30 sesi fokus memakai X dan gerigi tanpa judul, ikon centang pada kotak mint, tiga kartu angka, kartu tugas berprogres, tautan "Mulai istirahat", "Sesi berikutnya", dan "Kembali ke Beranda".

**Dibangun (TASK-P076)** `[Assumption: tata letak sederhana, tanpa mockup F3]`: **SCR-P29** memakai latar dan bar atas `softMint`; judul bar "Istirahat singkat" (atau "Istirahat panjang" setelah sesi fokus terakhir siklus); cincin timer yang sama dengan SCR-P28; "Waktunya jeda sebentar" / "Pilih satu hal kecil untuk dirimu."; tiga `BreakReminderCard` (CMP-P22: kotak ikon pastel 40dp sky, lavender, dan peach, judul, satu baris keterangan, kotak centang bulat; hanya penanda tampilan dan boleh diabaikan); "Kamu bebas melanjutkan kapan saja."; `LifestyleNote` (RULE-P046); "Lanjut fokus" (utama) dan "Perpanjang 5 menit" (sekunder). Waktu habis: ringkasan "Istirahat selesai" / "Siap lanjut kapan pun kamu mau." dengan "Lanjut fokus" dan "Selesai". Ringkasan fokus (SCR-P30): "Mulai istirahat" (utama), "Mulai sesi lagi" (sekunder), "Selesai" (teks). Keterangan kartu ("Segelas air untuk badanmu.", "Gerakkan bahu dan lehermu sebentar.", "Lihat sesuatu yang jauh sebentar.") adalah usulan asisten, dapat disunting. **Pengaturan (SCR-P18):** baris "Fokus dan jeda" (ikon timer; nilai "25 menit fokus, istirahat 5 menit") di kelompok Pengingat membuka sheet berisi empat baris (Lama fokus, Istirahat singkat, Istirahat panjang, Sesi per siklus) dengan tombol kurang dan tambah 48dp, `LifestyleNote`, dan "Simpan".

**Dibangun (TASK-P077)** `[Assumption: tata letak sederhana, tanpa mockup P2]`: **SCR-P31** (rute `/settings/sleep`): `AppBar` "Tidur & istirahat"; judul "Tidur cukup itu bagian dari rencana" dan satu kalimat pengantar; kartu putih berisi pil jam tidur (`DateTimePill` bergambar bulan, membuka pemilih jam sistem) dan stepper "Target tidur" (4 sampai 12 jam, langkah setengah jam, tombol 48dp); kelompok "Pengingat" dengan dua baris bersaklar ("Ingatkan saat jam tidur" dan "Pesan di tengah tidur", yang keterangannya menyebut jam, mis. "Notifikasi tanpa suara sekitar pukul 01.00."); `LifestyleNote`. Baris "Tidur dan istirahat" (nilai "Tidur pukul 21.00, target 8 jam" atau "Pengingat mati") di kelompok Pengingat SCR-P18. **SCR-P07:** bagian "Tidur dan istirahat" di antara kartu izin dan panduan baterai berisi kartu jam tidur yang sama, satu kalimat penjelasan, dan `LifestyleNote`. CMP-P14 `SwitchRow` belum dibuat; saklar memakai `SettingsTile` dengan `Switch` seperti "Sembunyikan judul". Status layar: memuat = kosong sesaat; kosong = tidak berlaku; galat membaca = `ErrorAlert` dengan "Coba lagi"; gagal menyimpan = `Snack`; offline = tidak berlaku (lokal). Judul notifikasi "Waktunya istirahat" dan "Untukmu" adalah usulan asisten. **TASK-P078:** kelompok "Saran" di bawah "Pengingat" berisi saklar "Saran saat melewati jam tidur" (keterangan "Tanya dulu bila jam tugas melewati jam tidurmu."); teks tombol dialog dan chip adalah usulan asisten.

**Dibangun (TASK-P073)** `[Assumption: tata letak sederhana, tanpa mockup J1 dan J4]`: **SCR-P24** (tab Jadwal, `/tasks`, tampilan Minggu bawaan): `AppBar` "Jadwal" dengan pencarian dan tombol "Pilih tampilan"; baris geser minggu (panah kiri, rentang "7 - 13 Des 2026", panah kanan); `WeekStrip` (CMP-P19); judul hari (H2, "Senin, 7 Desember") dengan tombol "Hari ini" bila bukan hari ini; lalu bagian "Blok waktu" (timeline: jam mulai di kiri, kartu pastel kategori berisi kotak centang, judul, chip rentang jam, kategori, "Dari AI") dan "Tanpa jam tertentu" (`TaskCard`). Status layar: memuat = kosong sesaat; kosong = ikon, "Belum ada tugas di hari ini", "Hari yang lega. Tambahkan tugas bila perlu.", "Tambah tugas" (tanggal terisi); galat = `ErrorAlert` dengan "Coba lagi"; offline = tidak berlaku (lokal). Timeline berupa daftar berurutan, belum kisi jam. **SCR-P26:** sheet "Pilih tampilan" berisi dua pilihan (Minggu, Daftar tugas) berikon dan berketerangan, pilihan aktif bertepi 2dp, berlatar lavender, dan berikon centang; Bulan menyusul di TASK-P074. Tampilan Daftar adalah layar Tugas (SCR-P12) dengan tombol "Pilih tampilan" di bar atas.

**Diselaraskan dengan mockup 13 (TASK-P083, kelompok J), menggantikan tata letak minggu di atas** `[Assumption: belum diuji founder]`: bar atas "Jadwal" dengan pencarian, Pilih tampilan (ikon kisi di lingkaran), dan lonceng; baris bulan berpanah turun (pemilih tanggal) dan "Minggu | Bulan"; `WeekStrip` berlatar satu kolom penuh, geser untuk ganti minggu; ringkasan bentrok "n jadwal bentrok di hari ini" dan "Atur ulang"; timeline bergaris dengan jam di kiri, kartu beraksen kiri, dua blok bentrok berdampingan; "Tanpa jam tertentu"; baris "Waktu tidur" dengan pil "Hari ini". Judul hari, judul "Blok waktu", dan panah minggu dihapus. Kartu dan baris yang sama berlaku di Jadwal bulan (OQ-P57, OQ-P58).

**Dibangun (TASK-P074; tata letak diganti mockup 14 di TASK-P083 kelompok J2, lihat paragraf berikut)** `[Assumption: tata letak sederhana, tanpa mockup J2]`: **SCR-P25** (`/tasks?view=month`): `AppBar` sama dengan SCR-P24; baris geser bulan (panah kiri, "Desember 2026", panah kanan); `MonthGrid` (CMP-P28; sel bulan lain kosong); judul hari terpilih (H2) dengan tombol "Hari ini" bila perlu; lalu bagian "Blok waktu" dan "Tanpa jam tertentu" seperti SCR-P24, semuanya dalam satu daftar gulir. Pindah bulan memilih tanggal 1 bulan itu (atau hari ini bila bulan itu bulan hari ini). Status layar: memuat = kosong sesaat; kosong = "Belum ada tugas di hari ini" dengan "Tambah tugas"; galat = `ErrorAlert`; offline = tidak berlaku (lokal). **Bentrok (FR-P022, CMP-P02 varian "Bentrok", CMP-P20):** blok yang bertumpuk menampilkan chip "Bentrok" (ikon jam, teks `warning`, bukan merah) dan tautan teks "Atur ulang" yang membuka formulir ubah tugas; blok tetap berurutan, belum berdampingan setengah lebar (TL-P39). **SCR-P26** kini berisi tiga pilihan: Minggu, Bulan, Daftar tugas. Bentrok di SCR-P15 belum dibuat (OQ-P42e). **Lewat jam tidur (TASK-P078):** blok yang melewati jendela tidur menampilkan chip "Lewat jam tidur" dan "Atur ulang" yang sama; sel `MonthGrid` tidak berubah.

**Pilih tampilan, Eisenhower dan Kanban dapat dipilih (TASK-P135)** `[Assumption: belum diuji founder]`: Eisenhower tidak lagi "Segera hadir". Memilihnya saat cara menilai = Biasa membuka "Cara menilai prioritas" lebih dulu; Eisenhower terbuka hanya bila cara sudah Penting & mendesak. Bar atas Eisenhower dan Kanban memuat tombol "Pilih tampilan" (pilihannya disorot) agar bisa kembali ke Jadwal.

**Tampilan Jadwal di Pengaturan (mockup sheet "Tampilan Jadwal", TASK-P135)** `[Assumption: belum diuji founder]`: baris "Tampilan jadwal" (sebelumnya "Tampilan awal"; hanya mengatur tab Jadwal, bukan Beranda) membuka sheet berjudul "Tampilan Jadwal" dengan teks pengantar, tiga kartu (Jadwal dengan chip "Bawaan", Eisenhower, Kanban; tanpa Daftar), kartu info "Kamu tetap bisa mengganti tampilan kapan saja lewat ikon di Jadwal.", dan tombol "Simpan". Nilai `default_view` dipakai saat tab Jadwal dibuka tanpa pilihan: `schedule` membuka Minggu (bawaan), `matrix` Eisenhower, `kanban` Kanban, di dalam kerangka navigasi bawah.

**Diselaraskan dengan mockup 16 (TASK-P083, kelompok V), menggantikan isi SCR-P26 di atas** `[Assumption: belum diuji founder]`: sheet "Pilih tampilan" (judul dan X dari CMP-P08) berisi empat kartu pilihan: Daftar ("Semua tugas dalam satu daftar."), Jadwal ("Lihat tugas berdasarkan jam dan hari."), Eisenhower ("Kelompokkan berdasarkan penting dan mendesak."), dan Kanban ("Pindahkan tugas antar status."); tiap kartu berkotak ikon pastel dan lingkaran pilihan di kanan; kartu terpilih berlatar lavender dan bertepi navy 2dp; tombol "Terapkan tampilan" di bawah. Memilih hanya menyorot; tampilan berganti setelah "Terapkan tampilan". Jadwal mencakup Minggu dan Bulan (berganti lewat "Minggu | Bulan"). Eisenhower dan Kanban (Fase 4) tampil tidak dapat dipilih dengan chip "Segera hadir" (OQ-P61).

**Diselaraskan dengan mockup 17 (TASK-P083, kelompok F), menggantikan SCR-P27 di atas** `[Assumption: belum diuji founder]`: bar atas dengan panah kembali, judul "Fokus", dan gerigi di lingkaran (membuka "Fokus dan jeda"); kontrol tiga segmen Fokus, Istirahat singkat, Istirahat panjang; cincin penuh berisi lama sesi dengan chip "+5 menit" (menambah lama sesi ini saja); kartu "Tugas yang dikerjakan" (kotak ikon kategori, judul, judul rencana, chip prioritas, "Ganti"); "Sesi 1 dari n." dengan n titik dan "n sesi · 1 siklus"; tombol mulai bulat navy; tautan "Mulai tanpa memilih tugas"; dan panel lavender "Jeda akan mengingatkanmu minum air dan meregangkan badan." Segmen istirahat memulai istirahat langsung dan menyembunyikan kartu tugas, sesi, titik, dan panel jeda (OQ-P62).

### SCR-P39 s.d. P42 Statistik (Fase 3)
`ChartCard` dengan hari mendatang kosong, padanan teks, perbandingan hanya dengan minggu lalu pengguna sendiri, nada apresiasi. Batang di bawah target tidur tidak berganti warna.

---

## 8. Bank Teks (UX Writing)

Teks pendek diwujudkan di `core/texts/app_texts.dart` (`AppTexts`). Nada: "kamu", hangat, afirmatif, tidak menggurui, tidak menghakimi. `[Assumption]` teks berikut berasal dari mockup dan dapat disunting.

| Area | Teks |
|---|---|
| Merek | "Atur tugas, tetap tenang." |
| Onboarding | "Atur tugas, tetap tenang." / "Semua tugas kuliah dan organisasimu ada di satu tempat, tanpa bikin pusing."; "Biar AI yang membagi tugasnya" / "Masukkan tugas dan batas waktunya. Relaxplan membagi progresnya per hari, kamu tinggal klik Terapkan."; "Fokus sebentar, istirahat dengan tenang" / "Timer Pomodoro mengingatkan kamu minum air dan meregangkan badan. Hanya mengingatkan, tidak pernah memaksa."; "Tidurmu juga penting" / "Kami mengingatkanmu untuk istirahat dengan lembut, tanpa menghakimi."; tombol "Lanjut", "Lewati" |
| Penyiapan | "Siapkan pengingatmu" / "Biar pengingat langsung muncul di HP-mu. Semuanya bisa diubah kapan saja."; "Izinkan notifikasi"; "Jam tidur"; "Target tidur 8 jam"; "Mulai pakai Relaxplan"; "Nanti saja"; "Kamu bisa mengubah ini di Pengaturan." |
| Akun | "Masuk ke Relaxplan"; "Satu akun untuk Relaxboss dan Relaxplan."; "Buat akunmu"; "Cukup sekali, bisa dipakai di semua produk Relaxboss."; "Lupa kata sandi?"; "Cek emailmu"; galat: "Email atau kata sandi belum cocok. Coba lagi ya." |
| Beranda | "Halo, {nama}"; "{n}/{m} tugas hari ini"; "Kamu sudah melangkah jauh hari ini."; "Tugas menumpuk?" / "Biar AI membagi progresnya per hari."; "Sedang dikerjakan"; "Tugas hari ini"; tab "Belum", "Dikerjakan", "Selesai"; terlambat: "Terlambat 1 hari" / "Geser jadwal?"; kosong: "Belum ada tugas hari ini" / "Santai dulu, atau tambahkan yang pertama." / "Hari yang tenang. Mulai dari satu langkah kecil." |
| Tambah tugas | "Tambah tugas"; "Nama tugas"; "Apa yang mau kamu kerjakan?"; "Kategori"; "Prioritas"; "Tambah subtugas"; "Lampirkan file"; "Simpan tugas"; selesai: "Kerja bagus! Satu tugas selesai." |
| Bagi dengan AI | "Bagi dengan AI" / "Ceritakan tugasmu, nanti AI membagi progresnya per hari."; "Buat pembagian"; "Sedang menyusun jadwalmu" / "Sebentar ya, kami membagi tugas dengan porsi yang nyaman."; "Pratinjau jadwal" / "Kamu bisa mengubah porsi atau memindahkan hari sebelum menerapkan."; "Saran AI"; "Terapkan"; "Susun ulang"; "Hari istirahat" / "Dilewati sesuai pilihanmu."; "Jadwal berhasil ditambahkan" / "{n} bagian tugas sudah masuk ke daftar dan jadwalmu."; "Batalkan" / "Kamu bisa membatalkan dalam 10 detik."; gagal: "AI belum bisa menyusun jadwal" / "Sepertinya sedang sibuk. Tugasmu belum hilang, kok."; "Coba lagi"; "Atur jadwal sendiri" |
| Fokus | "Fokus"; "Istirahat singkat"; "Istirahat panjang"; "Pelan-pelan saja, kamu sedang melangkah."; "Waktunya jeda sebentar" / "Pilih satu hal kecil untuk dirimu."; "Minum air putih"; "Regangkan badan"; "Istirahatkan mata"; "Lanjut fokus"; "Perpanjang 5 menit"; "Kamu bebas melanjutkan kapan saja."; "Sesi selesai, kerja bagus!" / "Kamu sudah melakukan yang terbaik." |
| Tidur | "Tidur & istirahat"; "Tidur cukup itu bagian dari rencana"; pengingat jam tidur: "Yuk istirahat, biar kualitas tidur terjaga."; afirmasi tengah tidur: "Kamu sudah melakukan yang terbaik hari ini. Kamu berharga."; dialog: "Ini sudah lewat jam tidurmu" / "Mau digeser supaya kamu tetap cukup istirahat?"; "Kamu yang menentukan. Pengingat ini hanya saran."; catatan: "Ini saran gaya hidup, bukan layanan medis atau diagnosis. Kalau kamu butuh bantuan, hubungi orang terdekat atau tenaga profesional." |
| Kontak bantuan | "Kontak bantuan"; "Kalau kamu butuh teman bicara atau bantuan, hubungi kontak di bawah ini. Kamu tidak harus menghadapinya sendirian."; "Telepon"; "Buka situs"; "Setelah tersambung, tekan {n} bila tidak otomatis."; "Contoh sementara, bukan kontak yang sebenarnya." |
| Catatan | "Catatan"; "Cari topik atau tugas"; "Topik yang dipelajari"; "Isi catatan" / "Tulis apa yang kamu pahami hari ini."; "Seberapa paham kamu hari ini?" (Masih bingung, Cukup paham, Paham sekali); "Kamu sudah belajar hari ini. Itu sudah cukup berharga."; "{n} dari 7 hari kamu belajar" |
| Statistik | "Minggu yang baik!"; "Kamu sudah menyelesaikan {n} tugas. Itu bukan hal kecil."; "Tidak apa-apa kalau ada hari yang kurang. Yang penting kamu terus mencoba."; "Minggu ini, kamu sudah luar biasa" |
| Sinkron dan offline | "Tersimpan"; "Menunggu sinkron"; "Kamu sedang offline. Tugasmu tetap tersimpan dan akan tersinkron nanti."; "Bagi dengan AI butuh internet."; "Ada perubahan yang belum tersimpan. Keluar tetap?" |
| Izin dan galat | "Notifikasi belum aktif" / "Pengingat tugas dan istirahat belum bisa muncul di HP-mu."; "Buka pengaturan HP"; "Ada yang belum berjalan" / "Bukan salahmu. Coba lagi sebentar lagi, tugasmu aman." |
| Hapus akun | "Hapus akunmu?" / "Akun ini dipakai di semua produk Relaxboss, termasuk Relaxplan. Semua data ikut terhapus dan tidak bisa dikembalikan."; "Ketik hapus untuk melanjutkan" |

Jangan memakai: "gagal", "malas", "buruk", "terlambat!", hitungan streak, atau kalimat yang membuat pengguna merasa bersalah.

---

## 9. Aksesibilitas

- `Semantics` untuk semua kontrol; urutan fokus mengikuti urutan visual; target >= 48dp; teks utuh pada skala 200% (tanpa pemotongan makna; judul tugas boleh elipsis 2 baris tetapi tersedia penuh bagi pembaca layar).
- Warna tidak membawa makna sendirian: kategori, prioritas, status, dan bentrok punya ikon dan teks.
- Grafik dan cincin punya padanan teks ("16 menit tersisa", "4 dari 5 tugas selesai").
- Hormati `MediaQuery.disableAnimations`: matikan gerak non-esensial; animasi centang dan transisi mati.
- Galat kolom diumumkan; pesan status (offline, tersimpan) memakai `liveRegion`.
- Notifikasi memakai teks yang jelas tanpa bergantung pada suara atau getar; afirmasi tengah tidur tanpa suara.
- Diperiksa dengan TalkBack saat mengerjakan UI (RULE-P055).

**Dibangun (TASK-P036)** `[Verified: analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-10]`: butir di atas ditinjau terhadap kode (rincian di Architecture 6.20). Diperbaiki: label isian melekat pada kolomnya, kontrol bergaya `excludeSemantics` punya aksi ketuk, kartu dan baris yang bisa diketuk berperan tombol, judul `EmptyState` adalah heading, transisi layar, sheet, dan dialog mati saat gerak dikurangi. Pemeriksaan otomatis: target >= 48dp dan label kontrol pada Beranda, Tugas, Detail tugas, Pengaturan, Onboarding, Masuk, dan Daftar pada layar 360dp dengan teks 200%. Kontras warna belum diperiksa otomatis (TL-P27).

---

## 10. Aset dan Ilustrasi

- Font Plus Jakarta Sans dibundel; ikon Lucide; ilustrasi sementara berupa **placeholder** (wadah pastel dengan ikon dan keterangan dalam kurung siku). Ilustrasi akhir: datar, bulat, palet sama dengan token, tanpa foto dan tanpa render 3D; tidak meniru karakter atau aset pihak lain (RULE-P049).
- Logo Relaxplan: **logo akhir ada** (jam berdaun, kotak bulat biru `#0A2244`; founder 2026-12-19). Berkas `assets/brand/logo.png` dan ikon peluncur adaptif Android; widget `AppLogo` dipakai di Tentang dan layar tunggu (Splash). Onboarding, Masuk, dan Daftar tetap memakai nama sebagai teks sesuai mockup (OQ-P154).
- Latar gradien tenang dipakai ulang dari RelaxMate (`bg-gradient.png`) untuk Onboarding dan layar tamu.

---

## Assumptions

- A-DP1: Mockup Stitch (13 kelompok prompt, 52 layar) adalah acuan tata letak dan teks, bukan nilai token.
- A-DP2: Pada Fase 1, hasil Bagi dengan AI berupa tugas per hari dengan estimasi menit; jam dan bentrok baru di Fase 2.
- A-DP3: Aplikasi hanya terang dan portrait di rilis pertama.
- A-DP4: Teks bank teks bersumber dari mockup dan akan disempurnakan saat layar dibangun.

## Open Questions

| ID | Pertanyaan | Status |
|---|---|---|
| OQ-DP1 | Apakah website (`app.css`), RelaxMate, dan Relaxplan memperbarui `softSky`, `softMint`, `softPeach` menjadi pastel yang berbeda (nilai mockup `#C9E2F8`, `#CDEEDD`, `#FBDCCD` memenuhi kontras dengan teks navy?) atau tetap alias lavender | **Diputuskan founder 2026-12-19:** Relaxplan memakai pastel berbeda (TASK-P138); website dan RelaxMate belum disalin (ADR-P09) |
| OQ-DP2 | Isi navigasi bawah | **Diputuskan 2026-12-13 (founder):** mengikuti desain Stitch: Beranda, Jadwal, "+", Fokus, Catatan; Tugas menjadi tampilan di dalam Jadwal |
| OQ-DP3 | Apakah berat font mockup (H1 600) atau kode (H1 800) yang dipakai untuk Relaxplan | Open, usulan: kode |
| OQ-DP4 | Pasangan warna baru (jika ada) diperiksa dengan rumus kontras WCAG dan dicatat di tabel kontras Design RelaxMate bagian 8 | Open |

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
