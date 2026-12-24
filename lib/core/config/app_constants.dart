/// Konstanta produk (RULE-P026). Nilai yang juga dikirim server lewat
/// `GET /config` (`limits.relaxplan`) hanya dipakai sebagai nilai cadangan
/// dan diberi awalan `fallback`.
abstract final class AppConstants {
  /// Jalur API; host datang dari `--dart-define=API_BASE_URL`.
  static const String apiPath = '/api/v1';

  /// Nilai header `X-App-Id` (ADR-P02): menentukan nama dan kemampuan token.
  static const String appId = 'relaxplan';

  /// Nilai `X-App-Version` bila versi aplikasi gagal dibaca dari platform.
  static const String unknownAppVersion = '0.0.0';

  /// Kunci token di `flutter_secure_storage` (RULE-P031).
  static const String tokenStorageKey = 'auth_token';

  /// Kunci ringkasan akun (nama, email, status verifikasi) di
  /// `flutter_secure_storage`, agar Beranda dan layar akun tetap bekerja
  /// tanpa internet (RULE-P031).
  static const String profileStorageKey = 'auth_profile';

  /// Nama berkas basis data lokal (di penyimpanan privat aplikasi).
  static const String databaseName = 'relaxplan';

  /// Kunci baris tunggal pengaturan di basis data lokal dan ID entitas
  /// `settings` di protokol sinkron (OQ-P12, pilihan B).
  static const String settingsLocalId = 'me';

  /// Nilai lama `settingsLocalId` sebelum skema versi 2 (hanya untuk migrasi).
  static const String legacySettingsLocalId = 'settings';

  /// Batas waktu jaringan umum. Permintaan pembagian AI memakai
  /// [splitTimeout] yang diberikan per permintaan.
  static const Duration apiConnectTimeout = Duration(seconds: 10);
  static const Duration apiRequestTimeout = Duration(seconds: 20);

  /// Batas pemeriksaan versi minimum; lewat dari ini aplikasi tetap dipakai
  /// (gagal-terbuka, ADR-M13).
  static const Duration versionCheckTimeout = Duration(seconds: 5);

  /// Jam awal hari tampilan (FR-P009), dapat diatur pengguna.
  static const int defaultDayStartHour = 4;

  /// Lama blok waktu (menit) yang dianggap untuk tugas dengan jam mulai tetapi
  /// tanpa jam selesai, dipakai deteksi bentrok (FR-P022, OQ-P42).
  static const int defaultBlockMinutes = 60;

  /// Jendela penjadwalan pengingat bergulir (ADR-P06).
  static const int reminderWindowDays = 30;
  static const int maxScheduledReminders = 200;

  /// Jendela pengingat tidur (TASK-P077, OQ-AP5): lebih pendek dari jendela
  /// tugas karena dua alarm per hari. 14 hari = paling banyak sekitar 30
  /// alarm yang dicadangkan dari batas 200; sisanya untuk tugas.
  /// `[Assumption]` dapat diubah di sini.
  static const int sleepReminderWindowDays = 14;

  /// Jam pengingat untuk tugas yang tenggatnya hanya tanggal (tanpa jam).
  /// `[Assumption]` OQ-P24: pagi hari, bukan malam saat "hari" berakhir.
  static const int reminderDateOnlyHour = 9;

  /// Batas pilihan "jumlah kali" pengulangan (FR-P056) `[Assumption]`.
  static const int repeatCountMin = 2;
  static const int repeatCountMax = 99;
  static const int repeatCountDefault = 10;

  /// Selisih bawaan acara (OQ-P155): berjam 30 menit sebelum dan saat acara;
  /// seharian H-1 dan hari H pada [reminderDateOnlyHour].
  static const List<int> eventTimedOffsets = <int>[30, 0];
  static const List<int> eventAllDayOffsets = <int>[1440, 0];

  /// Seri tanpa akhir: jumlah kemunculan berikutnya yang dijadwalkan
  /// (ADR-P21, `[Assumption]`), urut harian, mingguan, bulanan, tahunan.
  static const List<int> repeatAhead = <int>[7, 8, 6, 2];

  /// Seri harian memakai paling banyak dua selisih (OQ-P155).
  static const int dailyRepeatMaxOffsets = 2;

  /// Menit dalam sehari; selisih pengingat "sehari sebelum" memakai ini.
  static const int minutesPerDay = 24 * 60;

  /// Menit sejak 00.00 pada pukul 12.00; batas "pagi" untuk teks saran.
  static const int noonMinutes = 12 * 60;

  /// Kotak Notifikasi (TASK-P079, FR-P027): riwayat pengingat lokal dibuang
  /// setelah 30 hari (Schema ENT-L04).
  static const int inboxRetentionDays = 30;

  /// Pilihan Tunda di Kotak Notifikasi `[Assumption]`: menit dari sekarang,
  /// dan "besok pagi" pada [reminderDateOnlyHour] hari berikutnya.
  static const int inboxSnoozeShortMinutes = 10;
  static const int inboxSnoozeLongMinutes = 60;

  /// Selang hitung ulang daftar Kotak Notifikasi agar pengingat yang baru
  /// jatuh tempo muncul tanpa perubahan data.
  static const Duration inboxRefreshInterval = Duration(minutes: 1);

  /// Bawaan Pomodoro (FR-P023); sama dengan bawaan server (Schema ENT-P05).
  static const int defaultPomodoroFocusMinutes = 25;
  static const int defaultPomodoroShortBreakMinutes = 5;
  static const int defaultPomodoroLongBreakMinutes = 15;
  static const int defaultPomodoroCycles = 4;

  /// Tema warna bawaan (FR-P036; Schema ENT-P05 `theme`).
  static const String defaultTheme = 'lavender';

  /// Batas atas `planned_seconds` dan `actual_seconds` sesi fokus: satu hari
  /// penuh, sama dengan `relaxplan.focus_max_seconds` di server (Schema
  /// ENT-P07, OQ-P36). Server tetap yang menentukan (RULE-P023).
  static const int fallbackFocusMaxSeconds = minutesPerDay * 60;

  /// Selisih pengingat bawaan (menit sebelum tenggat) bila isi pengaturan
  /// rusak; sama dengan bawaan server (Schema ENT-P05).
  static const List<int> fallbackReminderOffsets = <int>[1440, 60, 0];

  /// Kunci `shared_preferences` untuk penanda ringan non-sensitif
  /// (RULE-P026, RULE-P031). Penanda berlaku per perangkat, bukan per akun,
  /// karena izin notifikasi juga milik perangkat.
  static const String prefSetupDone = 'reminder_setup_done';
  static const String prefNotificationAsked = 'notification_permission_asked';

  /// Onboarding (SCR-P02) sudah dilihat atau dilewati di perangkat ini.
  static const String prefOnboardingDone = 'onboarding_done';

  /// Pencarian terakhir (OQ-P103a): hanya teks kueri, maks. 5, per perangkat;
  /// dibuang saat keluar akun.
  static const String prefRecentSearches = 'recent_searches';

  /// Sesi fokus yang sedang berjalan (TASK-P075): hanya angka, cap waktu, dan
  /// ID tugas, tanpa judul (RULE-P031, RULE-P040).
  static const String prefFocusActive = 'focus_active';

  /// ID tugas yang sudah ditanya dialog bentrok jam tidur (TASK-P078,
  /// FR-P026): hanya ID, tanpa judul (RULE-P031, RULE-P040).
  static const String prefSleepPrompted = 'sleep_prompted_ids';

  /// Batas ID yang diingat; yang paling lama dibuang lebih dulu.
  static const int sleepPromptedMax = 500;

  /// ID notifikasi tetap untuk akhir sesi fokus; hanya satu sesi berjalan
  /// pada satu waktu. Di luar rentang praktis ID pengingat (hash 31 bit).
  static const int focusNotificationId = 2147483000;

  /// Tambahan waktu satu kali ketuk "Perpanjang 5 menit" saat istirahat
  /// (SCR-P29, TASK-P076).
  static const int breakExtendSeconds = 5 * 60;

  /// "+5 menit" di layar siap mulai Fokus (mockup 17): tambahan per ketukan
  /// dan batas total tambahan untuk satu sesi.
  static const int focusExtraStepMinutes = 5;
  static const int focusExtraMaxMinutes = 60;

  /// Salinan kontak bantuan di `shared_preferences` (tidak sensitif) dan
  /// daftar bawaan di aset, dipakai sebelum ada salinan (FR-P050).
  static const String prefCrisisContacts = 'crisis_contacts';
  static const String crisisFallbackAsset = 'assets/crisis/contacts.json';

  /// Penundaan sebelum jadwal pengingat dihitung ulang, agar beberapa
  /// perubahan beruntun digabung (Architecture 6.3).
  static const Duration reminderReplanDebounce = Duration(milliseconds: 600);

  /// Pengingat yang waktunya kurang dari ini dari sekarang tidak dijadwalkan
  /// (platform menolak waktu yang sudah lewat).
  static const Duration reminderMinLead = Duration(seconds: 5);

  /// Waktu "Batalkan" setelah Terapkan (FR-P015).
  static const Duration undoWindow = Duration(seconds: 10);

  /// Batas tunggu klien untuk pembagian AI (API-P003). Lebih panjang dari
  /// batas AI di server (20 detik per model, dua model), supaya teks cadangan
  /// server sempat diterima (OQ-P33).
  static const Duration splitTimeout = Duration(seconds: 25);

  /// Batas estimasi tugas dalam menit (Schema ENT-P03: 1..1440), juga untuk
  /// waktu per hari pada Bagi dengan AI.
  static const int estimateMinMinutes = 1;
  static const int estimateMaxMinutes = 1440;

  /// Panjang kata pencarian tugas (SCR-P34); sama dengan batas judul.
  static const int searchQueryMaxChars = fallbackTitleMaxChars;

  /// Sinkron (Architecture 5.1, 6.1). Batas server (100 mutasi, 256 KB)
  /// hanya nilai cadangan; klien memakai batas yang lebih kecil agar tidak
  /// pernah menyentuh batas itu.
  static const int fallbackSyncPushMaxMutations = 100;
  static const int syncPushBodyBudgetBytes = 200 * 1024;
  static const int syncPullPageLimit = 200;

  /// Pengaman putaran tarik (500 halaman x 200 = 100.000 perubahan).
  static const int syncMaxPullPages = 500;

  /// Penundaan setelah mutasi agar beberapa perubahan digabung (6.1).
  static const Duration syncDebounce = Duration(seconds: 2);

  /// Tunggu bila server meminta jeda tanpa `Retry-After` (RULE-P044).
  static const Duration syncRateLimitFallbackWait = Duration(seconds: 60);

  /// Lama maksimum menunggu sinkron sebelum keluar akun (Architecture 6.5).
  static const Duration signOutSyncWait = Duration(seconds: 8);

  /// Lampiran (FR-P032, OQ-P81). Batas server hanya nilai cadangan: kuota dan
  /// batas per pemilik yang sebenarnya dibaca dari `GET
  /// /relaxplan/attachments/quota`; klien memeriksa lebih dulu agar pengguna
  /// tidak menunggu unggahan yang pasti ditolak.
  static const int attachmentFileMaxBytes = 5 * 1024 * 1024;
  static const int attachmentsPerItem = 3;
  static const int attachmentQuotaBytes = 50 * 1024 * 1024;
  static const int linksPerItem = 10;
  static const int linkUrlMaxChars = 2000;
  static const int linkDescriptionMaxChars = 200;
  static const int attachmentNameMaxChars = 200;

  /// Batas waktu kirim satu berkas (jaringan lambat) dan unduh satu berkas.
  static const Duration attachmentTransferTimeout = Duration(minutes: 2);

  /// Berkas lampiran di penyimpanan lokal yang tidak punya baris dan lebih
  /// muda dari ini tidak dibersihkan (salinan baru sedang ditulis).
  static const Duration attachmentOrphanGrace = Duration(minutes: 5);

  /// Kata yang harus diketik pengguna sebelum akun dihapus (SCR-P20).
  static const String deleteAccountConfirmWord = 'hapus';

  /// Rentang tahun pada pemilih tanggal tenggat.
  static const int datePickerFirstYear = 2020;
  static const int datePickerLastYear = 2100;

  // Nilai cadangan batas dari server. Batas akun mengikuti validasi server
  // (`RegisterRequest`); server tetap yang menentukan (RULE-P023).
  static const int fallbackPasswordMinChars = 8;
  static const int fallbackPasswordMaxChars = 255;
  static const int fallbackNameMaxChars = 100;
  static const int fallbackEmailMaxChars = 255;
  static const int fallbackTitleMaxChars = 120;
  static const int fallbackDescriptionMaxChars = 2000;
  static const int fallbackNoteMaxChars = 10000;

  /// Batas topik catatan (Schema ENT-P08).
  static const int noteTopicMaxChars = 120;
  static const int fallbackSplitMaxDays = 31;

  /// Total porsi pembagian (FR-P014) dan batas serta langkah stepper porsi
  /// per hari di pratinjau.
  static const int splitTotalPercent = 100;
  static const int splitPortionMin = 1;
  static const int splitPortionStep = 5;

  /// Pil status pratinjau Bagi dengan AI menurut rata-rata menit per hari:
  /// di bawah [splitDenseMinutes] "Longgar", mulai dari sana "Padat", mulai
  /// [splitTightMinutes] "Mepet" (`[Assumption]`, OQ-P98a).
  static const int splitDenseMinutes = 120;
  static const int splitTightMinutes = 240;

  /// Stepper "Waktu per hari" di formulir Bagi dengan AI (mockup 9):
  /// bawaan, langkah, dan batas dalam menit. Batasnya sama dengan baris
  /// rencana yang disinkron (15..720), jadi tidak ada nilai yang dipotong
  /// (OQ-P34); server sendiri menerima 1..1440.
  static const int splitMinutesDefault = 60;
  static const int splitMinutesStep = 15;
  static const int splitMinutesMin = 15;
  static const int splitMinutesMax = 720;

  /// Batas `minutes_per_day` pada baris rencana yang disinkron (Schema
  /// ENT-P02: 15..720). Lebih sempit dari batas `POST /relaxplan/split`
  /// (1..1440), jadi nilai di baris rencana dipotong ke rentang ini
  /// (OQ-P34); estimasi tiap tugas tetap memakai menit sebenarnya.
  static const int planMinutesPerDayMin = 15;
  static const int planMinutesPerDayMax = 720;
  static const int fallbackSplitNoteMaxChars = 500;
  static const int fallbackSplitPerDay = 10;
  static const int fallbackSubtasksMax = 20;
  static const int fallbackSubtaskTitleMaxChars = 120;
  static const int fallbackAttachmentMaxBytes = 5242880;
  static const int fallbackAttachmentsPerItem = 3;
}
