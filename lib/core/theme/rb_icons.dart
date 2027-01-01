import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Satu set ikon aplikasi: Lucide (RULE-P051). Semua ikon dipakai lewat
/// kelas ini agar penggantian nama atau paket cukup di satu berkas.
abstract final class RbIcons {
  static const IconData add = LucideIcons.plus;
  static const IconData warning = LucideIcons.triangleAlert;
  static const IconData minus = LucideIcons.minus;
  static const IconData dragHandle = LucideIcons.gripVertical;
  static const IconData back = LucideIcons.arrowLeft;
  static const IconData arrowUp = LucideIcons.arrowUp;
  static const IconData arrowRight = LucideIcons.arrowRight;
  static const IconData check = LucideIcons.check;
  static const IconData statToday = LucideIcons.target;
  static const IconData statCycle = LucideIcons.repeat;
  static const IconData close = LucideIcons.x;
  static const IconData fullScreen = LucideIcons.maximize2;
  static const IconData exitFullScreen = LucideIcons.minimize2;
  static const IconData calendar = LucideIcons.calendar;
  static const IconData clock = LucideIcons.clock;
  static const IconData flag = LucideIcons.flag;

  /// Bendera terisi pada sheet Prioritas (Lucide hanya punya garis).
  static const IconData flagFilled = Icons.flag_rounded;
  static const IconData heart = LucideIcons.heart;
  static const IconData estimate = LucideIcons.hourglass;
  static const IconData doing = LucideIcons.timer;
  static const IconData focus = LucideIcons.timer;
  static const IconData breakTime = LucideIcons.coffee;
  static const IconData water = LucideIcons.droplet;
  static const IconData stretch = LucideIcons.activity;
  static const IconData eyeRest = LucideIcons.eye;
  static const IconData delete = LucideIcons.trash2;
  static const IconData notePin = LucideIcons.pin;
  static const IconData noteLink = LucideIcons.link;
  static const IconData expand = LucideIcons.chevronDown;
  static const IconData collapse = LucideIcons.chevronUp;
  static const IconData tasksEmpty = LucideIcons.clipboardList;
  static const IconData errorField = LucideIcons.info;
  static const IconData uncategorized = LucideIcons.tag;
  static const IconData subtasks = LucideIcons.listChecks;
  static const IconData edit = LucideIcons.pencil;
  static const IconData more = LucideIcons.ellipsisVertical;
  static const IconData mail = LucideIcons.mail;
  static const IconData mailCheck = LucideIcons.mailCheck;

  // Sheet Bagikan ke (rekap).
  static const IconData shareStory = LucideIcons.image;
  static const IconData shareChat = LucideIcons.messageCircle;
  static const IconData shareCopy = LucideIcons.copy;
  static const IconData shareMore = LucideIcons.ellipsis;
  static const IconData signOut = LucideIcons.logOut;
  static const IconData account = LucideIcons.user;
  static const IconData terms = LucideIcons.fileText;
  static const IconData attachment = LucideIcons.paperclip;
  static const IconData folder = LucideIcons.folder;
  static const IconData file = LucideIcons.file;
  static const IconData fileText = LucideIcons.fileText;
  static const IconData fileImage = LucideIcons.image;
  static const IconData fileSheet = LucideIcons.fileSpreadsheet;
  static const IconData errorCircle = LucideIcons.circleAlert;
  static const IconData upload = LucideIcons.upload;
  static const IconData unlink = LucideIcons.unlink;
  static const IconData download = LucideIcons.download;
  static const IconData privacy = LucideIcons.shieldCheck;
  static const IconData showPassword = LucideIcons.eye;
  static const IconData hidePassword = LucideIcons.eyeOff;
  static const IconData update = LucideIcons.download;
  static const IconData bell = LucideIcons.bell;
  static const IconData bellOff = LucideIcons.bellOff;
  static const IconData cloudOff = LucideIcons.cloudOff;
  static const IconData theme = LucideIcons.palette;
  static const IconData feedback = LucideIcons.messageCircle;
  static const IconData alarm = LucideIcons.alarmClock;
  static const IconData search = LucideIcons.search;
  static const IconData openUp = LucideIcons.arrowUpRight;
  static const IconData filter = LucideIcons.slidersHorizontal;

  /// Pintasan "Acara saya" di bar atas Jadwal.
  static const IconData events = LucideIcons.calendarClock;
  static const IconData repeat = LucideIcons.repeat;

  // Navigasi bawah (CMP-P06, OQ-DP2).
  static const IconData navHome = LucideIcons.house;
  static const IconData navSchedule = LucideIcons.calendar;
  static const IconData navFocus = LucideIcons.timer;
  static const IconData navNotes = LucideIcons.notebookPen;

  // Jadwal (SCR-P24, SCR-P26): pemilih tampilan dan geser minggu.
  static const IconData viewPicker = LucideIcons.layoutGrid;
  static const IconData viewWeek = LucideIcons.calendar;
  static const IconData viewList = LucideIcons.list;
  static const IconData viewEisenhower = LucideIcons.grid2x2;
  static const IconData viewKanban = LucideIcons.columns3;
  static const IconData play = LucideIcons.play;
  static const IconData stop = LucideIcons.square;
  static const IconData wave = LucideIcons.audioLines;
  static const IconData chevronLeft = LucideIcons.chevronLeft;

  /// Tidur dan istirahat (SCR-P31, SCR-P07).
  static const IconData sleep = LucideIcons.moon;
  static const IconData battery = LucideIcons.batteryCharging;
  static const IconData settings = LucideIcons.settings;
  static const IconData info = LucideIcons.info;
  static const IconData sunrise = LucideIcons.sunrise;

  /// Jam belajar favorit (SCR-P13): Pagi memakai [sunrise], Malam [sleep].
  static const IconData periodNoon = LucideIcons.sun;
  static const IconData periodAfternoon = LucideIcons.sunset;
  static const IconData quadrantDo = LucideIcons.flame;
  static const IconData quadrantQuick = LucideIcons.users;
  static const IconData quadrantReduce = LucideIcons.circleMinus;
  static const IconData radioOff = LucideIcons.circle;
  static const IconData lockKeyhole = LucideIcons.lockKeyhole;
  static const IconData lock = LucideIcons.lock;
  static const IconData camera = LucideIcons.camera;
  static const IconData keyRound = LucideIcons.keyRound;
  static const IconData layoutList = LucideIcons.layoutList;
  static const IconData chevronUp = LucideIcons.chevronUp;
  static const IconData chevronDown = LucideIcons.chevronDown;
  static const IconData chevronRight = LucideIcons.chevronRight;
  static const IconData crisis = LucideIcons.lifeBuoy;
  static const IconData phone = LucideIcons.phone;
  static const IconData externalLink = LucideIcons.externalLink;

  /// Bagi dengan AI (CMP-P11).
  static const IconData ai = LucideIcons.sparkles;
  static const IconData bookOpen = LucideIcons.bookOpen;

  static const IconData aiConsent = LucideIcons.sparkles;

  /// "AI belum bisa" (SCR-P17, mockup 17): awan di lingkaran pastel.
  static const IconData cloud = LucideIcons.cloud;

  /// Ikon penanda di panel slide Onboarding (pengganti sementara
  /// ilustrasi): tugas, pembagian per hari, dan istirahat. Slide fokus
  /// memakai [focus].
  static const IconData onboardingTasks = LucideIcons.listChecks;

  /// Syarat kata sandi di Daftar: terpenuhi (lingkaran bercentang) dan belum
  /// (lingkaran kosong); bentuknya berbeda agar tidak hanya warna.
  static const IconData ruleMet = LucideIcons.circleCheck;
  static const IconData ruleUnmet = LucideIcons.circle;
  static const IconData onboardingSplit = LucideIcons.calendarClock;
  static const IconData onboardingRest = LucideIcons.moonStar;

  /// Bintang kecil yang berkedip di panel slide terakhir Onboarding (P146).
  static const IconData homeEmpty = LucideIcons.calendarPlus;
  static const IconData onboardingStar = LucideIcons.star;

  // Status sinkron dan offline (CMP-P15, CMP-P16).
  static const IconData syncSaved = LucideIcons.check;
  static const IconData syncPending = LucideIcons.refreshCw;
  static const IconData offline = LucideIcons.wifiOff;

  /// Memetakan `icon_key` kategori (Schema ENT-P01) ke ikon. Kunci tak
  /// dikenal jatuh ke [uncategorized] sehingga kategori tetap berikon.
  static IconData category(String iconKey) {
    switch (iconKey) {
      case 'graduation-cap':
        return LucideIcons.graduationCap;
      case 'users':
        return LucideIcons.users;
      case 'heart':
        return LucideIcons.heart;
      case 'moon':
        return LucideIcons.moon;
      case 'briefcase':
        return LucideIcons.briefcase;
      case 'book-open':
        return LucideIcons.bookOpen;
      case 'coffee':
        return LucideIcons.coffee;
      case 'sparkles':
        return LucideIcons.sparkles;
      default:
        return uncategorized;
    }
  }

  /// Rekap minggu (SCR-P42): bagikan dan tiga pilihan perasaan.
  static const IconData share = LucideIcons.share2;
  static const IconData moodTired = LucideIcons.frown;
  static const IconData moodOkay = LucideIcons.meh;
  static const IconData moodGood = LucideIcons.smile;

  /// Kartu "Bagian terbaik" di Rekap minggu.
  static const IconData bestDay = LucideIcons.star;
}
