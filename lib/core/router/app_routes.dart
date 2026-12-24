/// Daftar jalur navigasi.
abstract final class AppRoutes {
  static const String home = '/';

  /// Layar tunggu singkat selama token dan ringkasan akun dibaca dari
  /// penyimpanan aman (tanpa jaringan).
  static const String splash = '/splash';

  /// Onboarding (SCR-P02): slide pengenalan untuk tamu, sekali per
  /// perangkat, sebelum Masuk atau Daftar.
  static const String onboarding = '/welcome';

  /// Layar akun untuk tamu (SCR-P03 s.d. P05) dan cek email (SCR-P06).
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String forgotPassword = '/forgot-password';
  static const String verifyEmail = '/verify-email';

  /// Hapus akun (SCR-P20): tersedia untuk akun yang sudah masuk, termasuk
  /// yang emailnya belum terverifikasi.
  static const String deleteAccount = '/delete-account';

  /// Teks Ketentuan dan Kebijakan privasi: dapat dibuka siapa pun, juga
  /// sebelum masuk (layar Daftar).
  static const String terms = '/legal/terms';
  static const String privacy = '/legal/privacy';

  /// Kontak bantuan (SCR-P21, FR-P050): terbuka di semua keadaan sesi.
  static const String crisisContacts = '/crisis-contacts';

  /// Penyiapan pengingat (SCR-P07). `setup` hanya dipakai sekali setelah
  /// masuk (diarahkan router); `reminders` membukanya lagi dari Pengaturan
  /// (TASK-P053).
  static const String setup = '/setup';
  static const String reminders = '/reminders';

  /// Daftar pengingat acara (FR-P055).
  static const String events = '/events';

  /// Pengaturan (SCR-P18, FR-P051).
  static const String settings = '/settings';

  /// Ubah profil (sub-layar SCR-P18, mockup 39); baru halaman, belum menyimpan
  /// (OQ-P25, OQ-P97).
  static const String editProfile = '/settings/profile';

  /// Tentang Relaxplan.
  static const String about = '/settings/about';

  /// Kirim masukan (hanya tampilan, OQ-P108).
  static const String feedback = '/settings/feedback';

  /// Bantuan dan umpan balik (hanya tampilan, OQ-P108).
  static const String help = '/settings/help';

  /// Ubah kata sandi (hanya tampilan, OQ-P107).
  static const String changePassword = '/settings/password';

  /// Kategori saya (mockup 40 dan 41, FR-P034).
  static const String categorySettings = '/settings/categories';

  /// Tema warna (SCR-P38, mockup 37); baru halaman, belum menyimpan.
  static const String statistics = '/statistics';

  /// Rincian Waktu fokus (mockup Waktu fokus); kueri [statsMonthQuery] dan
  /// [statsOffsetQuery] memilih periode awal.
  static const String statsFocus = '/statistics/focus';
  static const String statsMonthQuery = 'month';
  static const String statsOffsetQuery = 'offset';

  static String statsFocusPath({bool month = false, int offset = 0}) => Uri(
    path: statsFocus,
    queryParameters: <String, String>{
      if (month) statsMonthQuery: '1',
      if (offset != 0) statsOffsetQuery: '$offset',
    },
  ).toString();

  /// Rincian Tidur & istirahat (mockup Tidur & istirahat); kueri periode
  /// sama dengan [statsFocus]. Angka tidur dari catatan manual (P123).
  static const String statsSleep = '/statistics/sleep';

  static String statsSleepPath({bool month = false, int offset = 0}) => Uri(
    path: statsSleep,
    queryParameters: <String, String>{
      if (month) statsMonthQuery: '1',
      if (offset != 0) statsOffsetQuery: '$offset',
    },
  ).toString();

  /// Rekap minggu (SCR-P42, mockup 44).
  static const String statsRecap = '/statistics/recap';

  /// Bagikan rekap: pratinjau kartu; belum membagikan (OQ-P100d).
  static const String statsShare = '/statistics/recap/share';
  static const String themeSettings = '/settings/theme';

  /// Cara menilai prioritas (FR-P040, hanya tampilan).
  /// Tampilan Kanban (kolom status tugas).
  static const String kanban = '/tasks/kanban';

  /// Tampilan Eisenhower (FR-P040, hanya tampilan).
  static const String eisenhower = '/tasks/eisenhower';

  static const String priorityMethod = '/settings/priority';

  /// Pengaturan tidur dan istirahat (SCR-P31, FR-P025).
  static const String sleepSettings = '/settings/sleep';

  /// Kotak Notifikasi (SCR-P33, FR-P027): riwayat pengingat lokal.
  static const String notifications = '/notifications';
  static const String tasks = '/tasks';

  /// Galat umum layar penuh (mockup 47); `code` (mis. ERR-502) hanya teks.
  /// Baru halaman: belum ada alur yang membukanya otomatis.
  static const String serverError = '/server-error';
  static const String errorCodeQuery = 'code';

  /// Pengingat layar penuh saat HP terkunci (mockup 29).
  static const String reminderScreen = '/reminder/:id';

  static String reminderScreenPath(String taskId) =>
      '/reminder/${Uri.encodeComponent(taskId)}';

  /// Catatan (tab Catatan): tempat sementara sampai Fase 3.
  static const String notes = '/notes';

  /// Catatan baru dan ubah catatan (TASK-P093, FR-P030); di luar bilah bawah.
  static const String noteNew = '/note/new';

  /// Catatan baru yang sudah terhubung ke tugas [taskId].
  static String noteNewForTask(String taskId) =>
      '$noteNew?task=${Uri.encodeQueryComponent(taskId)}';

  /// Detail catatan (SCR-P37, mockup 34); "Ubah" di sana membuka formulir.
  static const String noteDetail = '/note/:id';
  static String notePath(String id) => '/note/$id';
  static const String noteEdit = '/note/:id/edit';
  static String noteEditPath(String id) => '/note/$id/edit';

  /// Pencarian tugas (SCR-P34, FR-P027).
  static const String search = '/search';

  /// Pencarian khusus tugas dari tab Jadwal.
  static const String taskSearch = '/search/tasks';

  /// Pencarian khusus catatan dari tab Catatan.
  static const String noteSearch = '/search/notes';

  /// Bagi dengan AI (SCR-P13 s.d. P17, FR-P012).
  static const String split = '/split';

  /// Nama parameter kueri untuk memfilter layar Tugas menurut kategori.
  static const String categoryQuery = 'category';

  /// Parameter kueri tampilan tab Jadwal (SCR-P24 s.d. P26): [viewWeek]
  /// (bawaan), [viewMonth] (SCR-P25), atau [viewList] (daftar tugas,
  /// SCR-P12).
  static const String viewQuery = 'view';
  static const String viewWeek = 'week';
  static const String viewMonth = 'month';
  static const String viewList = 'list';

  /// Jadwal atau Tugas; [categoryId] membatasi daftar pada satu kategori
  /// (selalu tampilan daftar), [view] memilih tampilan tab Jadwal.
  static String tasksPath({String? categoryId, String? view}) {
    final Map<String, String> query = <String, String>{
      categoryQuery: ?categoryId,
      viewQuery: ?view,
    };
    if (query.isEmpty) {
      return tasks;
    }
    return Uri(path: tasks, queryParameters: query).toString();
  }

  /// Detail tugas (SCR-P11); parameter jalur `id` adalah ID tugas.
  static const String taskDetail = '/tasks/:id';

  static String taskDetailPath(String id) =>
      '/tasks/${Uri.encodeComponent(id)}';

  /// Penampil Dokumen (mockup P101b); parameter jalur `id` adalah ID lampiran.
  static const String attachment = '/attachment/:id';

  static String attachmentPath(String id) =>
      '/attachment/${Uri.encodeComponent(id)}';

  /// Fokus (SCR-P27, P28, P30; FR-P023): tab Fokus di navigasi bawah.
  /// Parameter kueri [focusTaskQuery] mengikat sesi ke satu tugas.
  static const String focus = '/focus';
  static const String focusTaskQuery = 'task';

  static String focusPath({String? taskId}) {
    if (taskId == null) {
      return focus;
    }
    return Uri(
      path: focus,
      queryParameters: <String, String>{focusTaskQuery: taskId},
    ).toString();
  }
}
