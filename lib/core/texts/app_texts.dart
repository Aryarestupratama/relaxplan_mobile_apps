/// Bank teks antarmuka (bahasa Indonesia; RULE-P025, RULE-P054).
abstract final class AppTexts {
  static const String appName = 'Relaxplan';
  static const String configErrorTitle = 'Aplikasi belum bisa dibuka';
  static const String configErrorBody =
      'Pengaturan alamat server tidak valid. '
      'Coba pasang versi terbaru atau hubungi pengembang.';

  static const String retry = 'Coba lagi';
  static const String cancel = 'Batal';
  static const String undo = 'Batalkan';
  static const String close = 'Tutup';
  static const String back = 'Kembali';

  // Pencarian (SCR-P34, TASK-P080).
  static const String searchOpen = 'Cari tugas';
  static const String searchTitle = 'Pencarian';
  static const String searchFieldLabel = 'Cari';
  static const String searchFieldHint = 'Cari tugas, catatan, atau lampiran';
  static const String searchClear = 'Hapus pencarian';
  static const String searchRecent = 'Pencarian terakhir';
  static const String searchTry = 'Coba cari';
  static const String searchTryToday = 'Tugas hari ini';
  static const String searchTryNotes = 'Catatan minggu ini';
  static const String searchTryPdf = 'Lampiran PDF';
  static const String searchFilterAll = 'Semua';
  static const String searchFilterNotes = 'Catatan';
  static const String searchFilterAttachments = 'Lampiran';
  static const String searchEmptyTitle = 'Belum ada yang cocok';
  static const String searchEmptyMessage =
      'Coba kata kunci lain, atau tambahkan sebagai tugas baru.';
  static const String searchAddTask = 'Tambah sebagai tugas';

  // Tentang Relaxplan.
  static const String aboutTerms = 'Syarat & Ketentuan';
  static const String aboutPrivacy = 'Kebijakan Privasi';
  static const String aboutLicenses = 'Lisensi sumber terbuka';
  static const String aboutRate = 'Beri nilai Relaxplan';
  static const String aboutEcosystem =
      'Relaxplan adalah bagian dari ekosistem Relaxboss.';

  // Kirim masukan.
  static const String feedbackTitle = 'Kirim masukan';
  static const String feedbackIntro =
      'Masukanmu membantu Relaxplan jadi lebih nyaman.';
  static const String feedbackKindLabel = 'Jenis masukan';
  static const String feedbackIdea = 'Ide';
  static const String feedbackIssue = 'Kendala';
  static const String feedbackOther = 'Lainnya';
  static const String feedbackMessageLabel = 'Ceritakan di sini';
  static const String feedbackMessageHint = 'Tulis ide atau kendalamu.';
  static const String feedbackEmpty = 'Tulis masukanmu dulu, ya.';
  static const String feedbackDevice = 'Sertakan info perangkat';
  static const String feedbackDeviceHint =
      'Versi aplikasi dan tipe HP, tanpa data pribadi.';
  static const String feedbackSend = 'Kirim masukan';

  // Bantuan dan umpan balik (naskah awal, OQ-P108).
  static const String helpTitle = 'Bantuan & umpan balik';
  static const String helpIntro = 'Ada yang bingung? Cari jawabannya di sini.';
  static const String helpFaqHeading = 'Pertanyaan umum';
  static const String helpContactHeading = 'Hubungi kami';
  static const String helpFeedback = 'Kirim masukan';
  static const String helpFeedbackHint = 'Ceritakan ide atau kendalamu.';
  static const String helpEmail = 'Email dukungan';
  static const String helpEmailAddress = 'dukungan@relaxboss.id';
  static const String faqAiQ = 'Bagaimana cara AI membagi tugas?';
  static const String faqAiA =
      'Kamu memasukkan nama tugas, deadline, dan waktu per hari. Relaxplan menyusun porsi dan jam per hari, dan kamu bisa mengubahnya sebelum menerapkan.';
  static const String faqReminderQ = 'Kenapa pengingat tidak muncul?';
  static const String faqReminderA =
      'Pastikan izin notifikasi untuk Relaxplan aktif di pengaturan ponselmu, dan pengingat sudah dinyalakan di Pengaturan > Pengingat. Mode hemat baterai di beberapa ponsel juga bisa menunda pengingat.';
  static const String faqThemeQ = 'Bagaimana mengubah tema?';
  static const String faqThemeA =
      'Buka Pengaturan, cari bagian Tampilan, lalu pilih Tema dan warna yang kamu suka.';
  static const String faqSleepQ = 'Apakah data tidurku dibagikan?';
  static const String faqSleepA =
      'Data tidur dipakai untuk jadwal dan pengingat istirahatmu. Rincian lengkapnya ada di Kebijakan privasi di Pengaturan.';
  static const String faqDeleteQ = 'Bagaimana menghapus akun?';
  static const String faqDeleteA =
      'Buka Pengaturan, gulir ke bagian bawah, lalu pilih Hapus akun. Kamu akan diminta konfirmasi sebelum akunmu dihapus.';

  // Ubah kata sandi.
  static const String changePasswordTitle = 'Ubah kata sandi';
  static const String changePasswordIntro =
      'Kata sandi ini berlaku di semua produk Relaxboss.';
  static const String changePasswordCurrent = 'Kata sandi saat ini';
  static const String changePasswordNew = 'Kata sandi baru';
  static const String changePasswordRepeat = 'Ulangi kata sandi baru';
  static const String changePasswordCurrentEmpty =
      'Isi kata sandi saat ini dulu, ya.';
  static const String changePasswordMismatch =
      'Kata sandi belum sama. Coba lagi ya.';
  static const String changePasswordSave = 'Simpan kata sandi';

  // Pindahkan tugas (alternatif seret kartu).
  static const String moveTaskTitle = 'Pindahkan tugas';
  static const String kanbanTodoLong = 'Belum dikerjakan';
  static const String kanbanDoingLong = 'Sedang dikerjakan';
  static const String moveCurrent = 'Posisi sekarang';
  static const String moveFinishSubtasks = 'Tandai semua subtugas selesai';
  static String moveSubtaskCount(int done, int total) =>
      '$done dari $total subtugas selesai.';
  static const String moveConfirm = 'Pindahkan';
  static const String moveNote =
      'Sheet ini adalah alternatif yang aksesibel untuk menggeser kartu (drag-and-drop).';

  // Kanban.
  static const String kanbanTodo = 'Belum';
  static const String kanbanDoing = 'Dikerjakan';
  static const String kanbanDone = 'Selesai';
  static const String kanbanTodoTitle = 'Belum dikerjakan';
  static const String kanbanDoingTitle = 'Sedang dikerjakan';
  static const String kanbanDoneTitle = 'Sudah selesai';
  static const String kanbanMoveTitle = 'Pindahkan ke';
  static String kanbanMore(String title) => 'Menu tugas: $title';
  static String kanbanMove(String title) => 'Pindahkan kartu: $title';
  static String kanbanProgress(int done, int total) =>
      'Subtugas selesai $done dari $total';
  static String kanbanSuggested(int n, int max) =>
      '$n dari $max tugas disarankan';
  static const String kanbanSoftNote =
      'Ini hanya saran lembut, bukan batas keras.';
  static const String kanbanEmpty = 'Belum ada tugas di sini';
  static const String kanbanAdd = 'Tambah tugas';

  // Penilaian Penting dan Mendesak (FR-P040).
  static const String importanceTitle = 'Seberapa pentingnya?';
  static const String importanceIntro =
      'Jawab dua pertanyaan singkat, nanti kami tempatkan di kuadran yang pas.';
  static const String importanceQ1 = 'Apakah tugas ini penting?';
  static const String importanceYes = 'Penting';
  static const String importanceYesHint =
      'Berpengaruh pada nilai atau tujuanmu.';
  static const String importanceNo = 'Tidak terlalu';
  static const String importanceNoHint = 'Boleh ditunda atau dilewati.';
  static const String importanceQ2 = 'Apakah tugas ini mendesak?';
  static const String urgentYes = 'Mendesak';
  static const String urgentYesHint = 'Ada batas waktu dekat.';
  static const String urgentNo = 'Tidak mendesak';
  static const String urgentNoHint = 'Masih ada waktu.';
  static const String importanceResultLead = 'Masuk ke kuadran';
  static const String importanceUseLevels = 'Pakai prioritas biasa';
  static const String importanceDone = 'Selesai';
  static const String importanceOpen = 'Coba penilaian penting & mendesak';

  // Tampilan Eisenhower (FR-P040).
  static const String eisenhowerTitle = 'Eisenhower';
  static const String quadrantDoNowName = 'Kerjakan sekarang';
  static const String quadrantQuickName = 'Delegasikan atau singkat';
  static const String quadrantQuickCard = 'Delegasikan';
  static const String quadrantDoNowHint = 'Penting dan mendesak';
  static const String quadrantScheduleHint = 'Penting, belum mendesak';
  static const String quadrantQuickHint = 'Mendesak, kurang penting';
  static const String quadrantReduceHint = 'Kurang penting, belum mendesak';
  static const String heavyDayTitle = 'Hari berat?';
  static String heavyDayBody(int n) =>
      'Fokus ke $n tugas ini dulu, sisanya bisa digeser.';
  static const String heavyDayAction = 'Bagi dengan AI';
  static String quadrantAdd(String name) => 'Tambah ke $name';
  static String quadrantMove(String title) => 'Pindahkan tugas: $title';
  static String quadrantMoved(String name) => 'Dipindah ke $name.';
  static const String quadrantMoveNote =
      'Memindahkan mengubah penilaian dan prioritas tugas, bukan tenggatnya.';

  // Cara menilai prioritas (FR-P040).
  static const String priorityMethodTitle = 'Cara menilai prioritas';
  static const String priorityMethodIntro =
      'Pilih satu cara supaya tugasmu tidak terasa rumit.';
  static const String priorityMethodLevel = 'Prioritas biasa';
  static const String priorityMethodLevelHint = 'Tinggi, Sedang, atau Rendah.';
  static const String priorityMethodMatrix = 'Penting & mendesak';
  static const String priorityMethodMatrixHint =
      'Dua pertanyaan singkat, tugas masuk ke kuadran Eisenhower.';
  static const String quadrantDo = 'Kerjakan';
  static const String quadrantSchedule = 'Jadwalkan';
  static const String quadrantQuick = 'Singkat';
  static const String quadrantReduce = 'Kurangi';
  static const String priorityMethodNote =
      'Tugas yang sudah ada tidak berubah. Kamu bisa mengganti cara ini kapan saja.';
  static const String priorityMethodSave = 'Simpan pengaturan';

  // Tugas (TASK-P032).
  static const String tasksTitle = 'Tugas';
  static const String addTask = 'Tambah tugas';
  static const String editTask = 'Edit tugas';
  static const String saveTaskChanges = 'Simpan perubahan';
  static const String studyNotesSection = 'Catatan belajar';
  static const String changeStudyNote = 'Ganti';
  static const String unlinkStudyNote = 'Lepas';
  static const String tasksEmptyTitle = 'Belum ada tugas';
  static const String tasksEmptyMessage =
      'Santai dulu, atau tambahkan yang pertama.';
  static const String sectionActive = 'Belum selesai';
  static const String sectionDonePrefix = 'Selesai';

  static String sectionDone(int count) => '$sectionDonePrefix ($count)';

  // Pengingat tenggat (TASK-P040). Nada saran, tanpa menjanjikan ketepatan
  // menit (Architecture 6.3, RULE-P073).
  static const String reminderChannelDeadlineName = 'Pengingat tenggat';
  static const String reminderChannelDeadlineDescription =
      'Pengingat sebelum tugasmu jatuh tempo.';

  // Pengingat tidur (TASK-P077; FR-P025). Nada saran, tanpa klaim kesehatan
  // (RULE-P046, RULE-P073). Tanpa judul atau isi tugas (RULE-P045).
  static const String sleepChannelName = 'Pengingat tidur';
  static const String sleepChannelDescription =
      'Pengingat lembut saat jam tidurmu tiba.';
  static const String sleepAffirmationChannelName = 'Pesan tengah tidur';
  static const String sleepAffirmationChannelDescription =
      'Pesan hangat tanpa suara di tengah waktu tidurmu.';
  static const String sleepReminderTitle = 'Waktunya istirahat';
  static const String sleepReminderBody =
      'Yuk istirahat, biar kualitas tidur terjaga.';
  static const String sleepAffirmationTitle = 'Untukmu';
  static const String sleepAffirmationBody =
      'Kamu sudah melakukan yang terbaik hari ini. Kamu berharga.';

  // Pengaturan tidur dan istirahat (TASK-P077; SCR-P31, SCR-P07).
  static const String settingsSleepRow = 'Tidur & istirahat';
  static const String settingsSleepOff = 'Pengingat mati';
  static const String sleepTitle = 'Tidur & istirahat';
  static const String sleepHeadline = 'Tidur cukup itu bagian dari rencana';
  static const String sleepIntro =
      'Kami mengingatkanmu dengan lembut, tanpa menghakimi.';
  static const String sleepMasterRow = 'Pengingat tidur';
  static const String sleepScheduleTitle = 'Jadwal tidurmu';
  static const String sleepWeekendRow = 'Atur akhir pekan';
  static const String sleepWakeLabel = 'Bangun sekitar';
  static const String sleepWakeHint = 'Dihitung dari jam tidur dan target.';
  static const String sleepGroupReceived = 'Pengingat yang kamu terima';
  static const String sleepSaveButton = 'Simpan pengaturan';
  static const String sleepSaved = 'Pengaturan tersimpan.';
  static const String sleepBedtimeLabel = 'Jam tidur';
  static const String sleepBedtimeHint = 'Pilih jam tidur';
  static const String sleepTargetLabel = 'Target tidur';
  static const String sleepReminderRow = 'Saat jam tidur';
  static String sleepReminderAt(String bedtime) =>
      'Muncul pukul ${clockText(bedtime)}';
  static const String sleepAffirmationRow = 'Di tengah tidur';
  static const String sleepAffirmationNote =
      'Pengingat ini hanya berbentuk afirmasi dan dikirim tanpa suara supaya tidurmu tidak terganggu.';
  static const String sleepConflictHintRow =
      'Saat jadwal bentrok dengan jam tidur';
  static const String sleepConflictHintHint =
      'Kami beri tahu dengan lembut kalau ada tugas yang dijadwalkan setelah jam tidur.';

  // Dialog bentrok jam tidur (SCR-P32, FR-P026): saran, bukan larangan.
  static const String sleepConflictTitle = 'Ini sudah lewat jam tidurmu';
  static String sleepConflictBody(String time) =>
      'Tugas ini dijadwalkan pukul $time. Mau digeser supaya kamu tetap cukup istirahat?';
  static const String sleepConflictDecision =
      'Kamu yang menentukan. Pengingat ini hanya saran.';
  static String sleepConflictShift(String time, {required bool morning}) =>
      morning ? 'Geser ke pagi, $time' : 'Geser ke $time';
  static String sleepConflictShiftSemantics(String time) =>
      'Geser blok waktu ke pukul $time';
  static const String sleepConflictRecommended = 'Disarankan';
  static const String sleepConflictPick = 'Pindah ke slot lain';
  static const String sleepConflictPickHint = 'Pilih jam lain di formulir.';
  static String sleepConflictKeep(String time) => 'Tetap pukul $time';
  static const String sleepConflictKeepHint =
      'Aku akan tetap menjaga istirahatku.';
  static const String sleepConflictApply = 'Terapkan pilihan';

  // Penanda blok yang melewati jam tidur di Jadwal (FR-P022): tanpa merah.
  static const String pastBedtime = 'Lewat jam tidur';
  static const String pastBedtimeSemantics = 'Melewati jam tidur';
  static String setupSleepTarget(int minutes) =>
      'Target tidur ${sleepTargetValue(minutes)}';
  static const String setupSleepHint =
      'Boleh diisi nanti. Pengingat tidur hanya saran, '
      'dan bisa dimatikan di Pengaturan.';

  /// "21.00" dari "21:00" (gaya jam di seluruh aplikasi).
  static String clockText(String hhmm) => hhmm.replaceAll(':', '.');

  /// "8 jam" atau "7 jam 30 menit".
  static String sleepTargetValue(int minutes) {
    final int hours = minutes ~/ 60;
    final int rest = minutes % 60;
    return rest == 0 ? '$hours jam' : '$hours jam $rest menit';
  }

  static String settingsSleepValue(String bedtime, int targetMinutes) =>
      '${clockText(bedtime)} · ${sleepTargetValue(targetMinutes)}';

  static String sleepAffirmationHint(String midsleep) =>
      'Sekitar pukul ${clockText(midsleep)}, tanpa suara';

  // Fokus / Pomodoro (TASK-P075; FR-P023). Nada hangat, tanpa rasa bersalah.
  static const String focusChannelName = 'Sesi fokus';
  static const String focusChannelDescription =
      'Pemberitahuan saat sesi fokus selesai.';

  /// Notifikasi akhir sesi tidak memuat judul tugas (RULE-P045).
  static const String focusNotificationTitle = 'Sesi fokus selesai';
  static String focusNotificationBody(int breakMinutes) =>
      'Kerja bagus! Saatnya jeda $breakMinutes menit.';

  // Pengingat layar penuh (mockup 29, OQ-P92).
  static const String reminderSnoozeTenMinutes = 'Tunda 10 menit';
  static const String reminderFullScreenRow = 'Pengingat layar penuh';
  static const String reminderFullScreenValue = 'Tampil saat HP terkunci';
  static const String reminderFullScreenTitle = 'Izinkan layar penuh?';
  static const String reminderFullScreenMessage =
      'Saat HP terkunci, pengingat tugas bisa tampil memenuhi layar. '
      'Android mungkin membuka pengaturan untuk mengizinkannya.';
  static const String reminderFullScreenAllow = 'Izinkan';

  static const String focusTitle = 'Fokus';
  static const String focusOpen = 'Mulai fokus';
  static const String focusTaskLabel = 'Tugas yang dikerjakan';
  static const String focusNoTask = 'Tanpa tugas';
  static const String focusPickTask = 'Pilih tugas';
  static const String focusSwapTask = 'Ganti';
  static const String focusCurrentTaskLabel = 'Tugas saat ini';
  static const String focusOpenTask = 'Buka tugas';
  static const String focusRemainingCaption = 'tersisa';
  static const String focusRingCaption = 'Fokus';
  static const String focusKindShort = 'Singkat';
  static const String focusKindLong = 'Panjang';
  static const String focusDetailTask = 'Detail tugas';
  static const String focusDetailEncourage =
      'Sedikit demi sedikit, kamu pasti sampai.';
  static const String focusExitTitle = 'Keluar dari sesi fokus?';
  static const String focusExitMessage = 'Waktu sesi ini akan diatur ulang.';
  static const String focusExitContinue = 'Lanjut fokus';
  static const String focusExitLeave = 'Keluar';
  static String focusDetailMeta({String? due, required int subtasks}) {
    final List<String> parts = <String>[
      if (due != null) 'Tenggat $due',
      if (subtasks > 0) '$subtasks subtugas',
    ];
    return parts.join(' · ');
  }

  static String focusSubtaskToggle(String title) => 'Tandai selesai: $title';
  static const String focusStartNoTask = 'Mulai tanpa memilih tugas';
  static const String focusJedaHint =
      'Jeda akan mengingatkanmu minum air dan meregangkan badan.';
  static const String focusSettingsOpen = 'Pengaturan fokus dan jeda';
  static const String focusPickTaskEmpty = 'Belum ada tugas yang bisa dipilih.';
  static const String focusStart = 'Mulai fokus';
  static const String focusStop = 'Hentikan sesi';
  static const String focusRunningHint =
      'Pelan-pelan saja, kamu sedang melangkah.';
  static const String focusStartFailed = 'Belum bisa memulai. Coba lagi, ya.';
  static const String focusStopFailed =
      'Belum bisa menyimpan sesi. Coba lagi, ya.';
  static const String focusDoneTitle = 'Sesi selesai, kerja bagus!';
  static const String focusDoneBody = 'Kamu sudah melakukan yang terbaik.';
  static const String focusStoppedTitle = 'Sesi dihentikan';
  static const String focusStoppedBody =
      'Tidak apa-apa. Langkah kecil tetap berarti.';
  static const String focusAgain = 'Mulai lagi';
  static String focusStoppedBodyMinutes(int minutes) =>
      'Tidak apa-apa. Kamu sudah fokus $minutes menit.';
  static const String focusNextSession = 'Sesi berikutnya';
  static const String focusBackHome = 'Kembali ke Beranda';
  static const String focusStatTime = 'Waktu fokus';
  static const String focusStatToday = 'Hari ini';
  static const String focusStatCycle = 'Siklus berjalan';
  static String focusStatSessions(int count) => '$count sesi';
  static const String focusFinish = 'Selesai';
  static const String focusUnderOneMinute = 'kurang dari 1 menit';

  // Istirahat (TASK-P076; FR-P024). Hanya mengingatkan, selalu bisa dilewati.
  static const String focusBreakNotificationTitle = 'Istirahat selesai';
  static const String focusBreakNotificationBody =
      'Siap lanjut kapan pun kamu mau.';
  static const String focusBreakShortTitle = 'Istirahat singkat';
  static const String focusBreakLongTitle = 'Istirahat panjang';
  static const String focusBreakHint = 'Waktunya jeda sebentar';
  static const String focusBreakHintBody = 'Pilih satu hal kecil untuk dirimu.';
  static const String focusBreakWaterTitle = 'Minum air putih';
  static const String focusBreakWaterBody = 'Segelas air untuk badanmu.';
  static const String focusBreakStretchTitle = 'Regangkan badan';
  static const String focusBreakStretchBody =
      'Gerakkan bahu dan lehermu sebentar.';
  static const String focusBreakEyesTitle = 'Istirahatkan mata';
  static const String focusBreakEyesBody = 'Lihat sesuatu yang jauh sebentar.';
  static const String focusBreakFree = 'Kamu bebas melanjutkan kapan saja.';
  static const String focusContinue = 'Lanjut fokus';
  static const String focusExtend = 'Perpanjang 5 menit';
  static const String focusStartBreak = 'Mulai istirahat';
  static const String focusBreakDoneTitle = 'Istirahat selesai';
  static const String focusBreakDoneBody = 'Siap lanjut kapan pun kamu mau.';

  static String focusBreakMark(String title) => 'Tandai: $title';

  // Pengaturan Fokus dan jeda (TASK-P076; FR-P023: dapat diatur).
  static const String settingsFocusRow = 'Fokus & jeda';
  static const String settingsFocusSheetTitle = 'Fokus dan jeda';
  static const String settingsFocusHint =
      'Atur lama fokus dan istirahatmu. Bisa diubah kapan saja.';
  static const String settingsFocusLabelFocus = 'Lama fokus';
  static const String settingsFocusLabelShort = 'Istirahat singkat';
  static const String settingsFocusLabelLong = 'Istirahat panjang';
  static const String settingsFocusLabelCycles = 'Sesi per siklus';
  static const String settingsFocusSave = 'Simpan';

  static String settingsFocusValue(int focusMinutes, int shortBreakMinutes) =>
      '$focusMinutes/$shortBreakMinutes menit';

  static String settingsFocusSessions(int count) => '$count sesi';

  static String settingsFocusDecrease(String label) => 'Kurangi $label';

  static String settingsFocusIncrease(String label) => 'Tambah $label';

  static String focusMinutes(int minutes) => '$minutes menit';

  static String focusExtendChip(int minutes) => '+$minutes menit';

  static String focusRunningChip(int number, int total) =>
      'Fokus · Sesi $number dari $total';

  static String focusBreakChip(String title, int minutes) =>
      '$title · $minutes menit';

  static String focusSessionOf(int number, int total) =>
      'Sesi $number dari $total.';

  static String focusSessionToday(int number, int total) =>
      'Sesi $number dari $total hari ini.';

  static String focusCycleCaption(int sessions) => '$sessions sesi · 1 siklus';

  static String focusDotsSemantics(int sessions) =>
      '$sessions sesi dalam satu siklus';

  static String focusRemainingSemantics(int minutes) =>
      minutes <= 0 ? 'Sisa kurang dari 1 menit' : 'Sisa $minutes menit';

  /// Judul notifikasi bila pengguna menyembunyikan judul tugas (RULE-P045,
  /// OQ-P30).
  static const String reminderTitleHidden = 'Ada tugas yang menunggu';
  // Sheet "Tambah" di tab Jadwal.
  static const String addSheetTitle = 'Tambah';
  static const String addSheetTask = 'Tugas';
  static const String addSheetTaskHint = 'Sesuatu yang perlu diselesaikan';
  static const String addSheetEvent = 'Acara';
  static const String addSheetEventHint =
      'Sesuatu yang terjadi di waktu tertentu';

  static const String eventsTitle = 'Acara saya';
  static const String eventsEmptyTitle = 'Belum ada acara';
  static const String eventsEmptyMessage =
      'Catat rapat, seminar, atau acara lain.';
  static const String eventsPast = 'Sudah lewat';
  static const String eventsUpcoming = 'Akan datang';
  static const String eventsCreate = 'Buat acara';
  static const String eventsSwipeHint = 'Geser ke kiri untuk menghapus';
  static String eventDeleteSemantics(String title) => 'Hapus: $title';
  static const String eventNew = 'Acara baru';
  static const String eventEdit = 'Ubah acara';
  static const String eventTitleLabel = 'Judul acara';
  static const String eventNoteLabel = 'Catatan (opsional)';
  static const String eventAllDay = 'Seharian';
  static const String eventPickTime = 'Pilih jam';
  static const String eventRemindLabel = 'Ingatkan saya';
  static const String eventTitleRequired = 'Isi judul acara.';
  static const String eventTimeRequired = 'Pilih jam atau nyalakan Seharian.';
  static const String eventReminderRequired = 'Pilih minimal satu pengingat.';
  static const String eventReminderPassed =
      'Tersimpan. Waktu pengingatnya sudah lewat.';
  static const String eventSaveFailed = 'Acara belum tersimpan. Coba lagi.';
  static const String eventDeleteTitle = 'Hapus acara?';

  static String eventDeleteMessage(String title) =>
      '\u201c$title\u201d beserta pengingatnya akan dihapus.';

  static String eventOffset(int minutes, {required bool allDay}) {
    if (allDay) {
      final int days = minutes ~/ 1440;
      return days == 0 ? 'Hari H, 09.00' : 'H-$days, 09.00';
    }
    if (minutes == 0) {
      return 'Saat acara';
    }
    if (minutes % 1440 == 0) {
      return '${minutes ~/ 1440} hari sebelum';
    }
    if (minutes % 60 == 0) {
      return '${minutes ~/ 60} jam sebelum';
    }
    return '$minutes menit sebelum';
  }

  // Layar "Acara baru".
  static const String eventDateLabel = 'Tanggal';
  static const String eventTimeLabel = 'Jam';
  static const String eventRemindMinimum = 'Pilih minimal satu.';
  static String eventRemindAllDayAt(String time) =>
      'Semua pengingat pukul $time.';
  static String eventOffsetDay(int minutes) {
    final int days = minutes ~/ 1440;
    return days == 0 ? 'Hari H' : 'H-$days';
  }

  static const String eventNoteTitle = 'Catatan';
  static const String eventNoteHint = 'Tambahkan catatan';
  static const String eventNotePrivacy = 'Catatan tidak muncul di notifikasi.';
  static const String eventRepeatNone = 'Tidak berulang';

  static const String repeatLabel = 'Ulangi';
  static const String seriesEditTitle = 'Ubah acara berulang';
  static const String seriesDeleteTitle = 'Hapus acara berulang';
  static const String seriesFollowing = 'Ini dan seterusnya';
  static const String seriesAll = 'Semua kemunculan';
  static String seriesMessage(String date) => '"Ini" adalah kemunculan $date.';
  static const String deleteRepeatingTaskBody =
      'Tugas ini dihapus dan pengulangannya berhenti. Kemunculan yang sudah '
      'selesai tetap ada.';
  static const String repeatNone = 'Tidak';
  static const String repeatOff = 'Tidak berulang';
  static const String repeatDaily = 'Harian';
  static const String repeatWeekly = 'Mingguan';
  static const String repeatMonthly = 'Bulanan';
  static const String repeatYearly = 'Tahunan';
  static const String repeatDaysLabel = 'Pada hari';
  static const String repeatEndLabel = 'Berakhir';
  static const String repeatOnLabel = 'Ulangi pada';
  static const String repeatDone = 'Selesai';
  static const String repeatEndNever = 'Tanpa akhir';
  static const String repeatEndDate = 'Pada tanggal';
  static const String repeatEndCount = 'Jumlah kali';
  static const String repeatCountLabel = 'Jumlah';
  static const String repeatEndBeforeStart =
      'Tanggal akhir tidak boleh sebelum tanggal mulai.';
  static const List<String> repeatWeekdayShort = <String>[
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];
  static const List<String> repeatWeekdayFull = <String>[
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static String repeatCountValue(int count) => '$count kali';

  static const String reminderEventTitleHidden = 'Ada acara yang menunggu';
  static const String eventChannelName = 'Pengingat acara';
  static const String eventChannelDescription =
      'Pengingat untuk rapat, kuliah, janji, dan acara lain.';
  static const String reminderDueToday = 'hari ini';
  static const String reminderDueTomorrow = 'besok';

  static String reminderDueInDays(int days) => '$days hari lagi';

  /// [when] dari `reminderDue*`; [time] berbentuk `16.00`, null bila tugas
  /// hanya bertanggal.
  static String reminderBody({required String when, String? time}) {
    final String head = '${when[0].toUpperCase()}${when.substring(1)}';
    return time == null ? head : '$head $time';
  }

  // Penyiapan pengingat dan izin (TASK-P041, FR-P011, SCR-P07). Nada saran
  // yang hangat; penolakan izin bukan galat (RULE-P074).
  static const String remindersTitle = 'Pengingat';
  static const String setupTitle = 'Siapkan pengingatmu';
  static const String setupSubtitle =
      'Biar pengingat langsung muncul di HP-mu. '
      'Semuanya bisa diubah kapan saja.';
  static const String setupStart = 'Mulai pakai $appName';
  static const String setupLater = 'Nanti saja';
  static const String setupFinish = 'Selesai';
  static const String setupFooter = 'Kamu bisa mengubah ini di Pengaturan.';
  static const String permissionActive = 'Aktif';
  static const String permissionInactive = 'Belum aktif';
  static const String permissionChecking = 'Memeriksa...';
  static const String notifRowTitle = 'Izinkan notifikasi';
  static const String notifRowHint =
      'Untuk pengingat tugas, jeda fokus, dan istirahat';
  static const String notifCardDenied =
      'Notifikasi belum menyala, jadi pengingat belum akan muncul. '
      'Kamu bisa menyalakannya di pengaturan HP kapan saja.';
  static const String notifCardOpenSettings = 'Buka pengaturan notifikasi';
  static const String exactCardTitle = 'Pengingat tepat waktu';
  static const String exactCardWhy =
      'Opsional. Tanpa izin alarm dan pengingat, pengingat tetap berjalan, '
      'tetapi bisa terlambat beberapa menit.';
  static const String exactCardOn =
      'Menyala. Pengingat dijadwalkan pada waktu yang tepat.';
  static const String exactCardOpen = 'Buka pengaturan alarm';
  static const String batteryCardTitle =
      'Pengingat terlambat atau tidak muncul?';
  static const String batteryCardIntro =
      'Sebagian HP menghentikan aplikasi di latar belakang untuk menghemat '
      'baterai. Kalau pengingatmu terlambat, coba hal berikut:';
  static const String batteryTipUnrestricted =
      'Izinkan $appName berjalan tanpa pembatasan baterai.';
  static const String batteryTipAutostart =
      'Nyalakan mulai otomatis (autostart) bila HP-mu punya pengaturan itu.';
  static const String batteryTipRecents =
      'Hindari menutup $appName dengan menyapunya dari daftar aplikasi '
      'terbaru. Menghentikan paksa menghapus jadwal pengingat sampai '
      'aplikasi dibuka lagi.';
  static const String batteryOpenBattery = 'Buka pengaturan baterai';
  static const String batteryOpenAppInfo = 'Buka info aplikasi';
  static const String batteryBrandTipsTitle = 'Tips untuk merek tertentu';
  static const String batteryBrandNote =
      'Nama menu berbeda-beda di tiap HP dan versi Android.';
  static const String batteryXiaomiTitle = 'Xiaomi, Redmi, POCO';
  static const String batteryXiaomiTip =
      'Di info aplikasi $appName, nyalakan mulai otomatis dan pilih '
      'penghemat baterai tanpa batasan. Kunci aplikasi di daftar aplikasi '
      'terbaru bila ada pilihannya.';
  static const String batteryOppoTitle = 'Oppo, realme, OnePlus';
  static const String batteryOppoTip =
      'Di info aplikasi $appName, izinkan aktivitas di latar belakang '
      '(jangan dioptimalkan) dan nyalakan mulai otomatis. Matikan '
      'pembekuan aplikasi di latar belakang bila ada.';
  static const String batteryOtherTitle = 'Merek lain';
  static const String batteryOtherTip =
      'Cari pengaturan baterai atau aplikasi di latar belakang di HP-mu, '
      'lalu izinkan $appName berjalan di sana.';
  static const String settingsOpenFailed =
      'Pengaturannya belum bisa dibuka. Coba lewat Pengaturan HP, '
      'pilih Aplikasi, lalu $appName.';
  static const String reminderHintTitle = 'Pengingat belum menyala';
  static const String reminderHintMessage =
      'Nyalakan notifikasi supaya tenggat tugasmu tidak terlewat.';
  static const String reminderHintAction = 'Atur pengingat';

  // Detail tugas dan subtugas (TASK-P033).
  static const String taskNotFoundTitle = 'Tugas tidak ditemukan';
  static const String taskNotFoundMessage = 'Mungkin tugas ini sudah dihapus.';
  static const String subtasksTitle = 'Subtugas';
  static const String subtasksEmpty =
      'Belum ada subtugas. Pecah tugas jadi langkah kecil, ya.';
  static const String addSubtask = 'Tambah subtugas';
  static const String addSubtaskHint = 'mis. Kumpulkan referensi';
  static const String addSubtaskButton = 'Tambah';
  static const String subtaskDeleted = 'Subtugas dihapus.';
  static const String errorSubtaskRequired = 'Tulis nama subtugasnya dulu, ya.';

  static String errorSubtaskTooLong(int max) =>
      'Nama subtugas paling banyak $max karakter.';

  static String subtaskLimitReached(int max) =>
      'Satu tugas bisa punya sampai $max subtugas. '
      'Hapus satu untuk menambah yang baru.';

  static String subtaskCount(int done, int total) => '$done/$total subtugas';

  static String subtaskProgressLabel(int done, int total) =>
      'Kemajuan subtugas: $done dari $total selesai';

  static String deleteSubtask(String title) => 'Hapus subtugas: $title';

  // Beranda (TASK-P034).
  static const String homeGreeting = 'Halo!';

  static String homeGreetingNamed(String name) => 'Halo, $name';
  static const String homeTodayTitle = 'Tugas hari ini';
  static const String homeInProgressTitle = 'Sedang dikerjakan';
  static const String homeCategoriesTitle = 'Kategori';
  static const String homeSeeAll = 'Lihat semua';

  /// Label tab status dengan jumlahnya, mis. "Belum 3".
  static String homeStatusTab(String label, int count) => '$label $count';

  /// Baris lipat tugas selesai di bawah daftar, mis. "Selesai (1)".
  static String homeDoneSection(int count) => 'Selesai ($count)';

  static String percentLabel(int percent) => '$percent%';

  static String focusStartFor(String title) => 'Mulai fokus: $title';
  static const String homeEmptyTitle = 'Belum ada tugas';
  static const String homeEmptyMessage = 'Tambahkan tugas pertamamu.';
  static const String homeTabEmptyTodo = 'Tidak ada tugas yang menunggu.';
  static const String homeTabEmptyDoing =
      'Belum ada yang sedang dikerjakan hari ini.';
  static const String homeTabEmptyDone = 'Belum ada yang selesai hari ini.';
  static const String homeAffirmationStart = 'Mulai dari satu langkah kecil.';
  static const String homeAffirmationCalm =
      'Hari yang tenang. Mulai dari satu langkah kecil.';
  static const String homeAffirmationProgress =
      'Kamu sudah melangkah jauh hari ini.';
  static const String homeAffirmationAllDone =
      'Semua selesai. Kamu sudah melakukan yang terbaik hari ini.';

  // Mockup 8: judul kartu progres memuat sisa tugas.
  static String homeProgressRemaining(int remaining) =>
      '$remaining tugas hari ini';
  static String homeProgressDoneOf(int done, int total) =>
      '$done dari $total selesai';
  static const String homeFilterOpen = 'Filter status tugas';
  static const String homeFilterTitle = 'Tampilkan tugas';
  static const String homeFilterAll = 'Semua';
  static const String homeFilterApply = 'Terapkan';
  static const String homeAllOpenDone = 'Tidak ada tugas yang menunggu.';
  static String homeProgressCount(int done, int total) => '$done dari $total';
  static const String homeProgressCaption = 'tugas selesai';
  static const String homeNoTaskToday = 'Belum ada tugas hari ini.';
  static String homeNextTask(String title, String? time) =>
      time == null ? 'Berikutnya: $title' : 'Berikutnya: $title, $time';
  static const String homeWeekTitle = 'Ringkasan minggu ini';
  static const String homeWeekSleep = 'Tidur';
  static const String homeWeekDone = 'Selesai';
  static const String homeWeekNone = '–';
  static String homeWeekDuration(int minutes) =>
      minutes < 60 ? '${minutes}m' : '${minutes ~/ 60}j ${minutes % 60}m';
  static const String homeFilterEmpty = 'Tidak ada tugas yang cocok.';
  static const String homeCategoryAll = 'Semua';
  static const String homeReschedule = 'Geser';
  static String homeRescheduleSemantics(String title) => 'Geser jadwal: $title';
  static String homePriorityLabel(String priority) => 'Prioritas $priority';
  static String homeTimeRange(String start, String end) => '$start - $end';

  static String homeProgressSemantics(int done, int total, int percent) =>
      '$done dari $total tugas hari ini selesai, $percent persen';

  static String categoryTaskCount(int count) => '$count Tugas';

  static String categoryTileLabel(String name, int count) =>
      '$name, $count tugas belum selesai';

  // Formulir tugas.
  static const String taskNameLabel = 'Nama tugas';
  static const String taskNameHint = 'Apa yang mau kamu kerjakan?';
  static const String descriptionLabel = 'Deskripsi (opsional)';
  static const String categoryLabel = 'Kategori';
  static const String noCategory = 'Tanpa kategori';
  static const String priorityLabel = 'Prioritas';
  static const String priorityHigh = 'Tinggi';
  static const String priorityMedium = 'Sedang';
  static const String priorityLow = 'Rendah';
  static const String dueLabel = 'Tenggat';
  static const String pickDate = 'Pilih tanggal';
  static const String pickTime = 'Pilih jam';
  static const String clearDue = 'Hapus tenggat';

  // Blok waktu tugas (TASK-P072; FR-P021): jam mulai dan selesai pada hari
  // tenggat, dipakai Jadwal.
  static const String timeBlockLabel = 'Blok waktu (opsional)';
  static const String timeBlockHint =
      'Atur kapan kamu mengerjakannya pada hari tenggat.';
  static const String pickStartTime = 'Jam mulai';
  static const String pickEndTime = 'Jam selesai';
  static const String startTimeSemantics = 'Jam mulai blok waktu';
  static const String endTimeSemantics = 'Jam selesai blok waktu';
  static const String clearTimeBlock = 'Hapus blok waktu';
  static const String estimateLabel = 'Estimasi (menit)';
  static const String estimateHint = 'mis. 90';
  static const String statusLabel = 'Status';
  static const String statusTodo = 'Belum';
  static const String statusDoing = 'Dikerjakan';
  static const String statusDone = 'Selesai';
  static const String saveTask = 'Simpan';
  static const String formExpand = 'Perbesar formulir';
  static const String formShrink = 'Perkecil formulir';
  static const String formEdit = 'Ubah';
  static const String formMoreDetails = 'Detail tambahan';
  static const String formMoreDetailsHint =
      'Subtugas, estimasi, catatan, dan blok waktu';

  // Formulir tugas mockup 10: chip pilihan dan detail tambahan.
  static const String chipDate = 'Tanggal';
  static const String chipTime = 'Jam';
  static const String chipCategory = 'Kategori';
  static const String chipRemind = 'Ingatkan';
  static const String chipSubtasks = 'Subtugas';
  static const String chipEstimate = 'Estimasi';
  static const String chipNote = 'Catatan';
  static const String chipTimeBlock = 'Blok waktu';

  // Sheet Lampiran pada formulir tugas (mockup P101).
  static const String chipAttachments = 'Lampiran';
  static const String attachmentsTitle = 'Lampiran';
  static const String attachmentsPickZone = 'Pilih file atau foto';
  static String attachmentsPickHint(int maxMb) =>
      'PDF, gambar, atau dokumen, maks $maxMb MB';
  static String attachmentsListTitle(int count) => 'File ($count)';
  static String attachmentsRemove(String name) => 'Hapus lampiran $name';
  static const String attachmentsDone = 'Selesai';
  static const String attachmentsUnsupported =
      'Tipe file ini belum didukung. Pilih PDF, gambar, Excel, atau Word.';
  static const String attachmentsEmptyFile = 'File ini kosong.';
  static String attachmentsTooLarge(int maxMb) =>
      'File terlalu besar. Maksimal $maxMb MB per file.';
  static String attachmentsLimit(int max) => 'Maksimal $max file per tugas.';
  static const String attachmentsUnreadable =
      'File tidak bisa dibaca. Coba pilih lagi.';
  // Sub-sheet Subtugas, Estimasi, Catatan di formulir tugas (mockup 10,
  // TASK-P103).
  static const String subSheetDone = 'Selesai';
  static const String subtasksSheetAdd = 'Tambah subtugas';
  static String subtaskMoveHandle(String title) => 'Geser subtugas: $title';
  static const String estimateSheetTitle = 'Estimasi';
  static String estimateEquals(int minutes) => 'Setara $minutes menit';
  static const String estimateAiNote =
      'Dipakai Bagi dengan AI untuk menyarankan waktu per hari.';
  static const String estimateUnset = 'Belum diatur';
  static const String estimateMore = 'Tambah estimasi';
  static const String estimateLess = 'Kurangi estimasi';
  static const String estimateQuickTitle = 'Pilihan cepat';
  static const String estimateAllDay = 'Seharian';
  static String estimatePomodoro(int sessions) =>
      'sekitar $sessions sesi Pomodoro';
  static const String noteSheetTitle = 'Catatan';
  static const String noteLinkPickTitle = 'Pilih catatan';
  static const String noteLinkSearchHint = 'Cari catatan';
  static const String noteLinkClear = 'Lepas';
  static const String noteLinkNoMatchTitle = 'Belum ada catatan yang cocok';
  static const String noteLinkNoMatchBody = 'Coba kata kunci lain.';
  static const String noteLinkMoreCategories = 'Kategori berikutnya';
  static const String noteGroupUpcoming = 'Akan datang';
  static const String noteGroupThisWeek = 'Minggu ini';
  static const String noteGroupLastWeek = 'Minggu lalu';
  static const String noteGroupOlder = 'Lebih lama';
  static const String noteLinkEmpty = 'Belum ada catatan belajar.';
  static const String noteMoveTitle = 'Pindahkan catatan?';
  static const String noteMoveBody =
      'Catatan ini sudah terhubung ke tugas lain. Pindahkan ke tugas ini?';
  static const String noteMoveConfirm = 'Pindahkan';
  static const String noteLinksNotSaved =
      'Tugas tersimpan, tetapi ada catatan yang belum terhubung.';
  static String noteCounter(int length, int max) =>
      '${_thousands(length)}/${_thousands(max)}';
  static String _thousands(int value) => value < 1000
      ? '$value'
      : '${value ~/ 1000}.${(value % 1000).toString().padLeft(3, '0')}';
  static const String noteAttachRow = 'Lampirkan dokumen';
  static const String noteLinkRow = 'Hubungkan ke catatan';
  static const String noteLinkedLabel = 'Terhubung ke catatan';
  static const String noteSheetFieldHint =
      'Misalnya: butuh data praktikum dan 3 grafik';
  static String chipSubtasksCount(int count) => '$count subtugas';

  // Tautan lampiran saat kuota penuh (mockup tautan, TASK-P101d).
  static const String storageLabel = 'Penyimpanan';
  static const String storageUnknown = '–';
  static String storageOf(String used, String limit) => '$used dari $limit';
  static const String storageFullTitle = 'Penyimpanan penuh';
  static const String storageFullHint =
      'Hapus file lama untuk menambah file baru.';
  static const String linkSaveTitle = 'Simpan tautan';
  static const String linkSaveSubtitle = 'Tanpa memakai kuota.';
  static String linkLimitReached(int max) =>
      'Batas $max tautan tercapai. Hapus satu tautan untuk menambah.';
  static String linksListTitle(int count, int max) =>
      'Tautan ($count dari $max)';
  static const String linkMenu = 'Menu tautan';
  static const String linkDelete = 'Hapus tautan';
  static const String linkFieldLabel = 'Tautan';
  static const String linkFieldHint = 'https://';
  static const String linkPaste = 'Tempel';
  static const String linkDescriptionLabel = 'Deskripsi';
  static const String linkDescriptionHint = 'Misalnya: Modul praktikum bab 3';
  static String linkUsage(int used, int max) =>
      '$used dari $max tautan terpakai';
  static const String linkUrlInvalid =
      'Tautan harus diawali http:// atau https://.';
  static const String linkDescriptionMissing =
      'Tulis deskripsi singkat agar tautan mudah dikenali.';
  static const String linkSaveAction = 'Simpan tautan';
  static const String linkCancel = 'Batal';
  static const String linkOpenTitle = 'Buka tautan?';
  static const String linkOpenBody = 'Tautan ini akan terbuka di browser.';
  static const String linkOpenAction = 'Buka';
  static const String linkOpenFailed =
      'Tautan belum bisa dibuka. Coba lagi ya.';
  static const String linkCopy = 'Salin tautan';
  static const String linkCopied = 'Tautan disalin.';
  static String linkRowLabel(String description, String shown) =>
      '$description, $shown';
  static const String noteAttachmentsAdd = 'Lampirkan file atau foto';
  static String noteAttachmentsCount(int count) => '$count lampiran';
  static const String attachmentsSomeNotSavedNote =
      'Catatan tersimpan, tetapi sebagian lampiran belum. Buka catatannya lagi untuk menambahkannya.';
  static const String attachmentsSomeNotSaved =
      'Sebagian lampiran belum tersimpan. Buka Ubah tugas untuk menambahkannya lagi.';
  static const String noteLabel = 'Catatan (opsional)';
  static const String pickPriorityTitle = 'Prioritas';
  static const String pickCategoryTitle = 'Kategori';
  static const String priorityUseMatrix = 'Pakai penilaian penting & mendesak';
  static String priorityChipSemantics(String label) => 'Prioritas: $label';

  // Sheet Tenggat dan pengingat (mockup 11).
  static const String dueSheetTitle = 'Tenggat dan pengingat';
  static const String dueSheetDate = 'Tanggal';
  static const String dueSheetTime = 'Jam';
  static const String dueSheetRemind = 'Ingatkan';
  static const String dueSheetDone = 'Selesai';
  static const String dueSheetNeedsDate =
      'Pilih tanggal dulu agar pengingat bisa diatur.';
  static const String dueSheetNoTime = 'Belum diatur';
  static const String reminderAtTime = 'Tepat waktu';
  static String reminderMinutesBefore(int minutes) => '$minutes menit sebelum';
  static String reminderHoursBefore(int hours) => '$hours jam sebelum';
  static String reminderDaysBefore(int days) => '$days hari sebelum';
  static String reminderCount(int count) => '$count pengingat';
  static const String processing = 'Memproses...';
  static const String deleteTask = 'Hapus tugas';

  // Validasi formulir (pesan ramah; server tetap memvalidasi, RULE-P023).
  static const String errorTitleRequired = 'Tulis nama tugasnya dulu, ya.';
  static const String errorEstimateInvalid =
      'Isi estimasi dengan angka 1 sampai 1440 menit.';
  static const String errorTimeBlockNeedsStart = 'Isi jam mulai dulu, ya.';
  static const String errorTimeBlockOrder =
      'Jam selesai harus setelah jam mulai.';

  static String errorTitleTooLong(int max) =>
      'Nama tugas paling banyak $max karakter.';

  static String errorDescriptionTooLong(int max) =>
      'Deskripsi paling banyak $max karakter.';

  // Umpan balik.
  static const String taskAdded = 'Tugas ditambahkan.';
  static const String taskUpdated = 'Perubahan tersimpan.';
  static const String taskDeleted = 'Tugas dihapus.';
  static const String taskDoneSnack = 'Kerja bagus! Satu tugas selesai.';
  static const String editRepeatingTaskTitle = 'Ubah tugas berulang';
  static const String editRepeatingTaskBody =
      'Tugas ini berulang. Mau mengubah yang mana?';
  static const String repeatScopeAll = 'Semua kemunculan';
  static const String repeatScopeFollowing = 'Kemunculan ini dan seterusnya';
  static const String repeatScopeContinue = 'Lanjut';
  static const String deleteTaskTitle = 'Hapus tugas ini?';
  static const String deleteTaskBody =
      'Tugas dan subtugasnya akan dihapus. Tindakan ini tidak bisa dibatalkan.';
  static const String delete = 'Hapus';

  // Tenggat dan keterlambatan (nada tidak menghakimi, RULE-P052).
  static const String today = 'Hari ini';
  static const String tomorrow = 'Besok';
  static const String rescheduleLink = 'Geser jadwal?';
  static const String overdueSameDay = 'Sudah lewat jamnya';

  static String overdueDays(int days) => 'Terlambat $days hari';

  static String estimateMinutes(int minutes) => '$minutes mnt';

  static String estimateHours(int hours) => '$hours jam';

  static String estimateHoursMinutes(int hours, int minutes) =>
      '$hours jam $minutes mnt';

  // Label pembaca layar.
  static String markDone(String title) => 'Tandai selesai: $title';

  static String markNotDone(String title) => 'Tandai belum selesai: $title';

  // Akun: daftar, masuk, lupa sandi, cek email, keluar (TASK-P021).
  static const String emailLabel = 'Email';
  static const String emailHint = 'nama@contoh.com';
  static const String passwordLabel = 'Kata sandi';
  static const String showPassword = 'Tampilkan kata sandi';
  static const String hidePassword = 'Sembunyikan kata sandi';

  static const String signInTitle = 'Masuk ke Relaxplan';
  static const String signInSubtitle =
      'Satu akun untuk Relaxboss dan Relaxplan.';
  static const String signInButton = 'Masuk';
  static const String forgotPasswordLink = 'Lupa kata sandi?';
  static const String noAccountPrompt = 'Belum punya akun?';
  static const String signUpLink = 'Daftar';
  static const String loginInvalid =
      'Email atau kata sandi belum cocok. Coba lagi ya.';

  static const String signUpTitle = 'Buat akunmu';
  static const String signUpSubtitle =
      'Cukup sekali, bisa dipakai di semua produk Relaxboss.';
  static const String nameLabel = 'Nama panggilan';
  static const String nameHint = 'Nama panggilanmu';
  static const String termsLabel =
      'Saya setuju dengan Ketentuan dan Kebijakan Privasi Relaxboss.';
  // Persetujuan di Daftar (mockup 5): kalimat dipecah agar tiap tautan
  // menjadi kontrol 48dp sendiri.
  static const String termsPrefix = 'Saya setuju dengan';
  static const String termsAnd = 'serta';
  static const String termsLinkShort = 'Syarat & Ketentuan';
  static const String privacyLinkShort = 'Kebijakan Privasi';
  static const String termsConsentSemantics =
      'Saya setuju dengan Syarat & Ketentuan serta Kebijakan Privasi';
  // Syarat kata sandi di Daftar; hanya aturan yang benar-benar dipakai
  // server (OQ-P76).
  static String passwordRuleLength(int min) => 'Minimal $min karakter';
  static String passwordRuleSemantics(String rule, {required bool met}) =>
      met ? '$rule, terpenuhi' : '$rule, belum terpenuhi';
  static const String signUpButton = 'Buat akun';
  static const String haveAccountPrompt = 'Sudah punya akun?';

  static const String forgotTitle = 'Lupa kata sandi';
  static const String forgotSubtitle =
      'Masukkan emailmu. Kami kirim tautan untuk membuat kata sandi baru.';
  static const String forgotSend = 'Kirim tautan';
  static const String forgotSentTitle = 'Cek emailmu';
  static const String forgotSentBody =
      'Jika email itu terdaftar, tautan untuk mengatur ulang kata sandi '
      'sudah dikirim. Buka tautannya di browser untuk membuat kata sandi '
      'baru, lalu kembali ke sini untuk masuk.';
  static const String backToSignIn = 'Kembali ke Masuk';

  static const String verifyTitle = 'Cek emailmu';

  static String verifyBody(String email) =>
      'Kami mengirim tautan verifikasi ke $email. '
      'Buka tautannya, lalu kembali ke sini.';
  static const String verifyMailNotSent =
      'Email verifikasi belum terkirim. Tekan "Kirim ulang email" ya.';
  static const String verifyDone = 'Saya sudah verifikasi';
  static const String verifyResend = 'Kirim ulang email';
  static const String verifyNotYet =
      'Emailmu belum terverifikasi. Buka tautan di emailmu dulu, ya.';
  static const String verifyResent = 'Email verifikasi dikirim ulang.';
  static const String verifyResendFailed =
      'Email belum bisa dikirim. Coba lagi nanti.';

  static const String signOutAction = 'Keluar';
  static const String signOutTitle = 'Keluar dari akun?';
  static const String signOutBody =
      'Kamu bisa masuk lagi kapan saja. Tugas dan catatanmu tetap aman.';
  static const String signOutUnsyncedBody =
      'Ada perubahan yang belum tersimpan. '
      'Tugas di HP ini akan dihapus saat kamu keluar. Keluar tetap?';
  static const String signOutFailed = 'Belum bisa keluar. Coba lagi, ya.';

  // Hapus akun dan teks hukum (TASK-P024).
  static const String termsLink = 'Ketentuan penggunaan';
  static const String privacyLink = 'Kebijakan privasi';
  static const String deleteAccountAction = 'Hapus akun';
  static const String deleteAccountTitle = 'Hapus akunmu?';
  static const String deleteAccountBody =
      'Akun ini dipakai di Relaxboss dan Relaxplan. '
      'Semua data ikut terhapus dan tidak bisa dikembalikan.';
  static const String deleteAccountConfirmLabel =
      'Ketik hapus untuk melanjutkan';
  static const String deleteAccountDone = 'Akunmu sudah dihapus.';
  static String legalUpdated(String date) => 'Terakhir diperbarui $date';
  static const String privacySummaryLabel = 'Singkatnya';
  // Naskah awal (OQ-P111): tanpa "mengunduh"; fitur ekspor belum ada.
  static const String privacySummary =
      'Datamu milikmu. Kamu bisa menghapus akunmu beserta datanya kapan saja.';
  static const String legalLoadFailed =
      'Teksnya belum bisa dibuka. Coba lagi, ya.';

  // Pengaturan (TASK-P053, SCR-P18). Nada saran, hangat, tanpa klaim.
  static const String settingsTitle = 'Pengaturan';
  static String settingsFooter(String version) =>
      '$appName v$version · bagian dari ekosistem Relaxboss';
  static const String settingsOpen = 'Buka Pengaturan';
  static const String settingsLoadFailed =
      'Pengaturan belum bisa dibuka. Coba lagi, ya.';
  static const String settingsSaveFailed =
      'Belum bisa menyimpan. Coba lagi, ya.';
  static const String settingsGroupReminders = 'Pengingat';
  static const String settingsGroupDisplay = 'Tampilan & tugas';
  static const String settingsGroupAccount = 'Akun';
  static const String settingsGroupOther = 'Lainnya';
  static const String settingsSoon = 'Fitur ini segera hadir, ya.';
  static const String settingsEditProfile = 'Ubah profil';
  static const String profileChangePhoto = 'Ganti foto';
  static const String profileFullName = 'Nama lengkap';
  static const String profileFullNameHint = 'Nama lengkapmu';
  static const String profileEmail = 'Email';
  static const String profileEmailNote =
      'Email ini dipakai di Relaxboss dan Relaxplan.';
  static const String profileCampus = 'Kampus (opsional)';
  static const String profileCampusHint = 'Contoh: Institut Teknologi Bandung';
  static const String profileMajor = 'Jurusan (opsional)';
  static const String profileMajorHint = 'Contoh: Teknik Kimia';
  static const String profileChangePassword = 'Ubah kata sandi';
  static const String profileSave = 'Simpan perubahan';
  static const String settingsHealthRow = 'Kebiasaan sehat';
  static const String settingsHealthValue = 'Segera hadir';
  static const String settingsThemeRow = 'Tema';
  static const String settingsPriorityRow = 'Cara menilai prioritas';
  static const String settingsPriorityValue = 'Prioritas biasa';
  static const String settingsCategoriesRow = 'Kategori saya';
  static const String themeTitle = 'Tema';
  static const String themePreview = 'Pratinjau';
  static const String themePreviewTask = 'Olah data praktikum';
  static const String themePreviewChip = 'Kuliah';
  static const String themePreviewButton = 'Tombol utama';
  static const String themeApply = 'Terapkan tema';
  static const String themeLavender = 'Lavender';
  static const String themePurple = 'Ungu';
  static const String themeRose = 'Mawar';
  static const String themeMint = 'Mint';
  static const String themeSky = 'Langit';
  static const String themePeach = 'Persik';
  static const String settingsHelpRow = 'Bantuan & umpan balik';
  static const String settingsNotificationsRow = 'Notifikasi';
  static const String settingsNotificationsValue =
      'Atur izin dan panduan penghemat baterai';
  static const String settingsOffsetsRow = 'Waktu pengingat tenggat';
  static const String settingsOffsetsSheetTitle = 'Waktu pengingat';
  static const String settingsOffsetsHint =
      'Pilih kapan kamu mau diingatkan sebelum tenggat. '
      'Berlaku untuk semua tugas yang punya tenggat.';
  static const String settingsOffsetsNone = 'Tidak ada pengingat';
  static const String settingsOffsetsSave = 'Simpan';
  static const String settingsOffsetAtDue = 'Saat tenggat';
  static String settingsOffsetDays(int days) => '$days hari sebelum';
  static String settingsOffsetHours(int hours) => '$hours jam sebelum';
  static String settingsOffsetMinutes(int minutes) => '$minutes menit sebelum';
  static const String settingsDayStartRow = 'Jam awal hari';
  static const String settingsDayStartSheetTitle = 'Jam awal hari';
  static const String settingsDayStartHint =
      'Sebelum jam ini, waktu masih dihitung sebagai hari kemarin. '
      'Berguna kalau kamu sering begadang.';
  static String settingsDayStartValue(int hour) =>
      '${hour.toString().padLeft(2, '0')}.00';
  // Baris dan sheet "Tampilan Jadwal" (TASK-P135): hanya mengatur tab Jadwal,
  // bukan Beranda, jadi namanya "Tampilan jadwal".
  static const String settingsDefaultViewRow = 'Tampilan jadwal';
  static const String settingsScheduleViewTitle = 'Tampilan Jadwal';
  static const String settingsScheduleViewIntro =
      'Pilih tampilan yang terbuka pertama kali saat kamu membuka Jadwal.';
  static const String settingsScheduleViewBadge = 'Bawaan';
  static const String settingsScheduleViewInfo =
      'Kamu tetap bisa mengganti tampilan kapan saja lewat ikon di Jadwal.';
  static const String settingsScheduleViewSave = 'Simpan';
  static const String settingsAboutRow = 'Tentang $appName';
  static const String settingsAboutBody = 'Satu akun dengan Relaxboss.';
  static String settingsAboutVersion(String version) => 'Versi $version';

  // Kontak bantuan (TASK-P054, SCR-P21). Catatan gaya hidup dari bank teks
  // Design (FR-P050, RULE-P046).
  static const String crisisTitle = 'Kontak bantuan';
  static const String crisisIntro =
      'Kalau kamu butuh teman bicara atau bantuan, hubungi kontak di bawah '
      'ini. Kamu tidak harus menghadapinya sendirian.';
  static const String crisisCall = 'Telepon';
  static const String crisisOpenWeb = 'Buka situs';
  static const String crisisDummyLabel =
      'Contoh sementara, bukan kontak yang sebenarnya.';
  static const String crisisLoadFailed = 'Kontak bantuan belum bisa dibuka.';
  static String crisisExtensionHint(String extension) =>
      'Setelah tersambung, tekan $extension bila tidak otomatis.';
  static String crisisCallFailed(String phone) =>
      'Aplikasi telepon tidak bisa dibuka. Hubungi $phone secara manual.';
  static String crisisWebFailed(String url) =>
      'Situs tidak bisa dibuka. Alamatnya: $url';
  static const String lifestyleNote =
      'Ini saran gaya hidup, bukan layanan medis atau diagnosis. Kalau kamu '
      'butuh bantuan, hubungi orang terdekat atau tenaga profesional.';

  // Perbarui aplikasi (TASK-P023, SCR-P22).
  static const String updateTitle = 'Perbarui aplikasi';
  static const String updateMessage =
      'Versi Relaxplan di HP-mu perlu diperbarui. Pasang versi terbaru '
      'tanpa menghapus aplikasinya dulu, supaya tugasmu di HP ini tetap ada.';
  static const String updateCheckAgain = 'Cek lagi';
  static const String updateStillRequired = 'Versi ini masih perlu diperbarui.';

  // Validasi formulir akun (pesan ramah; server tetap memvalidasi).
  static const String errorEmailRequired = 'Isi emailmu dulu, ya.';
  static const String errorEmailInvalid = 'Format email belum benar.';
  static const String errorPasswordRequired = 'Isi kata sandimu dulu, ya.';
  static const String errorNameRequired = 'Isi namamu dulu, ya.';
  static const String errorTermsRequired =
      'Centang dulu bahwa kamu setuju dengan ketentuan.';

  static String errorPasswordTooShort(int min) =>
      'Kata sandi minimal $min karakter.';

  static String errorPasswordTooLong(int max) =>
      'Kata sandi maksimal $max karakter.';

  static String errorNameTooLong(int max) => 'Nama maksimal $max karakter.';

  static String errorEmailTooLong(int max) => 'Email maksimal $max karakter.';

  // Onboarding (TASK-P035, SCR-P02). Teks dari bank teks Design bagian 8.
  static const String onboardingSkip = 'Lewati';
  static const String onboardingNext = 'Lanjut';
  static const String onboardingCreateAccount = 'Buat akun';
  static const String onboardingHaveAccount = 'Saya sudah punya akun';
  static const String onboardingTasksTitle = 'Atur tugas, tetap tenang.';
  static const String onboardingTasksBody =
      'Semua tugas kuliah dan organisasimu ada di satu tempat, '
      'tanpa bikin pusing.';
  static const String onboardingSplitTitle = 'Biar AI yang membagi tugasnya';
  static const String onboardingSplitBody =
      'Masukkan tugas dan batas waktunya. $appName membagi progresnya per '
      'hari, kamu tinggal klik Terapkan.';
  static const String onboardingFocusTitle =
      'Fokus sebentar, istirahat dengan tenang';
  static const String onboardingFocusBody =
      'Timer Pomodoro mengingatkan kamu minum air dan meregangkan badan. '
      'Hanya mengingatkan, tidak pernah memaksa.';
  static const String onboardingRestTitle = 'Tidurmu juga penting';
  static const String onboardingRestBody =
      'Kami mengingatkanmu untuk istirahat dengan lembut, tanpa menghakimi.';

  // Isi contoh pada ilustrasi Onboarding (TASK-P083, mockup O1 s.d. O4).
  // Dekoratif: tidak dibaca TalkBack dan bukan data pengguna.
  static const String onboardingDemoTask1 = 'Laporan Praktikum';
  static const String onboardingDemoTask2 = 'Rapat Himpunan';
  static const String onboardingDemoTask3 = 'Baca Bab 3';
  static const String onboardingDemoDone = 'Kirim tugas';
  static const String onboardingDemoTag1 = 'Penting';
  static const String onboardingDemoTag2 = 'Organisasi';
  static const String onboardingDemoTag3 = 'Santai';
  static const String onboardingDemoPlanTitle = 'Laporan Praktikum · 5 hari';
  static const String onboardingDemoPercent = '20%';
  static const String onboardingDemoStep1 = 'Sen: Kerangka & data';
  static const String onboardingDemoStep2 = 'Sel: Bab Pendahuluan';
  static const String onboardingDemoTimer = '25:00';
  static const String onboardingDemoWater = 'Minum air dulu';
  static const String onboardingDemoStretch = 'Regangkan badan';
  static const String onboardingDemoRest =
      'Yuk istirahat, biar kualitas tidur terjaga.';
  static const String onboardingDemoKind =
      'Kamu sudah melakukan yang terbaik hari ini.';

  /// Teks tersembunyi `PageIndicator` (CMP-P17) untuk TalkBack.
  static String pageIndicatorLabel(int current, int total) =>
      'Langkah $current dari $total';

  // Status sinkron dan offline (TASK-P035, CMP-P15, CMP-P16).
  static const String syncChipSaved = 'Tersimpan';
  static const String syncChipPending = 'Menunggu sinkron';
  static const String syncChipOffline = 'Offline';
  static const String syncChipSemanticsPrefix = 'Status sinkron';
  static const String offlineBannerMessage =
      'Kamu sedang offline. Tugasmu tetap tersimpan dan akan tersinkron nanti.';
  static const String offlineBannerAction = 'Mengerti';

  static String syncChipSemantics(String label) =>
      '$syncChipSemanticsPrefix: $label';

  // Sinkron (TASK-P031). Nada hangat, tanpa istilah teknis.
  static const String syncOffline =
      'Kamu sedang offline. Perubahanmu aman di HP ini dan akan dikirim nanti.';
  static const String syncPaused =
      'Server sedang sibuk. Coba lagi sebentar lagi, ya.';
  static const String syncFailed =
      'Belum bisa menyinkronkan. Perubahanmu tetap aman di HP ini.';
  static const String syncRecovered =
      'Beberapa perubahan tidak bisa disimpan di server, '
      'jadi dikembalikan ke versi terakhir yang tersimpan.';

  // Galat jaringan dan API (pesan ramah, tanpa detail teknis; RULE-P039).
  static const String errorOffline =
      'Belum bisa tersambung. Periksa internetmu, ya.';
  static const String errorTimeout =
      'Server terlalu lama menjawab. Coba lagi sebentar lagi.';
  static const String errorUnauthenticated =
      'Sesimu sudah berakhir. Silakan masuk lagi.';
  static const String errorForbidden = 'Kamu belum bisa mengakses ini.';
  static const String errorNotFound = 'Yang kamu cari tidak ditemukan.';
  static const String errorValidation = 'Periksa lagi isianmu, ya.';
  static const String errorRateLimited =
      'Terlalu banyak percobaan. Coba lagi sebentar lagi.';
  static const String errorServiceUnavailable =
      'Layanan belum tersedia. Coba lagi nanti.';
  static const String errorServer =
      'Server sedang bermasalah. Coba lagi nanti.';
  static const String errorGeneric = 'Ada yang belum berjalan. Coba lagi, ya.';

  // Consent AI Relaxplan (TASK-P022, FR-P002). Teks consent sendiri dari
  // server; di sini hanya tombol dan keterangan.
  static const String consentAccept = 'Setuju dan lanjut';
  static const String consentDecline = 'Nanti saja';
  static const String consentLoading = 'Memuat persetujuan';
  static const String consentNeedsInternet =
      'Butuh internet untuk menampilkan persetujuan ini.';
  static const String consentSaveFailed =
      'Persetujuanmu belum tersimpan. Coba lagi, ya.';

  // Bagi dengan AI (TASK-P050, SCR-P13 s.d. P17). Tanpa nama teori dan tanpa
  // klaim (RULE-P084).
  static const String splitTitle = 'Bagi dengan AI';
  static const String splitIntro =
      'Ceritakan tugasmu, nanti AI membagi progresnya per hari.';
  static const String splitStartLabel = 'Mulai';
  static const String splitDeadlineLabel = 'Deadline';
  static const String splitMinutesLabel = 'Waktu per hari';
  static const String splitMinutesDecrease = 'Kurangi waktu per hari';
  static const String splitMinutesIncrease = 'Tambah waktu per hari';
  static const String splitSkipLabel = 'Hari yang dilewati';
  // Keterangan estimasi di formulir dan pratinjau (FR-P012a, mockup 2026-12-19;
  // tanpa klaim ilmiah, FR-P017).
  static const String splitEstimateSuggested = 'Disarankan dari estimasi';
  static const String splitEstimateFieldLabel = 'Estimasi (opsional)';
  static const String splitMinutesEdited = 'Kamu ubah sendiri';
  static const String splitMinutesRestore = 'Kembalikan ke saran';
  static String splitPlanEnough(int minutes) =>
      'Rencana $minutes menit, cukup untuk estimasimu.';
  static String splitShortfallTitle(int plan, int estimate) =>
      'Rencana ini $plan menit, estimasimu $estimate menit.';
  static const String splitShortfallHint =
      'Mungkin belum cukup. Kamu tetap bisa lanjut.';
  static const String splitAdvancedTitle = 'Opsi lanjutan';
  static const String splitAdvancedSubtitle = 'Jam belajar, pengingat, catatan';
  static String splitShortfallUse(String label) => 'Pakai $label';
  static const String splitShortfallAddTime = 'Tambah waktu';
  static String splitSkipDay(String day) => 'Lewati hari $day';
  static const String splitPeriodLabel = 'Jam belajar favorit';
  static const String splitPeriodMorning = 'Pagi';
  static const String splitPeriodNoon = 'Siang';
  static const String splitPeriodAfternoon = 'Sore';
  static const String splitPeriodEvening = 'Malam';
  static const String splitRemindLabel = 'Ingatkan saya';
  static const String splitNoteLabel = 'Catatan (opsional)';
  static const String splitNoteHint = 'Misal: fokus ke analisis grafik dulu';
  static const String splitPrivacyNote =
      'Hanya isian di formulir ini yang dikirim untuk disusun AI.';
  static const String splitSubmit = 'Buat pembagian';
  static const String splitCheckFields = 'Ada isian yang perlu dicek, ya.';
  static const String splitErrorDeadlineRequired = 'Pilih tenggatnya dulu, ya.';
  static const String splitErrorDeadlinePast =
      'Tenggatnya sudah lewat. Pilih hari ini atau sesudahnya.';
  static const String splitErrorDeadlineBeforeStart =
      'Tenggat tidak boleh sebelum tanggal mulai.';
  static String splitErrorRangeTooLong(int max) =>
      'Rentangnya terlalu panjang. Maksimal $max hari.';
  static const String splitErrorAllSkipped =
      'Semua harinya dilewati. Sisakan setidaknya satu hari.';
  static const String splitErrorMinutes =
      'Isi waktu per hari dengan angka 1 sampai 1440 menit.';
  static String splitErrorNoteTooLong(int max) =>
      'Catatan maksimal $max karakter.';
  static const String splitLoadingTitle = 'Sedang menyusun jadwalmu';

  /// Langkah yang berganti tiap 2,5 detik saat menunggu usulan (TASK-P145).
  /// Netral dan sesuai proses nyata: AI tidak menerima data tidur
  /// (RULE-P082), jadi tidak ada langkah "menghindari jam tidur".
  static const List<String> splitLoadingSteps = <String>[
    'Sebentar ya, kami membagi tugas dengan porsi yang nyaman.',
    'Mencari jam yang pas',
    'Menyesuaikan porsi tiap hari',
    'Hampir selesai',
  ];

  /// Muncul setelah sekitar 10 detik menunggu.
  static const String splitLoadingPatience = 'Sebentar lagi ya';

  static const String splitFailedTitle = 'AI belum bisa menyusun jadwal';
  static const String splitFailedMessage =
      'Sepertinya sedang sibuk. Tugasmu belum hilang, kok.';
  static const String splitNeedsInternet = 'Bagi dengan AI butuh internet.';
  static const String splitManual = 'Atur jadwal sendiri';
  static const String splitEditInput = 'Ubah isian';
  static const String splitInputTitle = 'Tugas yang kamu isi';
  static const String splitInputEdit = 'Ubah';
  static String splitInputSummary(String title, String range, String perDay) =>
      '$title · $range · $perDay per hari';
  static const String splitRearrange = 'Susun ulang';
  static const String splitPreviewTitle = 'Pratinjau jadwal';
  static const String splitPreviewIntro =
      'Kamu bisa mengubah porsi, jam, atau hari sebelum menerapkan.';
  static const String splitMethodNote =
      'Metode: dicicil bertahap, supaya tugas tidak menumpuk di hari terakhir.';
  static String splitPreviewMeta(int days, String perDay) =>
      'Tersisa $days hari · rata-rata $perDay per hari';
  static const String splitRelaxed = 'Longgar';
  static const String splitDense = 'Padat';
  static const String splitTight = 'Mepet';
  static String splitDayWhen(String date, String detail) => '$date · $detail';
  static String splitConflictWith(String title, String? time) =>
      time == null ? 'Bentrok dengan $title' : 'Bentrok dengan $title $time';
  static const String splitAdjust = 'Atur ulang';
  static const String splitEndLabel = 'Selesai';
  static const String splitPortionLabel = 'Porsi';
  static String splitDeadlineChip(String date) => 'Deadline · $date';
  static const String splitRestTitle = 'Hari istirahat';
  static const String splitRestNote = 'Dilewati sesuai pilihanmu.';
  static String splitEditDay(String date) => 'Ubah porsi atau hari $date';
  static String splitCloseDay(String date) => 'Tutup pengaturan $date';
  static const String splitAiLabel = 'Saran AI';
  static const String splitFallbackNote =
      'AI belum bisa menulis judulnya, jadi tiap bagian diberi nama sederhana.';
  static String splitDayMeta(String date, int percent) => '$date · $percent%';
  static String splitPortionValue(int percent) => '$percent%';
  static String splitStepUp(String date) => 'Tambah porsi $date';
  static String splitStepDown(String date) => 'Kurangi porsi $date';
  static const String splitMoveDay = 'Pindah hari';
  static const String splitMoveHelp = 'Pilih hari baru';
  static const String splitRemoveDay = 'Hapus hari';
  static const String splitEvenOut = 'Ratakan porsi';
  static const String splitTotalOk = 'Total 100%';
  static String splitTotalOff(int total, int difference) => difference < 0
      ? 'Total $total%, kurang ${-difference}%.'
      : 'Total $total%, lebih $difference%.';
  static const String splitTotalHint =
      'Totalnya harus 100% sebelum jadwal bisa diterapkan.';
  static const String splitApply = 'Terapkan';
  static const String splitApplyFailed =
      'Jadwalnya belum bisa diterapkan. Pilihanmu masih di sini, coba lagi ya.';
  static String splitFallbackPart(int number, int total) =>
      'Bagian $number dari $total';
  static String splitQuotaLeft(int remaining) => remaining > 0
      ? 'Sisa jatah Bagi dengan AI hari ini: $remaining kali.'
      : 'Jatah Bagi dengan AI hari ini sudah habis. Besok tersedia lagi.';
  static const String splitAppliedTitle = 'Jadwal berhasil ditambahkan';
  static String splitAppliedMessage(int count) =>
      '$count bagian tugas sudah masuk ke daftar dan jadwalmu.';
  static String splitAppliedWhen(String date, String range) => '$date · $range';
  static String splitAppliedMore(int count) => '+$count lainnya';
  static const String splitSeeSchedule = 'Lihat jadwal';
  static const String splitBackHome = 'Kembali ke Beranda';
  static const String splitUndo = 'Batalkan';
  static const String splitUndoHintLead = 'Kamu bisa membatalkan ';
  static String splitUndoHintCountdown(int seconds) => 'dalam $seconds detik';
  static const String splitUndoHintTail = '.';
  static const String splitUndone =
      'Pembagian dibatalkan. Tugasnya sudah dihapus lagi.';
  static const String splitUndoBlocked =
      'Sebagian tugas sudah kamu ubah statusnya, jadi tidak ikut dibatalkan. '
      'Kamu bisa menghapusnya satu per satu.';
  static const String splitUndoNothing =
      'Tugasnya sudah tidak ada, jadi tidak ada yang perlu dibatalkan.';
  static String splitRetryIn(int seconds) => 'Coba lagi dalam $seconds detik';
  static String splitDailyBack(String wait) =>
      'Jatahnya kembali sekitar $wait lagi.';
  static const String aiHintTitle = 'Tugas menumpuk?';
  static const String aiHintMessage = 'Biar AI membagi progresnya per hari.';

  // Kotak Notifikasi (TASK-P079; SCR-P33, FR-P027). Hangat, tanpa rasa
  // bersalah (RULE-P046).
  static const String inboxTitle = 'Notifikasi';
  static const String inboxOpen = 'Buka Notifikasi';

  static String inboxOpenUnread(int count) =>
      'Buka Notifikasi, $count belum dibaca';
  static const String inboxEmptyTitle = 'Belum ada notifikasi';
  static const String inboxEmptyMessage =
      'Pengingat yang sudah berbunyi akan muncul di sini.';
  static const String inboxRetentionNote =
      'Riwayat pengingat disimpan di HP-mu selama 30 hari.';
  static const String inboxLoadFailed =
      'Notifikasi belum bisa dimuat. Coba lagi ya.';
  static const String inboxMarkAllRead = 'Tandai semua dibaca';
  static const String inboxUnread = 'Belum dibaca';
  static const String inboxSnooze = 'Tunda';
  static const String inboxSnoozeTitle = 'Ingatkan lagi';
  static const String inboxSnoozeTomorrow = 'Besok pagi';

  static String inboxSnoozeIn(int minutes) {
    if (minutes < 60) {
      return '$minutes menit lagi';
    }
    return '${minutes ~/ 60} jam lagi';
  }

  /// Sisa waktu di sheet Pengingat (mockup 28): "30 menit lagi", "2 jam lagi".
  static String reminderSheetIn(int minutes) {
    if (minutes < 60) {
      return '$minutes menit lagi';
    }
    return '${minutes ~/ 60} jam lagi';
  }

  static String inboxSnoozedUntil(String time) => 'Ditunda sampai $time';
  static String inboxSnoozedDone(String time) =>
      'Oke, kami ingatkan lagi pukul $time.';
  static const String inboxSnoozeFailed =
      'Belum bisa menunda sekarang. Coba lagi ya.';
  static const String inboxDeleted = 'Notifikasi dihapus.';
  static const String inboxDeleteFailed =
      'Notifikasi belum bisa dihapus. Coba lagi ya.';
  static const String inboxRestoreFailed =
      'Notifikasi belum bisa dikembalikan.';
  static const String inboxYesterday = 'Kemarin';

  // Selaras mockup 27 (TASK-P083 kelompok N): tab, grup hari, waktu relatif.
  static const String inboxTabAll = 'Semua';
  static const String inboxTabTasks = 'Tugas';
  static const String inboxTabRest = 'Istirahat';
  static const String inboxGroupToday = 'Hari ini';
  static const String inboxFooter = 'Itu semua untuk saat ini. Kamu hebat.';
  static const String inboxTabEmptyMessage = 'Belum ada notifikasi di tab ini.';
  static const String inboxSwipeHint = 'Geser ke kiri untuk Tunda atau Hapus';

  // Notifikasi belum aktif (mockup 46) dan galat umum (mockup 47).
  static const String notifOffTitle = 'Notifikasi belum aktif';
  static const String notifOffMessage =
      'Pengingat tugas dan istirahat belum bisa muncul di HP-mu.';
  static const String notifOffOpenSettings = 'Buka pengaturan HP';
  static const String notifOffLater = 'Nanti saja';
  static const String notifOffOpenFailed =
      'Pengaturan HP belum bisa dibuka. Coba buka lewat Info aplikasi, ya.';
  static const String notifOffTaskReminder = 'Pengingat tugas';
  static const String notifOffFocusBreak = 'Jeda fokus';
  static const String notifOffSleepReminder = 'Pengingat tidur';
  static const String notifOffHint = 'Aktifkan notifikasi untuk memakai ini.';
  static const String serverErrorTitle = 'Ada yang belum berjalan';
  static const String serverErrorMessage =
      'Bukan salahmu. Coba lagi sebentar, tugasmu aman.';
  static const String serverErrorBackHome = 'Kembali ke Beranda';
  static String serverErrorCode(String code) => 'Kode: $code';

  static String inboxSnoozeItem(String title) => 'Tunda: $title';
  static String inboxDeleteItem(String title) => 'Hapus: $title';

  // Navigasi bawah (TASK-P072; CMP-P06, OQ-DP2).
  static const String navHome = 'Beranda';
  static const String navSchedule = 'Jadwal';
  static const String navFocus = 'Fokus';
  static const String navNotes = 'Catatan';
  static const String navBarLabel = 'Navigasi utama';

  // Catatan: tempat sementara sampai Fase 3.
  static const String notesTitle = 'Catatan';
  static const String notesSoonTitle = 'Segera hadir';
  static const String noteTracker = 'Tracker';
  static const String noteSearchHint = 'Cari topik atau tugas';
  static const String noteSearchOpen = 'Cari';
  static const String notePinned = 'Disematkan';
  static const String noteSwipeHint = 'Geser ke kiri untuk Sematkan atau Hapus';
  static const String notePin = 'Sematkan';
  static const String noteUnpin = 'Lepas sematan';
  static const String noteDeleteTitle = 'Hapus catatan ini?';
  static const String noteDeleteBody =
      'Catatan yang dihapus tidak bisa dikembalikan.';
  static const String noteEmptyTitle = 'Belum ada catatan';
  static const String noteEmptyBody = 'Catatan belajarmu akan tampil di sini.';
  static const String noteErrorTitle = 'Catatan belum bisa dibuka';
  static const String noteErrorBody = 'Coba tutup lalu buka lagi aplikasinya.';
  static String noteToday(String date) => 'Hari ini · $date';
  static String noteFocusMinutes(int minutes) => '$minutes menit fokus';

  // Catatan baru dan ubah (TASK-P093; SCR catatan, mockup 22).
  static const String noteAdd = 'Tambah catatan';
  static const String noteNewTitle = 'Catatan baru';
  static const String noteEditTitle = 'Ubah catatan';
  static const String noteDetailMore = 'Menu catatan';
  static const String noteDetailLinked = 'Terhubung ke tugas';
  static String noteDetailPercent(int percent) => '$percent%';
  static const String noteDetailEncourage =
      'Kamu sudah belajar hari ini. Itu sudah cukup berharga.';
  static const String noteSaveShort = 'Simpan';
  static const String noteSaveButton = 'Simpan catatan';
  static const String noteTopicLabel = 'Topik yang dipelajari';
  static const String noteTopicHint = 'Misal: Hukum I Termodinamika';
  static const String noteLinkLabel = 'Hubungkan ke tugas';
  static const String noteLinkHint = 'Pilih tugas (opsional)';
  static const String noteLinkRelated = 'Tugas terkait';
  static const String noteLinkRemove = 'Lepas tugas';
  static const String noteBodyLabel = 'Isi catatan';
  static const String noteBodyHint =
      'Tulis poin penting atau ringkasan yang kamu pahami...';
  static const String noteUnderstandingLabel = 'Seberapa paham kamu hari ini?';
  static const String noteUnderstanding1 = 'Bingung';
  static const String noteUnderstanding2 = 'Cukup paham';
  static const String noteUnderstanding3 = 'Paham';
  static const String noteDateSemantics = 'Tanggal catatan';
  static const String noteCategorySemantics = 'Kategori catatan';
  static const String noteCategoryHint = 'Kategori';
  static const String noteCategoryTitle = 'Pilih kategori';
  static const String noteTopicRequired = 'Tulis topiknya dulu, ya.';
  static const String noteTopicTooLong = 'Topik terlalu panjang.';
  static const String noteBodyTooLong = 'Isi catatan terlalu panjang.';
  static const String noteSaved = 'Catatan tersimpan.';
  static const String noteNotFoundTitle = 'Catatan tidak ditemukan';
  static const String noteNotFoundBody = 'Catatan ini mungkin sudah dihapus.';

  // Tracker belajar (TASK-P095; mockup 24; FR-P031).
  static const String trackerWeekTitle = 'Minggu ini';
  static String trackerDaysSummary(int days) =>
      '$days dari 7 hari kamu belajar';
  static const String trackerDaysNone =
      'Belum ada hari belajar minggu ini. Mulai kapan saja kamu siap.';
  static const String trackerNotesLabel = 'Tersimpan';
  static String trackerNotesValue(int count) => '$count catatan';
  static const String trackerFocusLabel = 'Waktu fokus';
  static String trackerTopicsValue(int count) => '$count topik';
  static const String trackerTopicsLabel = 'Dipelajari';
  static const String trackerPerTask = 'Per tugas';
  static const String trackerPerTaskEmpty =
      'Catatan yang kamu tautkan ke tugas akan tampil di sini.';
  static String trackerTaskNotes(int count) => '$count catatan';
  static String trackerTaskMeta(int count, int? percent) => percent == null
      ? trackerTaskNotes(count)
      : '${trackerTaskNotes(count)} · $percent%';
  static const String trackerRecentTopics = 'Topik terakhir dipelajari';
  static String trackerDaySemantics(String date, {required bool studied}) =>
      studied ? '$date, ada kegiatan belajar' : date;
  static String trackerPercent(int percent) => '$percent%';
  static String trackerTaskSemantics(String title, int notes, int? percent) =>
      percent == null
      ? '$title, ${trackerTaskNotes(notes)}'
      : '$title, ${trackerTaskNotes(notes)}, selesai $percent persen';

  // Jadwal: minggu dan pilih tampilan (TASK-P073; SCR-P24, SCR-P26).
  static const String scheduleTitle = 'Jadwal';
  static const String viewPickerOpen = 'Pilih tampilan';
  static const String viewPickerTitle = 'Pilih tampilan';
  static const String viewWeekLabel = 'Minggu';
  static const String viewMonthLabel = 'Bulan';
  static const String viewListLabel = 'Daftar';
  static const String viewListHint = 'Semua tugas dalam satu daftar.';
  static const String viewScheduleLabel = 'Jadwal';
  static const String viewScheduleHint = 'Tugas berdasarkan jam dan hari.';
  static const String viewEisenhowerLabel = 'Eisenhower';
  static const String viewEisenhowerHint =
      'Dikelompokkan penting dan mendesak.';
  static const String viewKanbanLabel = 'Kanban';
  static const String viewKanbanHint = 'Dipindahkan antar status.';
  static const String viewSoon = 'Segera hadir';
  static const String viewApply = 'Terapkan tampilan';
  static const String weekPrevious = 'Minggu sebelumnya';
  static const String weekNext = 'Minggu berikutnya';
  static const String monthPrevious = 'Bulan sebelumnya';
  static const String monthNext = 'Bulan berikutnya';

  // Bentrok blok waktu (FR-P022): saran, bukan larangan; tanpa warna merah.
  static const String conflict = 'Bentrok';
  static const String conflictSemantics = 'Bentrok dengan blok lain';
  static const String rescheduleBlock = 'Atur ulang';
  static String rescheduleBlockSemantics(String title) =>
      'Atur ulang waktu $title';
  static const String scheduleDayConflict = 'ada bentrok';
  static const String scheduleDayEvent = 'ada acara';
  static const String weekStripLabel = 'Pilih tanggal';
  static const String scheduleAllDayTitle = 'Tanpa jam tertentu';
  static const String scheduleEmptyTitle = 'Belum ada tugas di hari ini';
  static const String scheduleEmptyMessage =
      'Hari yang lega. Tambahkan tugas bila perlu.';
  static const String fromAi = 'Dari AI';

  static String scheduleTaskCount(int count) =>
      count == 0 ? 'Tidak ada tugas' : '$count tugas';

  static String scheduleBlockLabel(String time, String title) =>
      '$time: $title';

  // Jadwal minggu selaras mockup 13 (TASK-P083, kelompok J).
  static String scheduleConflictSummary(int count, {required bool isToday}) =>
      '$count jadwal bentrok di ${isToday ? 'hari ini' : 'tanggal ini'}';
  static const String scheduleSleepRow = 'Waktu tidur';
  static String portionValue(int percent) => '$percent%';
  static String portionSemantics(int percent) => 'Porsi $percent persen';

  // Jadwal bulan selaras mockup 14 (TASK-P083, kelompok J).
  static String monthAddTask({required bool isToday}) =>
      'Tambah tugas di ${isToday ? 'hari ini' : 'tanggal ini'}';

  // Detail tugas selaras mockup 15 (TASK-P083, kelompok D).
  static const String detailDateLabel = 'Tanggal';
  static const String detailTimeLabel = 'Waktu';
  static String detailPartOf(String title) => 'Bagian dari: $title';

  // Detail tugas selaras mockup 12 (TASK-P083, ulang).
  static const String detailStatusLabel = 'Status';
  static String detailRemindAt(String offset) =>
      'Ingatkan ${offset[0].toLowerCase()}${offset.substring(1)}';
  static String detailEstimate(String value) => 'Estimasi $value';
  static const String detailEveryDay = 'Tiap hari';
  static const String detailEveryWeek = 'Tiap minggu';
  static const String detailEveryMonth = 'Tiap bulan';
  static const String detailEveryYear = 'Tiap tahun';
  static const String deleteSubtaskBody = 'Subtugas ini akan dihapus.';
  static const String detailNotesTitle = 'Catatan belajar';

  // Lampiran di Detail tugas dan Penampil Dokumen (mockup P101b).
  static const String detailAttachmentsTitle = 'Lampiran';
  static const String detailAttachmentOpen = 'Buka';
  static const String detailAttachmentQueued = 'Menunggu diunggah';
  static const String detailAttachmentFailed = 'Gagal diunggah';
  static String viewerSubtitle(String? taskTitle) =>
      taskTitle == null ? 'Lampiran' : 'Lampiran · $taskTitle';
  static const String viewerMenu = 'Menu lampiran';
  static const String viewerDownload = 'Unduh';
  static const String viewerSaved = 'Berkas tersimpan.';
  static const String viewerOpenExternal = 'Buka dengan aplikasi lain';
  static const String viewerDetach = 'Lepas dari tugas';
  static const String viewerOpening = 'Membuka dokumen...';
  static const String viewerFailed = 'Dokumen belum bisa dibuka. Coba lagi ya.';
  static const String viewerNoApp =
      'Belum ada aplikasi di perangkat ini yang bisa membuka file ini.';
  static const String viewerRetry = 'Coba lagi';
  static const String viewerGone = 'Lampiran ini sudah tidak ada.';
  static const String detachTitle = 'Lepas lampiran?';
  static const String detachMessage =
      'File ini dilepas dari tugas dan dihapus dari akunmu.';
  static const String detachConfirm = 'Lepas';
  static const String detailEncouragement =
      'Sedikit demi sedikit, kamu pasti sampai.';
  static const String detailStatusMenu = 'Ubah status';

  // Kategori saya (mockup 40 dan 41, FR-P034).
  static const String categoriesTitle = 'Kategori saya';
  static const String categoriesSubtitle =
      'Atur kategori supaya tugasmu mudah dikenali.';
  static const String categoriesNewShort = 'Baru';
  static const String categoriesAdd = 'Tambah kategori baru';
  static const String categoryDefaultChip = 'Bawaan';
  static String categoriesTaskCount(int count) => '$count tugas';
  static String categoryMoveHandle(String name) => 'Geser untuk urutkan $name';
  static String categoryOptions(String name) => 'Opsi untuk $name';
  static const String categoryEditAction = 'Ubah';
  static const String categoryDeleteAction = 'Hapus';
  static const String categoryNewTitle = 'Kategori baru';
  static const String categoryEditTitle = 'Ubah kategori';
  static const String categoryNameLabel = 'Nama kategori';
  static const String categoryNameHint = 'Contoh: Magang';
  static const String categoryNameRequired = 'Isi nama kategorinya dulu.';
  static const String categoryColorLabel = 'Warna';
  static const String categoryIconLabel = 'Ikon';
  static const String categoryPreviewLabel = 'Pratinjau';
  static const String categoryDefaultNote =
      'Kategori bawaan hanya bisa diganti ikonnya.';
  static const String categorySave = 'Simpan kategori';
  static const String categorySaveFailed =
      'Kategori belum tersimpan. Coba lagi, ya.';
  static const String categoryDeleteTitle = 'Hapus kategori?';
  static String categoryDeleteMessage(String name) =>
      'Tugas di "$name" pindah ke Tanpa kategori. Tugasnya tidak dihapus.';
  static const Map<String, String> categoryColorNames = <String, String>{
    'lavender': 'Lavender',
    'sky': 'Sky',
    'mint': 'Mint',
    'peach': 'Peach',
  };
  static const Map<String, String> categoryIconNames = <String, String>{
    'briefcase': 'Tas kerja',
    'book-open': 'Buku',
    'users': 'Orang',
    'heart': 'Hati',
    'coffee': 'Cangkir',
    'sparkles': 'Kilau',
    'graduation-cap': 'Topi wisuda',
    'moon': 'Bulan',
  };

  // Statistik (SCR-P39, mockup 43).
  static const String statsTitle = 'Statistik';
  static const String statsThisWeek = 'Minggu ini';
  static const String statsThisMonth = 'Bulan ini';
  static const String statsPreviousWeek = 'Minggu sebelumnya';
  static const String statsNextWeek = 'Minggu berikutnya';
  static const String statsDone = 'Tugas selesai';
  static const String statsFocus = 'Waktu fokus';
  static const String statsSleep = 'Rata-rata tidur';
  static const String statsPerDay = 'Tugas selesai per hari';
  static const String statsPerCategory = 'Berdasarkan kategori';
  static const String statsNoCategory = 'Tanpa kategori';
  static const String statsRecap = 'Rekap minggu ini';
  static const String statsEncourage =
      'Tidak apa-apa kalau ada hari yang kurang. '
      'Yang penting kamu terus mencoba.';
  static String statsPraise(int n) =>
      'Minggu yang baik! Kamu sudah menyelesaikan $n tugas. '
      'Itu bukan hal kecil.';
  static String statsTaskCount(int n) => '$n tugas';
  static String statsDuration(int seconds) {
    final int minutes = seconds ~/ 60;
    return minutes < 60 ? '${minutes}m' : '${minutes ~/ 60}j ${minutes % 60}m';
  }

  static const List<String> statsDays = <String>[
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];
  static const List<String> statsMonths = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  static String statsRange(DateTime from, DateTime to) =>
      '${from.day} ${statsMonths[from.month - 1]} - '
      '${to.day} ${statsMonths[to.month - 1]}';
  static const List<String> statsDayNames = <String>[
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];
  static String statsSummary(int n, List<String> days) =>
      '$n tugas selesai, terbanyak di ${days.join(' dan ')}.';

  // Statistik, tab Bulan ini.
  static const List<String> statsMonthNames = <String>[
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  static String statsMonthTitle(DateTime month) =>
      '${statsMonthNames[month.month - 1]} ${month.year}';
  static const String statsPreviousMonth = 'Bulan sebelumnya';
  static const String statsNextMonth = 'Bulan berikutnya';
  static const String statsMonthWarm = 'Bulan yang hangat.';
  static String statsMonthPraiseNow(int n, int day) =>
      'Sudah $n tugas kamu selesaikan sampai tanggal $day. '
      'Terus pelan-pelan ya.';
  static String statsMonthPraisePast(int n, String month) =>
      '$n tugas kamu selesaikan sepanjang $month. Terus pelan-pelan ya.';
  static String statsMonthUp(int n, String previous) =>
      'Naik $n dari $previous';
  static const String statsMonthPerWeek = 'Tugas selesai per minggu';
  static String statsWeekLabel(DateTime from, DateTime to) =>
      from.month == to.month
      ? '${from.day}–${to.day} ${statsMonths[to.month - 1]}'
      : '${from.day} ${statsMonths[from.month - 1]}–'
            '${to.day} ${statsMonths[to.month - 1]}';
  static String statsMonthSummary(int n, String week) =>
      '$n tugas selesai, terbanyak di minggu $week.';
  static const String statsMonthDays = 'Hari kamu menyelesaikan tugas';
  static String statsMonthDaysCount(int done, int total) =>
      '$done dari $total hari kamu menyelesaikan tugas';
  static const String statsMonthLegend = 'Ada tugas selesai';
  static String statsMonthDayLabel(int day, String month, bool done) =>
      done ? '$day $month, ada tugas selesai' : '$day $month';
  static const String statsMonthHighlights = 'Sorotan bulan ini';
  static String statsBestWeek(String week) => 'Minggu terbaikmu: $week';
  static String statsBestWeekBody(int tasks, int focusSeconds) =>
      '$tasks tugas dan ${statsDuration(focusSeconds)} fokus';
  static const String statsLongestFocus = 'Sesi fokus terpanjang';
  static String statsLongestFocusBody(int minutes) => '$minutes menit';

  // Rincian Waktu fokus (mockup Waktu fokus, FR-P033).
  static String focusTimeTotal(bool month) =>
      month ? 'Total bulan ini' : 'Total minggu ini';
  static String focusTimeSessions(int n, int averageMinutes) =>
      '$n sesi Pomodoro, rata-rata $averageMinutes menit.';
  static const String focusTimeEmpty =
      'Belum ada sesi fokus di sini. Tidak apa-apa, mulai kapan pun '
      'kamu siap.';
  static const String focusTimePerDay = 'Fokus per hari';
  static const String focusTimePerWeek = 'Fokus per minggu';
  static String focusTimeWeekShort(int index) => 'M${index + 1}';
  static String focusTimeBarLabel(String label, int seconds) =>
      '$label: ${statsDuration(seconds)}';
  static String focusTimeLong(int seconds) {
    final int minutes = seconds ~/ 60;
    if (minutes < 60) {
      return '$minutes menit';
    }
    return minutes % 60 == 0
        ? '${minutes ~/ 60} jam'
        : '${minutes ~/ 60} jam ${minutes % 60} menit';
  }

  static String focusTimeSummary(int seconds, String best) =>
      '${focusTimeLong(seconds)} fokus, terbanyak di $best.';
  static String focusTimeWeekName(int index) => 'minggu ke-${index + 1}';
  static const String focusTimeHours = 'Jam paling fokus';
  static String focusTimeWindow(int start) =>
      '${start.toString().padLeft(2, '0')}–'
      '${(start + 3).toString().padLeft(2, '0')}';
  static String focusTimeBestWindow(String part) =>
      'Kamu paling fokus di $part hari. Coba jadwalkan tugas berat di jam '
      'itu.';
  static const List<String> focusTimeDayParts = <String>[
    'pagi',
    'pagi',
    'siang',
    'sore',
    'malam',
    'malam',
  ];
  static String focusTimeWindowTotal(String range, int seconds) => seconds == 0
      ? 'Belum ada sesi fokus di jam $range.'
      : 'Di jam $range kamu fokus ${focusTimeLong(seconds)}.';
  static const String focusTimePerTask = 'Per tugas';
  static String focusTimeTaskCaption(String title, int seconds) =>
      '$title – ${statsDuration(seconds)}';
  static const String focusTimeThanks =
      'Setiap sesi kecil itu berarti. Terima kasih sudah bertahan.';

  // Statistik, Tidur & istirahat (mockup Tidur & istirahat, FR-P033).
  static const String sleepStatsTitle = 'Tidur & istirahat';
  static String sleepStatsAverage(bool month) =>
      month ? 'Rata-rata tidur bulan ini' : 'Rata-rata tidur minggu ini';
  static String sleepStatsTarget(int minutes) =>
      'Target ${sleepTargetValue(minutes)}';
  static const String sleepStatsPerNight = 'Tidur per malam';
  static const String sleepStatsPerWeek = 'Tidur per minggu';
  static const String sleepStatsNoData =
      'Belum ada tidur yang dicatat di periode ini, jadi grafik ini masih '
      'kosong.';
  static String sleepStatsChartSummary(int nights, String average) =>
      '$nights malam dicatat, rata-rata $average.';
  static const String sleepStatsHabits = 'Kebiasaan tidurmu';
  static const String sleepStatsAvgBed = 'Jam tidur rata-rata';
  static const String sleepStatsAvgWake = 'Bangun rata-rata';
  static const String sleepStatsConflicts = 'Bentrok jam tidur';
  static String sleepStatsConflictCount(int count) => '$count kali';
  static const String sleepStatsStepTitle =
      'Satu langkah kecil untuk malam ini';
  static String sleepStatsStepBody(String bedtime) =>
      'Geser tugas yang melewati jam ${clockText(bedtime)} ke besok pagi. '
      'Tidurmu juga penting.';
  static const String sleepStatsStepAction = 'Lihat jadwal malam ini';
  static const String sleepStatsReminder = 'Pengingat tidur';
  static const String sleepStatsReminderCaption = 'Atur di Pengaturan';

  // Kartu catat tidur (TASK-P124; mockup Kartu catat tidur, FR-P035).
  static const String sleepCardTitle = 'Semalam tidur jam berapa?';
  static const String sleepCardRecordedTitle = 'Tidurmu semalam';
  static String sleepCardTitleFor(String dateLabel) =>
      'Tidur sebelum $dateLabel';
  static String sleepCardRecordedTitleFor(String dateLabel) =>
      'Tidurmu sebelum $dateLabel';
  static const String sleepCardLastNight = 'Semalam';
  static const String sleepCardBed = 'Tidur';
  static const String sleepCardWake = 'Bangun';
  static const String sleepCardDurationLabel = 'Durasi';
  static String sleepCardDuration(int minutes) =>
      '${minutes ~/ 60} j ${minutes % 60} m';
  static const String sleepCardSave = 'Simpan';
  static const String sleepCardEdit = 'Ubah';
  static const String sleepCardDelete = 'Hapus';
  static const String sleepCardIssueRange = 'Durasi harus antara 1 dan 16 jam.';
  static const String sleepCardIssueSame =
      'Jam bangun tidak boleh sama dengan jam tidur.';
  static const String sleepCardPrivacy =
      'Disimpan di HP-mu dan akunmu, tidak dikirim ke AI.';
  static const String sleepCardDeleteTitle = 'Hapus catatan tidur?';
  static String sleepCardDeleteMessage(String dateLabel) =>
      'Catatan tidur untuk $dateLabel akan dihapus.';
  static String sleepCardDay(DateTime date) =>
      '${statsDays[date.weekday - 1]}, ${date.day} '
      '${statsMonths[date.month - 1]}';

  // Rekap minggu (SCR-P42, mockup 44, FR-P033).
  static const String recapTitle = 'Minggu ini, kamu sudah luar biasa';
  static const String recapTitleQuiet = 'Minggu ini boleh berjalan pelan';
  static const String recapSubtitle =
      'Terima kasih sudah merawat dirimu sambil menyelesaikan tugas.';
  static const String recapDoneLabel = 'tugas selesai';
  static const String recapNone = 'Belum ada tugas selesai minggu ini.';
  static String recapDetail(int n, List<String> parts) =>
      '$n tugas selesai: ${parts.join(', ')}.';
  static const String recapFocusCaption = 'Waktu fokus';
  static String recapSleepCaption(String target) =>
      'Rata-rata tidur, target $target';
  static String recapTarget(int minutes) => minutes % 60 == 0
      ? '${minutes ~/ 60} jam'
      : '${minutes ~/ 60} jam ${minutes % 60} menit';
  static String recapBest(List<String> days) =>
      '${days.join(' dan ')}, hari terbaikmu.';
  static const String recapBestLabel = 'Bagian terbaik';
  static const String recapMoodTitle = 'Bagaimana perasaanmu minggu ini?';
  static const List<String> recapMoods = <String>[
    'Capek',
    'Biasa saja',
    'Senang',
  ];
  static const String recapMoodNote =
      'Hanya untuk refleksi. Tidak pernah dinilai atau dibagikan.';
  static const String recapAiTitle =
      'Mau Relaxplan membantu membagi tugas minggu depan?';
  static const String recapAiAction = 'Bagi dengan AI';
  static const String recapShare = 'Bagikan rekap';
  static const String recapClose = 'Tutup';

  // Bagikan rekap (lanjutan SCR-P42).
  static const String shareCardTitle = 'Rekap Relaxplan';
  static const String shareHeadline = 'Minggu ini, aku sudah luar biasa';
  static const String shareSessionUnit = 'Pomodoro';
  static String shareSessions(int n) => '$n sesi';
  static const String shareFocusUnit = 'fokus';
  static const String shareBestUnit = 'hari terbaik';
  static const String shareTasksLabel = 'Yang selesai';
  static const String shareSleepUnit = 'rata-rata tidur';
  static const String shareSaved = 'Kartu tersimpan di galeri.';
  static const String shareFailed =
      'Kartu belum bisa dibagikan. Coba lagi, ya.';
  static const String shareSaveFailed =
      'Gambar belum bisa disimpan. Coba lagi ya.';
  static const String sharePermissionTitle = 'Izin simpan belum diberikan';
  static const String sharePermissionBody =
      'Tanpa izin ini, kartu belum bisa disimpan ke galeri. Kamu bisa '
      'membukanya di pengaturan, atau bagikan saja.';
  static const String sharePermissionSettings = 'Buka pengaturan';
  static const String sharePermissionShareInstead = 'Bagikan saja';
  static const String shareOthers = 'Lainnya';
  static const String shareAppName = 'Relaxplan';
  static const String shareTagline = 'Atur tugas, tetap tenang.';
  static const String shareStyleTitle = 'Gaya kartu';
  static const List<String> shareStyles = <String>[
    'Ringkas',
    'Kategori',
    'Fokus',
  ];
  static const String shareShowTitle = 'Tampilkan di kartu';
  static const List<String> shareOptions = <String>[
    'Nama tugas',
    'Data tidur',
    'Namaku',
  ];
  static const String shareOptionNote =
      'Kartu tetap bersih tanpa detail pribadi';
  static const String shareAction = 'Bagikan';
  static const String shareSave = 'Simpan ke galeri';
  static const String shareFileName = 'Rekap minggu ini.png';
  static const String sharePrivacyNote =
      'Kartu dibuat di perangkat sebagai gambar dan dibagikan hanya jika '
      'kamu memilihnya—tidak ada yang diposting otomatis. Gambar bebas dari '
      'data pribadi kecuali sakelar diaktifkan, dan perbandingan dengan orang '
      'lain tidak pernah ditampilkan.';

  // Tampilan Daftar.
  static const String listTitle = 'Daftar';
  static const String listGroupOverdue = 'Terlambat';
  static const String listGroupToday = 'Hari ini';
  static const String listGroupTomorrow = 'Besok';
  static const String listGroupLater = 'Nanti';
  static const String listGroupNoDue = 'Tanpa tenggat';
  static const String listFilterOpen = 'Filter status';
  static const String listFilterTitle = 'Tampilkan tugas';
  static const String listFilterApply = 'Terapkan';
  static const String listFilterEmpty = 'Tidak ada tugas untuk filter ini.';
}
