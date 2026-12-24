/// Token ukuran tetap (Design bagian 2 dan 3).
abstract final class RbSize {
  /// Target sentuh minimal 48 x 48 dp (NFR-P03).
  static const double touchTarget = 48;

  static const double icon = 24;
  static const double iconSmall = 20;

  /// Ikon centang kecil di atas nama hari pada pemilih hari (mockup 9).
  static const double iconTiny = 14;

  /// Ikon baris status "Waktu per hari" (Bagi dengan AI).
  static const double iconStatus = 16;
  static const double chipHeight = 32;

  /// Chip rapat di kartu timeline Jadwal (mockup 13).
  static const double chipHeightDense = 24;
  static const double progressBarHeight = 8;
  static const double navAddButton = 52;

  /// Navigasi bawah (CMP-P06): tinggi minimal bar dan pil tint item aktif.
  static const double navBarHeight = 64;
  static const double navPillWidth = 56;
  static const double navPillHeight = 32;

  /// Wadah ikon pada `EmptyState`.
  static const double illustration = 96;

  /// Panel ilustrasi slide Onboarding (SCR-P02): perbandingan lebar dibagi
  /// tinggi, jarak isi dari tepi panel, dan cincin timer pada slide fokus.
  static const double onboardingPanelAspect = 1;
  static const double onboardingPanelInset = 16;
  static const double onboardingDial = 112;
  static const double onboardingDialStroke = 8;

  /// Lingkaran putih berisi ikon penanda di panel slide Onboarding (mockup
  /// Onboarding ulang; pengganti sementara ilustrasi).
  static const double onboardingPlaceholderCircle = 48;

  /// Lingkaran ikon di kepala layar Penyiapan (SCR-P07).
  static const double setupIconCircle = 56;

  /// Titik `PageIndicator` (CMP-P17): lingkaran tidak aktif dan pil aktif.
  static const double pageDot = 8;
  static const double pageDotActiveWidth = 24;

  /// Tinggi satu segmen penanda langkah (CMP-P17 varian segmen, mockup 9).
  static const double stepSegmentHeight = 4;

  /// Lebar garis: biasa dan terpilih (Design bagian 2).
  static const double borderWidth = 1;
  static const double borderWidthSelected = 2;

  /// Kotak centang bulat pada kartu tugas (area sentuh tetap [touchTarget]).
  static const double checkbox = 24;

  /// Cincin progres harian di Beranda (CMP-P05) dan tebal garisnya.
  static const double progressRing = 72;

  /// Lebar minimum kartu Tanggal dan Waktu di Detail tugas (mockup 15).
  static const double detailWhenCardMin = 140;
  static const double progressRingStroke = 8;

  /// Lebar kartu "Sedang dikerjakan" dan ubin kategori di Beranda.
  static const double inProgressCardWidth = 260;
  static const double categoryTileWidth = 120;

  /// Lingkaran ikon kecil di ubin kategori (mockup B, TASK-P083).
  static const double categoryTileIconCircle = 32;

  /// Tombol bulat 40dp (area sentuh tetap [touchTarget]): ikon AI dan avatar
  /// di bar atas Beranda, serta tombol putar di kartu "Sedang dikerjakan".
  static const double circleButton = 40;

  /// Lingkaran ilustrasi keadaan kosong Beranda (mockup 9) dan ikonnya.
  static const double homeEmptyIconCircle = 96;
  static const double homeEmptyIcon = 36;

  /// Ilustrasi meja belajar di Beranda kosong (P151; rasio 925:600).
  static const double homeEmptyIllustrationWidth = 240;
  static const double homeEmptyIllustrationHeight = 156;

  /// Layar memuat Bagi dengan AI (mockup 10, TASK-P145): panel `tint` 200 dp
  /// berisi empat blok pil, satu sparkle, dan dua titik; serta baris
  /// kerangka (kartu, dua batang teks, dan pil).
  static const double splitLoadingPanelHeight = 200;
  static const double splitLoadingHalo = 96;
  static const double splitLoadingCore = 56;
  static const double splitLoadingSparkle = 28;
  static const double splitLoadingBarWidth = 20;
  static const double splitLoadingBarMax = 48;
  static const double skeletonRowHeight = 64;
  static const double skeletonBarHeight = 10;
  static const double skeletonAvatar = 32;

  /// Lingkaran putih di belakang ikon pada ubin kategori (CMP-P04).
  static const double categoryIconCircle = 40;

  /// Baris pengaturan (CMP-P13): tinggi minimal dan kotak ikon pastel.
  static const double settingsRowHeight = 56;
  static const double settingsIconBox = 40;

  /// Ubah profil (mockup 39): lingkaran avatar dan lencana kamera.
  static const double profileAvatar = 96;
  static const double profileCameraBadge = 32;

  /// Pegangan seret pada sheet.
  static const double dragHandleWidth = 40;
  static const double dragHandleHeight = 4;

  /// Cincin timer Fokus (SCR-P28) dan tebal garisnya.
  static const double focusDial = 240;
  static const double focusDialStroke = 10;
  static const double focusDialCompact = 140;
  static const double focusDialStrokeCompact = 6;

  /// Tombol mulai bulat di layar siap mulai Fokus (mockup 17), titik siklus
  /// sesi, dan kotak ikon kategori pada kartu tugas.
  static const double focusPlayButton = 72;
  static const double focusCycleDot = 12;
  static const double focusTaskIconBox = 40;

  /// Layar berjalan (mockup 18): tombol bulat samping, garis aksen kiri
  /// kartu tugas, serta titik ujung busur cincin dan tepi putihnya.
  static const double focusSideButton = 56;
  static const double focusTaskAccent = 4;
  static const double focusKnobBorder = 3;

  /// Lingkaran ikon pada ringkasan sesi (SCR-P30).
  static const double summaryIconCircle = 88;

  /// Lingkaran ikon pada sesi dihentikan (mockup 26).
  static const double stoppedIconCircle = 64;

  /// Jadwal minggu (CMP-P19): lebar kolom jam pada timeline dan titik
  /// penanda jumlah tugas di bawah tanggal.
  static const double timelineTimeColumn = 48;
  static const double sleepBlockHeight = 72;
  static const double priorityPillMaxWidth = 140;
  static const double weekDot = 6;

  /// Pil angka tanggal pada `WeekStrip` (CMP-P19).
  static const double weekDayPill = 40;

  /// Ikon penanda bentrok pada sel `MonthGrid` (SCR-P25).
  static const double monthMarker = 14;

  /// Lingkaran angka tanggal pada `MonthGrid` (mockup 19).
  static const double monthDayPill = 32;

  /// Jadwal minggu (mockup 13): aksen kiri blok, lebar minimal pemilih
  /// Minggu/Bulan, dan lebar layar minimal untuk blok berdampingan.
  static const double timelineAccent = 4;
  static const double scheduleSwitchWidth = 156;
  static const double sideBySideMinWidth = 340;

  /// Garis waktu pratinjau Bagi dengan AI (mockup 11): lebar rel di kiri
  /// kartu dan titik penanda hari.
  static const double splitRailWidth = 24;
  static const double splitRailDot = 10;

  /// Lingkaran ikon pada kartu hari istirahat dan tombol ubah hari.
  static const double splitRestIconCircle = 32;
  static const double splitRailIcon = 16;

  /// Dialog bentrok jam tidur (mockup 28): kotak ikon bulan di atas judul.
  static const double sleepDialogIconTile = 48;

  /// Lingkaran ikon di layar sukses dan gagal Bagi dengan AI (mockup 16
  /// dan 17).
  static const double splitStatusIcon = 64;

  /// Lingkaran sukses Terapkan (TASK-P145) dengan centang dan enam titik
  /// yang menyebar dari 12 ke 28 dp di luar tepinya.
  static const double splitSuccessCircle = 72;
  static const double splitSuccessCheck = 36;
  static const double splitSuccessDot = 6;
  static const double splitSuccessDotNear = 12;
  static const double splitSuccessDotFar = 28;
  static const double trackerDayCircle = 36;
  static const double trackerTaskIcon = 40;
  static const double trackerStatIcon = 20;

  /// Lebar satu tombol aksi (Tunda, Hapus) yang terbuka saat baris
  /// Notifikasi digeser (CMP-P23, mockup 27); ikut membesar bersama teks.
  static const double inboxActionWidth = 72;

  /// Lebar isi baris di bawah ini: jam dan titik disembunyikan (baris
  /// menyempit saat digeser, mockup 31).
  static const double inboxRowTrailingMin = 200;

  /// Strip prioritas di sisi kiri kartu tugas Beranda dan titik kategori.
  static const double priorityStripWidth = 4;
  static const double categoryDot = 8;

  /// Lebar menu filter status Beranda.
  static const double filterMenuWidth = 240;
}
