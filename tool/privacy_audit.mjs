#!/usr/bin/env node
// Alat bantu pengembangan (A-RP2), BUKAN bagian aplikasi. Tanpa dependensi
// (Node 18+). Audit privasi dan keamanan STATIS sebelum rilis (TASK-P060,
// NFR-P01, Architecture 8 dan 10, RULE-P048). Hanya membaca berkas; tidak
// mengubah apa pun, tidak memakai jaringan, dan tidak mencetak isi rahasia
// (hanya lokasi berkas:baris dan jenis temuan).
//
// Pemakaian (dari root project):
//   node tool/privacy_audit.mjs                 # pemeriksaan standar
//   node tool/privacy_audit.mjs --release       # + pengaman rilis RULE-P048
//   node tool/privacy_audit.mjs --release --api-base-url https://relaxboss.my.id
//   node tool/privacy_audit.mjs --merged path/ke/AndroidManifest.xml
//   node tool/privacy_audit.mjs --json
//
// Opsi:
//   --root DIR           root project (bawaan: direktori kerja)
//   --release            WARN tertentu menjadi FAIL (flavor prod, kontak
//                        dummy, endpoint dev, penandatanganan debug, dst.)
//   --merged FILE        manifest gabungan hasil build (varian prodRelease)
//                        untuk memeriksa izin tambahan dari plugin. Tanpa
//                        opsi ini alat mencari di build/app/intermediates.
//   --api-base-url URL   periksa nilai API_BASE_URL yang akan dipakai build
//   --json               keluaran JSON
//
// Kode keluar: 0 = tidak ada FAIL, 1 = ada FAIL, 2 = salah pakai.
//
// Yang TIDAK dicakup (periksa manual, dicetak di akhir): uji pengingat di
// >= 2 perangkat nyata, kecocokan versi consent dengan server, isi ZIP/APK
// hasil build, dan perilaku saat berjalan. Alat ini membaca sumber; lolos di
// sini bukan bukti aplikasi bebas kebocoran.

import { execFileSync } from 'node:child_process';
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative, resolve, sep } from 'node:path';

// ---------------------------------------------------------------- konfigurasi

const APP_ID = 'id.my.relaxboss.relaxplan';
const P = (name) => `android.permission.${name}`;

// Architecture 10: izin manifest utama Fase 1 (ADR-P15 untuk alarm tepat).
const ALLOWED_PERMISSIONS = new Set(
  ['INTERNET', 'POST_NOTIFICATIONS', 'RECEIVE_BOOT_COMPLETED', 'VIBRATE', 'SCHEDULE_EXACT_ALARM'].map(P),
);
// Manifest debug dan profile hanya boleh menambah INTERNET (templat Flutter).
const ALLOWED_OVERLAY_PERMISSIONS = new Set([P('INTERNET')]);
// Izin bertanda tangan yang ditambahkan AndroidX pada manifest gabungan.
const OWN_SIGNATURE_PERMISSION = /\.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION$/;

// Alasan khusus untuk izin yang sengaja dilarang (RULE-P041, ADR-P15).
const FORBIDDEN_PERMISSIONS = {
  USE_EXACT_ALARM: 'dibatasi Play untuk aplikasi alarm/timer/kalender; pakai SCHEDULE_EXACT_ALARM (ADR-P15)',
  CAMERA: 'kamera dilarang (RULE-P041)',
  RECORD_AUDIO: 'mikrofon dilarang (RULE-P041)',
  ACCESS_FINE_LOCATION: 'lokasi dilarang (RULE-P041)',
  ACCESS_COARSE_LOCATION: 'lokasi dilarang (RULE-P041)',
  ACCESS_BACKGROUND_LOCATION: 'lokasi dilarang (RULE-P041)',
  READ_CONTACTS: 'kontak dilarang (RULE-P041)',
  WRITE_CONTACTS: 'kontak dilarang (RULE-P041)',
  GET_ACCOUNTS: 'akun perangkat tidak dipakai',
  READ_CALENDAR: 'kalender perangkat tidak dipakai',
  WRITE_CALENDAR: 'kalender perangkat tidak dipakai',
  READ_SMS: 'SMS tidak dipakai',
  RECEIVE_SMS: 'SMS tidak dipakai',
  SEND_SMS: 'SMS tidak dipakai',
  READ_PHONE_STATE: 'status telepon tidak dipakai',
  CALL_PHONE: 'tombol telepon memakai ACTION_DIAL tanpa izin (Architecture 6.18)',
  READ_CALL_LOG: 'log panggilan tidak dipakai',
  READ_EXTERNAL_STORAGE: 'penyimpanan luas dilarang (RULE-P041)',
  WRITE_EXTERNAL_STORAGE: 'penyimpanan luas dilarang (RULE-P041)',
  MANAGE_EXTERNAL_STORAGE: 'penyimpanan luas dilarang (RULE-P041)',
  READ_MEDIA_IMAGES: 'penyimpanan luas dilarang (RULE-P041)',
  READ_MEDIA_VIDEO: 'penyimpanan luas dilarang (RULE-P041)',
  READ_MEDIA_AUDIO: 'penyimpanan luas dilarang (RULE-P041)',
  SYSTEM_ALERT_WINDOW: 'overlay dilarang (RULE-P041)',
  BIND_ACCESSIBILITY_SERVICE: 'AccessibilityService dilarang (RULE-P041)',
  FOREGROUND_SERVICE: 'tanpa layanan latar belakang permanen (RULE-P032, P060)',
  REQUEST_IGNORE_BATTERY_OPTIMIZATIONS: 'izin dibatasi Play; panduan baterai memakai layar sistem (TASK-P041)',
  QUERY_ALL_PACKAGES: 'dibatasi Play dan tidak dibutuhkan',
  USE_FULL_SCREEN_INTENT: 'tidak dipakai',
  WAKE_LOCK: 'tidak terdaftar di Architecture 10',
};

const FORBIDDEN_TRACKED = [
  [/\.(jks|keystore|p12|pfx)$/i, 'keystore'],
  [/(^|\/)key\.properties$/i, 'key.properties'],
  [/(^|\/)local\.properties$/i, 'local.properties'],
  [/(^|\/)\.env(\.(?!example$|sample$|template$)[^/]*)?$/i, 'berkas .env'],
  [/(^|\/)google-services\.json$/i, 'google-services.json'],
  [/(^|\/)GoogleService-Info\.plist$/i, 'GoogleService-Info.plist'],
  [/\.jsonl$/i, 'ekspor data (.jsonl)'],
  [/\.(sqlite|sqlite3|db)$/i, 'basis data lokal'],
  [/\.(pem|der)$/i, 'sertifikat atau kunci'],
];

const REQUIRED_GITIGNORE = [
  '*.jks', '*.keystore', 'key.properties', '.env', 'google-services.json',
  '*.jsonl', '*.sqlite', '*.db',
];

// Paket yang dilarang pada semua paket di pubspec.lock (termasuk transitif).
const BANNED_ANY = [
  [/^(firebase_|cloud_firestore|cloud_functions|sentry|bugsnag|crashlytics|mixpanel_|amplitude_|appsflyer|adjust_sdk|posthog_|segment_analytics|datadog_|instabug|matomo_|clarity_flutter|facebook_|google_analytics|google_mobile_ads|onesignal|one_signal|appcenter|countly)/, 'SDK analitik, crash, push, atau iklan pihak ketiga (RULE-P040, P060)'],
  [/accessibility_service|^flutter_accessibility/, 'AccessibilityService (RULE-P041)'],
  [/^(workmanager|flutter_foreground_task|flutter_background_service|android_alarm_manager|background_fetch|flutter_background)$/, 'layanan latar belakang (RULE-P032, P060)'],
];
// Hanya pada paket langsung di `dependencies` pubspec.yaml.
// file_picker diizinkan sejak 2026-12-17 (RULE-P041, OQ-P83): pemilih sistem tanpa
// izin penyimpanan; manifest gabungan tetap diperiksa.
// open_filex diizinkan sejak 2026-12-17 (RULE-P031, OQ-P84): membuka satu
// lampiran atas ketukan pengguna; bukan ekspor atau berbagi.
const BANNED_DIRECT = [
  [/^(geolocator|location|flutter_contacts|contacts_service|camera|image_picker|record|flutter_sound|permission_handler)$/, 'butuh izin yang dilarang atau tidak terdaftar (RULE-P041)'],
  [/^(share_plus|flutter_share|screenshot|open_file|downloads_path_provider)$/, 'ekspor atau berbagi data (RULE-P031)'],
  [/^(socket_io_client|web_socket_channel|laravel_echo|pusher_channels_flutter|flutter_chat_ui|dash_chat_2|stream_chat_flutter)$/, 'WebSocket atau UI chat (RULE-P032, P060)'],
  [/^(groq|openai|dart_openai|google_generative_ai|anthropic|langchain)/, 'klien AI langsung (RULE-P030)'],
];

const SECRET_PATTERNS = [
  [/\bgsk_[A-Za-z0-9]{20,}/, 'kunci Groq'],
  [/\bsk-[A-Za-z0-9_-]{20,}/, 'kunci bergaya OpenAI'],
  [/\bAIza[0-9A-Za-z_-]{35}/, 'kunci API Google'],
  [/\bAKIA[0-9A-Z]{16}\b/, 'kunci akses AWS'],
  [/\bgh[pousr]_[A-Za-z0-9]{36,}/, 'token GitHub'],
  [/-----BEGIN (?:RSA |EC |DSA |OPENSSH |ENCRYPTED )?PRIVATE KEY-----/, 'kunci privat'],
  [/\b\d{1,9}\|[A-Za-z0-9]{40}\b/, 'token bergaya Sanctum'],
  [/\beyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}/, 'JWT'],
  [/\bBearer\s+[A-Za-z0-9._~+/-]{20,}/, 'token Bearer tertanam'],
];
// Penugasan literal rahasia; hanya di kode (bukan docs atau tes).
const SECRET_ASSIGNMENT =
  /\b(?:api[_-]?key|secret|passw(?:or)?d|storePassword|keyPassword|access[_-]?token|auth[_-]?token)\b\s*[:=]\s*(['"])[^'"\s$]{12,}\1/i;

// Domain contoh: example.* (RFC 2606) dan placeholder yang dipakai di teks
// bantuan isian dan tes (contoh.com, contoh.test, b.cd).
const ALLOWED_EMAIL_DOMAINS = new Set([
  'example.test', 'example.com', 'example.org', 'example.net',
  'contoh.com', 'contoh.test', 'b.cd',
]);
const EMAIL = /[A-Za-z0-9._%+-]+@([A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,})/g;
const PHONE_ID = /(?<![\d+])(?:\+62|62|0)8[1-9]\d{7,10}(?!\d)/;

const SKIP_DIRS = new Set(['.git', 'build', '.dart_tool', '.gradle', '.idea', 'node_modules', '.pub-cache']);

// ----------------------------------------------------------------------- args

function arg(name, fallback) {
  const i = process.argv.indexOf(`--${name}`);
  if (i === -1) return fallback;
  const next = process.argv[i + 1];
  return next === undefined || next.startsWith('--') ? true : next;
}

function usage(message) {
  if (message) console.error(`Galat: ${message}`);
  console.error('Pemakaian: node tool/privacy_audit.mjs [--root DIR] [--release] [--merged FILE] [--api-base-url URL] [--json]');
  process.exit(2);
}

if (arg('help', false) === true || arg('h', false) === true) usage();
const ROOT = resolve(String(arg('root', '.')));
const RELEASE = arg('release', false) === true;
const AS_JSON = arg('json', false) === true;
const MERGED_ARG = arg('merged', null);
const API_URL_ARG = arg('api-base-url', null);
if (MERGED_ARG === true) usage('--merged butuh path berkas.');
if (API_URL_ARG === true) usage('--api-base-url butuh URL.');
if (!existsSync(join(ROOT, 'pubspec.yaml'))) usage(`pubspec.yaml tidak ada di ${ROOT}; jalankan dari root project atau pakai --root.`);

/** Tingkat temuan: nilai standar vs mode `--release`. */
const lvl = (standard, release) => (RELEASE ? release : standard);

// -------------------------------------------------------------------- berkas

const posix = (p) => p.split(sep).join('/');
const rel = (abs) => posix(relative(ROOT, abs));

function readText(relPath) {
  const abs = join(ROOT, relPath);
  if (!existsSync(abs) || !statSync(abs).isFile()) return null;
  return readFileSync(abs, 'utf8');
}

function walk(dir, maxDepth = 40, depth = 0, out = []) {
  if (depth > maxDepth) return out;
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    if (entry.isDirectory()) {
      if (SKIP_DIRS.has(entry.name)) continue;
      walk(join(dir, entry.name), maxDepth, depth + 1, out);
    } else if (entry.isFile()) {
      out.push(rel(join(dir, entry.name)));
    }
  }
  return out;
}

/** Berkas yang akan masuk repo: terlacak ditambah yang belum di-ignore. */
function listProjectFiles() {
  try {
    const out = execFileSync(
      'git', ['-C', ROOT, 'ls-files', '-z', '--cached', '--others', '--exclude-standard'],
      { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'], maxBuffer: 128 * 1024 * 1024 },
    );
    const files = out.split('\0').filter(Boolean).filter((f) => existsSync(join(ROOT, f)));
    return { files, mode: 'git' };
  } catch {
    return { files: walk(ROOT), mode: 'walk' };
  }
}

const { files: PROJECT_FILES, mode: LIST_MODE } = listProjectFiles();
const textCache = new Map();

/** Isi berkas teks, atau null bila biner atau terlalu besar. */
function textOf(relPath) {
  if (textCache.has(relPath)) return textCache.get(relPath);
  let text = null;
  try {
    const abs = join(ROOT, relPath);
    if (statSync(abs).size <= 2 * 1024 * 1024) {
      const buf = readFileSync(abs);
      if (!buf.subarray(0, 8000).includes(0)) text = buf.toString('utf8');
    }
  } catch {
    text = null;
  }
  textCache.set(relPath, text);
  return text;
}

const lines = (text) => text.split(/\r?\n/);

// ------------------------------------------------------------------- Dart

function stripDartLine(line) {
  let quote = null;
  for (let i = 0; i < line.length; i += 1) {
    const c = line[i];
    if (quote) {
      if (c === '\\') i += 1;
      else if (c === quote) quote = null;
    } else if (c === '"' || c === "'") {
      quote = c;
    } else if (c === '/' && line[i + 1] === '/') {
      return line.slice(0, i);
    }
  }
  return line;
}

/** Kode Dart tanpa komentar (nomor baris tetap sama). */
function stripDart(text) {
  const noBlock = text.replace(/\/\*[\s\S]*?\*\//g, (m) => m.replace(/[^\n]/g, ' '));
  return lines(noBlock).map(stripDartLine);
}

const LIB_FILES = PROJECT_FILES
  .filter((f) => f.startsWith('lib/') && f.endsWith('.dart') && !f.endsWith('.g.dart'))
  .map((path) => ({ path, code: stripDart(textOf(path) ?? '') }));

/** Cari pola pada kode `lib/`; `skip(path)` mengecualikan berkas. */
function scanLib(rules, skip = () => false) {
  const issues = [];
  for (const file of LIB_FILES) {
    if (skip(file.path)) continue;
    file.code.forEach((line, i) => {
      for (const rule of rules) {
        if (rule.re.test(line)) {
          issues.push({ level: rule.level ?? 'FAIL', msg: rule.msg, where: `${file.path}:${i + 1}` });
        }
      }
    });
  }
  return issues;
}

// -------------------------------------------------------------------- XML

function parseXml(text) {
  const src = text.replace(/<!--[\s\S]*?-->/g, '').replace(/<\?[\s\S]*?\?>/g, '');
  const root = { tag: '#root', attrs: {}, children: [] };
  const stack = [root];
  const tagRe = /<(\/?)([A-Za-z_][\w:.-]*)((?:\s+[\w:.-]+\s*=\s*(?:"[^"]*"|'[^']*'))*)\s*(\/?)>/g;
  let m;
  while ((m = tagRe.exec(src)) !== null) {
    const [, closing, tag, rawAttrs, selfClose] = m;
    if (closing) {
      if (stack.length > 1 && stack[stack.length - 1].tag === tag) stack.pop();
      else throw new Error(`penutup </${tag}> tidak cocok`);
      continue;
    }
    const attrs = {};
    for (const a of rawAttrs.matchAll(/([\w:.-]+)\s*=\s*(?:"([^"]*)"|'([^']*)')/g)) {
      attrs[a[1]] = a[2] ?? a[3];
    }
    const node = { tag, attrs, children: [] };
    stack[stack.length - 1].children.push(node);
    if (!selfClose) stack.push(node);
  }
  if (stack.length !== 1) throw new Error('tag XML tidak seimbang');
  return root;
}

const child = (node, tag) => node.children.find((n) => n.tag === tag);
const kids = (node, tag) => node.children.filter((n) => n.tag === tag);

/**
 * Periksa satu manifest. `kind`: main, debug, profile, atau merged.
 * `debugVariant`: manifest gabungan varian debug/profile (cleartext boleh).
 */
function manifestIssues(path, kind, debugVariant = false, textOverride = null) {
  const text = textOverride ?? readText(path);
  const issues = [];
  if (text === null) return [{ level: 'FAIL', msg: 'manifest tidak ditemukan', where: path }];
  let manifest;
  try {
    manifest = child(parseXml(text), 'manifest');
  } catch (e) {
    return [{ level: 'FAIL', msg: `manifest tidak dapat dibaca: ${e.message}`, where: path }];
  }
  if (!manifest) return [{ level: 'FAIL', msg: 'elemen <manifest> tidak ada', where: path }];
  const where = path;
  const overlay = kind === 'debug' || kind === 'profile';

  // Izin (RULE-P041)
  const granted = [];
  for (const node of manifest.children.filter((n) => /^uses-permission/.test(n.tag))) {
    if (node.attrs['tools:node'] === 'remove') continue;
    const name = node.attrs['android:name'] ?? '';
    granted.push(name.replace(/^android\.permission\./, ''));
    // Simpan ke galeri di Android 8 dan 9 (FR-P054, OQ-P152c): hanya dengan
    // batas maxSdkVersion 28; tanpa batas itu tetap penyimpanan luas.
    if (!overlay && name === P('WRITE_EXTERNAL_STORAGE')
      && /^\d+$/.test(node.attrs['android:maxSdkVersion'] ?? '')
      && Number(node.attrs['android:maxSdkVersion']) <= 28) continue;
    const allowed = overlay ? ALLOWED_OVERLAY_PERMISSIONS : ALLOWED_PERMISSIONS;
    if (allowed.has(name) || (kind === 'merged' && OWN_SIGNATURE_PERMISSION.test(name))) continue;
    const short = name.replace(/^android\.permission\./, '');
    const reason = FORBIDDEN_PERMISSIONS[short];
    if (reason) {
      issues.push({ level: 'FAIL', msg: `izin terlarang ${short}: ${reason}`, where });
    } else {
      issues.push({
        level: kind === 'merged' ? lvl('WARN', 'FAIL') : 'FAIL',
        msg: `izin ${short || '(tanpa nama)'} tidak ada di daftar Architecture 10 (RULE-P041)${kind === 'merged' ? '; kemungkinan dari plugin, tinjau sebelum rilis' : ''}`,
        where,
      });
    }
  }
  issues.push({ level: 'INFO', msg: `izin: ${granted.join(', ') || '(tidak ada)'}`, where });

  const app = child(manifest, 'application');
  if (!app) {
    if (kind === 'main' || kind === 'merged') issues.push({ level: 'FAIL', msg: 'elemen <application> tidak ada', where });
    return issues;
  }
  const a = app.attrs;

  // Bendera aplikasi (NFR-P01, RULE-P048)
  if (kind === 'main' || kind === 'merged') {
    if (a['android:allowBackup'] !== 'false') {
      issues.push({ level: 'FAIL', msg: 'android:allowBackup harus "false" (data pribadi tidak boleh ikut cadangan)', where });
    }
  } else if (a['android:allowBackup'] === 'true') {
    issues.push({ level: 'FAIL', msg: 'overlay menyalakan allowBackup', where });
  }
  if (a['android:usesCleartextTraffic'] === 'true' && !(kind === 'debug' || debugVariant)) {
    issues.push({ level: 'FAIL', msg: 'usesCleartextTraffic="true" di luar manifest debug (RULE-P048)', where });
  }
  if (a['android:debuggable'] === 'true' && !debugVariant) {
    issues.push({ level: 'FAIL', msg: 'android:debuggable="true" (RULE-P048)', where });
  }
  if (a['android:testOnly'] === 'true') {
    issues.push({ level: 'FAIL', msg: 'android:testOnly="true"', where });
  }
  if (a['android:requestLegacyExternalStorage'] === 'true') {
    issues.push({ level: 'FAIL', msg: 'requestLegacyExternalStorage menyalakan penyimpanan luas (RULE-P041)', where });
  }
  if (a['android:networkSecurityConfig']) {
    issues.push({ level: 'WARN', msg: 'networkSecurityConfig ada; pastikan tidak mengizinkan cleartext di rilis', where });
  }

  // Komponen (RULE-P032, P041)
  const inventory = [];
  for (const c of app.children.filter((n) => ['activity', 'activity-alias', 'service', 'receiver', 'provider'].includes(n.tag))) {
    const name = c.attrs['android:name'] ?? '?';
    const filters = kids(c, 'intent-filter');
    const actions = filters.flatMap((f) => kids(f, 'action').map((n) => n.attrs['android:name']));
    const cats = filters.flatMap((f) => kids(f, 'category').map((n) => n.attrs['android:name']));
    const exported = c.attrs['android:exported'];
    const launcher = c.tag.startsWith('activity')
      && actions.includes('android.intent.action.MAIN') && cats.includes('android.intent.category.LAUNCHER');
    const label = `${c.tag} ${name}`;
    inventory.push(`${name.split('.').pop()}${exported === 'true' ? ' (diekspor)' : ''}`);

    if (filters.length > 0 && exported === undefined && kind !== 'merged') {
      issues.push({ level: 'FAIL', msg: `${label}: punya intent-filter tanpa android:exported`, where });
    }
    if (exported === 'true' && !launcher) {
      if (kind === 'merged' && name === 'androidx.profileinstaller.ProfileInstallReceiver'
        && c.attrs['android:permission'] === P('DUMP')) {
        // Komponen AndroidX dikenal: hanya dapat dipicu lewat adb (izin DUMP).
        issues.push({ level: 'INFO', msg: `${label}: diekspor, dilindungi izin DUMP (komponen AndroidX dikenal)`, where });
      } else if (kind === 'merged' && c.attrs['android:permission']) {
        issues.push({ level: 'WARN', msg: `${label}: diekspor, dilindungi izin ${c.attrs['android:permission']}; tinjau`, where });
      } else {
        issues.push({ level: 'FAIL', msg: `${label}: diekspor tanpa perlu (hanya aktivitas peluncur yang boleh)`, where });
      }
    }
    if (cats.includes('android.intent.category.BROWSABLE')) {
      issues.push({ level: 'WARN', msg: `${label}: intent-filter BROWSABLE (tautan dalam); tinjau`, where });
    }
    if (c.tag === 'service') {
      if (c.attrs['android:foregroundServiceType']) {
        issues.push({ level: 'FAIL', msg: `${label}: layanan latar depan (RULE-P032, P060)`, where });
      }
      if (c.attrs['android:permission'] === P('BIND_ACCESSIBILITY_SERVICE')
        || actions.includes('android.accessibilityservice.AccessibilityService')) {
        issues.push({ level: 'FAIL', msg: `${label}: AccessibilityService dilarang (RULE-P041)`, where });
      }
      issues.push({
        level: kind === 'merged' ? 'WARN' : 'FAIL',
        msg: `${label}: layanan tidak diharapkan pada Fase 1${kind === 'merged' ? ' (mungkin dari plugin; tinjau)' : ''}`,
        where,
      });
    }
  }
  if (inventory.length > 0) issues.push({ level: 'INFO', msg: `komponen: ${inventory.join(', ')}`, where });

  // Visibilitas paket (Play membatasi; RULE-P041)
  for (const q of kids(manifest, 'queries')) {
    for (const n of q.children) {
      const isProcessText = n.tag === 'intent'
        && kids(n, 'action').some((x) => x.attrs['android:name'] === 'android.intent.action.PROCESS_TEXT');
      if (!isProcessText) issues.push({ level: 'WARN', msg: `<queries> memuat <${n.tag}> selain PROCESS_TEXT bawaan Flutter; tinjau`, where });
    }
  }
  return issues;
}

// ----------------------------------------------------------- manifest gabungan

function findMergedManifest() {
  const base = join(ROOT, 'build', 'app', 'intermediates');
  if (!existsSync(base)) return null;
  const found = [];
  const visit = (dir, depth) => {
    if (depth > 7) return;
    for (const e of readdirSync(dir, { withFileTypes: true })) {
      const p = join(dir, e.name);
      if (e.isDirectory()) visit(p, depth + 1);
      else if (e.name === 'AndroidManifest.xml' && /prodRelease/i.test(posix(p))) found.push(p);
    }
  };
  visit(base, 0);
  found.sort((x, y) => Number(/merged_manifest/.test(posix(y))) - Number(/merged_manifest/.test(posix(x))));
  return found[0] ?? null;
}

// -------------------------------------------------------------------- laporan

const results = [];
function check(id, title, rules, fn) {
  let issues;
  try {
    issues = fn() ?? [];
  } catch (e) {
    issues = [{ level: 'FAIL', msg: `pemeriksaan gagal berjalan: ${e.message}` }];
  }
  const has = (level) => issues.some((i) => i.level === level);
  const status = has('FAIL') ? 'FAIL' : has('WARN') ? 'WARN' : has('SKIP') ? 'SKIP' : 'PASS';
  results.push({ id, title, rules, status, issues });
}

// ------------------------------------------------------------- pemeriksaan

const MAIN_MANIFEST = 'android/app/src/main/AndroidManifest.xml';

check('manifest-main', 'Manifest utama: izin, bendera, komponen', 'RULE-P041, P032, P048; Architecture 10', () => (
  manifestIssues(MAIN_MANIFEST, 'main')
));

check('manifest-overlay', 'Manifest debug dan profile hanya menambah INTERNET (cleartext hanya debug)', 'RULE-P041, P048', () => {
  const issues = [];
  for (const [path, kind] of [['android/app/src/debug/AndroidManifest.xml', 'debug'], ['android/app/src/profile/AndroidManifest.xml', 'profile']]) {
    if (readText(path) === null) continue;
    issues.push(...manifestIssues(path, kind));
  }
  return issues.filter((i) => i.level !== 'INFO');
});

check('manifest-merged', 'Manifest gabungan hasil build (izin tambahan dari plugin)', 'RULE-P041, P048', () => {
  const given = MERGED_ARG ? resolve(String(MERGED_ARG)) : findMergedManifest();
  if (!given) {
    return [{
      level: RELEASE ? 'WARN' : 'SKIP',
      msg: 'DILEWATI, tidak ada manifest gabungan; jalankan `flutter build apk --release --flavor prod -t lib/main_prod.dart --dart-define=API_BASE_URL=https://...` lalu ulangi, atau beri --merged FILE',
    }];
  }
  if (!existsSync(given)) return [{ level: 'FAIL', msg: `berkas --merged tidak ada: ${given}` }];
  const label = given.startsWith(ROOT) ? rel(given) : given;
  const debugVariant = /(debug|profile)/i.test(label) && !/release/i.test(label);
  return manifestIssues(label, 'merged', debugVariant, readFileSync(given, 'utf8'));
});

check('gradle', 'Gradle: application ID, debuggable, penandatanganan', 'RULE-P043, P048', () => {
  const path = ['android/app/build.gradle.kts', 'android/app/build.gradle'].find((p) => readText(p) !== null);
  if (!path) return [{ level: 'FAIL', msg: 'build.gradle(.kts) aplikasi tidak ditemukan' }];
  const code = lines(readText(path)).map(stripDartLine);
  const issues = [];
  const idLine = code.findIndex((l) => /applicationId\s*=?\s*["']/.test(l));
  const idValue = idLine >= 0 ? code[idLine].match(/["']([^"']+)["']/)?.[1] : null;
  if (idValue !== APP_ID) issues.push({ level: 'FAIL', msg: `applicationId bukan ${APP_ID}`, where: path });
  code.forEach((l, i) => {
    if (/\bisDebuggable\s*=\s*true\b|\bdebuggable\s+true\b/.test(l)) issues.push({ level: 'FAIL', msg: 'debuggable=true di build', where: `${path}:${i + 1}` });
    if (/\b(storePassword|keyPassword)\s*[=:]\s*["'][^"']+["']/.test(l)) issues.push({ level: 'FAIL', msg: 'kata sandi keystore tertanam di Gradle (RULE-P043)', where: `${path}:${i + 1}` });
    if (/signingConfig\s*=\s*signingConfigs\.getByName\(\s*["']debug["']\s*\)|signingConfig\s+signingConfigs\.debug/.test(l)) {
      issues.push({ level: lvl('WARN', 'FAIL'), msg: 'rilis masih ditandatangani kunci debug (diketahui; TASK-P062)', where: `${path}:${i + 1}` });
    }
  });
  return issues;
});

check('tracked-files', 'Tidak ada keystore, .env, kunci, ekspor data, atau basis data di repo', 'RULE-P013, P043', () => {
  const issues = [];
  for (const f of PROJECT_FILES) {
    const hit = FORBIDDEN_TRACKED.find(([re]) => re.test(f));
    if (hit) issues.push({ level: 'FAIL', msg: `berkas terlarang (${hit[1]}) akan masuk repo`, where: f });
  }
  if (LIST_MODE === 'walk') {
    issues.push({ level: 'WARN', msg: 'bukan repo git (atau git tidak ada): memeriksa semua berkas di disk, termasuk yang biasanya di-ignore' });
  }
  return issues;
});

check('gitignore', '.gitignore memuat pola terlarang RULE-P013', 'RULE-P013', () => {
  const text = readText('.gitignore');
  if (text === null) return [{ level: 'FAIL', msg: '.gitignore tidak ada' }];
  const have = new Set(lines(text).map((l) => l.trim()).filter((l) => l && !l.startsWith('#')));
  return REQUIRED_GITIGNORE.filter((p) => !have.has(p)).map((p) => ({ level: 'FAIL', msg: `pola ${p} tidak ada`, where: '.gitignore' }));
});

check('secrets', 'Tidak ada kunci API, token, atau kunci privat tertanam', 'RULE-P013, P014, P030, P043', () => {
  const issues = [];
  for (const f of PROJECT_FILES) {
    if (f === 'pubspec.lock') continue;
    const text = textOf(f);
    if (text === null) continue;
    const codeDir = /^(lib|android|assets|tool)\//.test(f) && !f.endsWith('.g.dart');
    lines(text).forEach((line, i) => {
      for (const [re, kind] of SECRET_PATTERNS) {
        if (re.test(line)) issues.push({ level: 'FAIL', msg: `diduga ${kind}`, where: `${f}:${i + 1}` });
      }
      if (codeDir && SECRET_ASSIGNMENT.test(line)) {
        issues.push({ level: 'FAIL', msg: 'penugasan literal yang tampak seperti rahasia', where: `${f}:${i + 1}` });
      }
    });
  }
  return issues;
});

check('personal-data', 'Tidak ada email atau nomor pribadi nyata di repo dan docs', 'RULE-P008, P014', () => {
  const issues = [];
  for (const f of PROJECT_FILES) {
    if (f === 'pubspec.lock' || /(^|\/)(OFL|LICENSE|NOTICE)[^/]*$/i.test(f)) continue;
    const text = textOf(f);
    if (text === null) continue;
    lines(text).forEach((line, i) => {
      for (const m of line.matchAll(EMAIL)) {
        if (!ALLOWED_EMAIL_DOMAINS.has(m[1].toLowerCase())) {
          issues.push({ level: 'WARN', msg: 'email di luar example.test; pastikan bukan data nyata', where: `${f}:${i + 1}` });
        }
      }
      if (PHONE_ID.test(line)) {
        issues.push({ level: 'WARN', msg: 'pola nomor ponsel; pastikan bukan nomor pribadi', where: `${f}:${i + 1}` });
      }
    });
  }
  return issues;
});

check('packages', 'Tanpa SDK analitik, crash, iklan, layanan latar, atau paket berizin terlarang', 'RULE-P040, P041, P032, P031, P030, P060', () => {
  const issues = [];
  const lock = readText('pubspec.lock');
  if (lock === null) issues.push({ level: 'WARN', msg: 'pubspec.lock tidak ada; hanya pubspec.yaml diperiksa (RULE-P060)' });
  const resolved = [];
  if (lock) {
    let current = null;
    for (const l of lines(lock)) {
      const name = l.match(/^ {2}([\w]+):\s*$/);
      if (name) current = name[1];
      const dep = l.match(/^ {4}dependency: "([^"]+)"/);
      if (dep && current) resolved.push({ name: current, kind: dep[1] });
    }
  }
  for (const pkg of resolved) {
    for (const [re, why] of BANNED_ANY) {
      if (re.test(pkg.name)) issues.push({ level: 'FAIL', msg: `paket ${pkg.name} (${pkg.kind}): ${why}`, where: 'pubspec.lock' });
    }
  }
  const direct = [];
  let section = null;
  for (const l of lines(readText('pubspec.yaml') ?? '')) {
    const sec = l.match(/^([a-z_]+):\s*$/);
    if (sec) { section = sec[1]; continue; }
    const dep = l.match(/^ {2}([\w]+):/);
    if (dep && (section === 'dependencies' || section === 'dependency_overrides')) direct.push(dep[1]);
  }
  for (const name of direct) {
    for (const [re, why] of [...BANNED_ANY, ...BANNED_DIRECT]) {
      if (re.test(name)) issues.push({ level: 'FAIL', msg: `dependensi langsung ${name}: ${why}`, where: 'pubspec.yaml' });
    }
  }
  issues.push({ level: 'INFO', msg: `${direct.length} dependensi langsung, ${resolved.length} paket terkunci diperiksa` });
  return issues;
});

check('logging', 'Tidak ada print, debugPrint, log pengembang, atau interceptor log HTTP di lib/', 'RULE-P040, P027', () => scanLib([
  { re: /\bprint\s*\(/, msg: 'print()' },
  { re: /\bdebugPrint(?:Stack|Throttled)?\s*\(/, msg: 'debugPrint' },
  { re: /\bdeveloper\s*\.\s*log\s*\(|import\s+['"]dart:developer['"]/, msg: 'log dart:developer' },
  { re: /\b(?:stdout|stderr)\s*\.\s*(?:write|writeln|add)/, msg: 'tulis ke stdout/stderr' },
  { re: /\bLogInterceptor\b|\bPrettyDioLogger\b/, msg: 'interceptor yang mencatat isi permintaan/respons HTTP' },
  { re: /import\s+['"]package:logging\//, msg: 'package:logging' },
  { re: /\bFlutterError\s*\.\s*dumpErrorToConsole\b|\bdebugDumpApp\b/, msg: 'dump ke konsol' },
]));

check('ai-direct', 'Aplikasi tidak memanggil layanan AI langsung', 'RULE-P030', () => scanLib([
  { re: /groq|openai|generativelanguage|anthropic|gemini|huggingface/i, msg: 'rujukan ke layanan AI langsung di kode' },
]));

check('url-literals', 'URL hanya dari core/config atau --dart-define', 'RULE-P026', () => scanLib([
  { re: /https?:\/\/[A-Za-z0-9]/, level: 'WARN', msg: 'URL literal di kode' },
], (path) => path.startsWith('lib/core/config/')));

check('dev-leftovers', 'Tidak ada endpoint atau akun dev tertanam di lib/, assets/, dan manifest utama', 'RULE-P048, P008', () => {
  const re = /10\.0\.2\.2|\blocalhost\b|127\.0\.0\.1|@example\.test/;
  const issues = [];
  const place = (f, i) => ({ level: lvl('WARN', 'FAIL'), msg: 'endpoint atau akun dev tertanam', where: `${f}:${i + 1}` });
  for (const file of LIB_FILES) {
    if (file.path === 'lib/main_dev.dart') continue;
    file.code.forEach((line, i) => { if (re.test(line)) issues.push(place(file.path, i)); });
  }
  for (const f of PROJECT_FILES.filter((p) => /^(assets\/|android\/app\/src\/(main|prod)\/)/.test(p))) {
    const text = textOf(f);
    if (text === null) continue;
    const content = f.endsWith('.xml') ? text.replace(/<!--[\s\S]*?-->/g, (m) => m.replace(/[^\n]/g, ' ')) : text;
    lines(content).forEach((line, i) => { if (re.test(line)) issues.push(place(f, i)); });
  }
  return issues;
});

check('data-leaks', 'Tanpa papan klip, berbagi, penyimpanan luar, atau tulis berkas liar', 'RULE-P031', () => scanLib([
  { re: /\bClipboard\s*\.\s*setData\b|\bClipboardData\s*\(/, msg: 'menulis ke papan klip' },
  { re: /\bShare\s*\.\s*share|\bSharePlus\b|\bXFile\b/, msg: 'berbagi atau ekspor berkas' },
  { re: /getExternalStorageDirector|getExternalCacheDirector|getDownloadsDirectory/, msg: 'penyimpanan bersama atau unduhan' },
  { re: /getTemporaryDirectory|getApplicationCacheDirectory/, level: 'WARN', msg: 'direktori cache; pastikan tanpa data pengguna' },
  { re: /\b(?:File|Directory)\s*\(|\bwriteAs(?:String|Bytes)\b|\bopenWrite\b/, level: 'WARN', msg: 'akses berkas langsung; tinjau (RULE-P031)' },
]));

check('prefs-keys', 'shared_preferences hanya berisi penanda tidak sensitif', 'RULE-P031, P026', () => {
  const issues = [];
  const constants = readText('lib/core/config/app_constants.dart') ?? '';
  const sensitive = /token|password|sandi|email|title|judul|note|catatan|desc|name|nama|secret|profile/i;
  for (const m of constants.matchAll(/static const String (pref\w+)\s*=\s*'([^']+)'/g)) {
    if (sensitive.test(m[1]) || sensitive.test(m[2])) {
      issues.push({ level: 'FAIL', msg: `kunci shared_preferences ${m[1]} bernama sensitif; data pribadi hanya di secure storage atau Drift`, where: 'lib/core/config/app_constants.dart' });
    }
  }
  issues.push(...scanLib([
    { re: /\.(?:setString|setStringList|setInt|setBool|setDouble|getString|getStringList|getInt|getBool|getDouble)\(\s*['"]/, level: 'WARN', msg: 'kunci shared_preferences berupa literal; pakai konstanta di AppConstants (RULE-P026)' },
  ]));
  const writers = new Set();
  for (const file of LIB_FILES) {
    if (file.code.some((l) => /\.(?:setString|setStringList)\(/.test(l))) writers.add(file.path);
  }
  for (const w of writers) issues.push({ level: 'INFO', msg: 'menulis teks ke shared_preferences; pastikan tidak sensitif', where: w });
  return issues;
});

check('notification-payload', 'Payload notifikasi hanya ID; judul di layar kunci', 'RULE-P045', () => {
  const issues = [];
  let seen = 0;
  for (const file of LIB_FILES) {
    file.code.forEach((line, i) => {
      const m = line.match(/\bpayload\s*:\s*((?:[^,()]|\([^()]*\))+)/);
      if (!m) return;
      seen += 1;
      const value = m[1].trim();
      const viaForTask = value.match(/^ReminderPayload\.forTask\(\s*([\w.]+)\s*\)$/);
      const ok = (viaForTask && /(^|\.)\w*[iI]d$/.test(viaForTask[1])) || /^\w+\.payload$/.test(value);
      if (!ok) issues.push({ level: 'FAIL', msg: 'payload notifikasi bukan ReminderPayload.forTask(<id>)', where: `${file.path}:${i + 1}` });
    });
  }
  if (seen === 0) issues.push({ level: 'WARN', msg: 'tidak ada payload ditemukan; periksa manual jalur notifikasi' });
  const usesPrivate = LIB_FILES.some((f) => f.code.some((l) => /NotificationVisibility\s*\.\s*private/.test(l)));
  const neutralTitle = LIB_FILES.some((f) => f.code.some((l) => /reminderTitleHidden|titleHidden|neutralTitle/.test(l)));
  if (usesPrivate && !neutralTitle) {
    issues.push({
      level: 'WARN',
      msg: '"Sembunyikan judul" bertumpu pada NotificationVisibility.private tanpa teks netral buatan sendiri; efektif hanya bila layar kunci sistem menyembunyikan konten sensitif (OQ-P30)',
      where: 'lib/core/notifications/local_notifications_platform.dart',
    });
  }
  return issues;
});

check('app-switcher', 'Layar disamarkan di daftar aplikasi terbaru (opsional; ditunda ke TL-P29)', 'Architecture 8, NFR-P01', () => {
  const kotlin = PROJECT_FILES.filter((f) => /^android\/app\/src\/.*\.(kt|java)$/.test(f));
  const flagSecure = kotlin.some((f) => /FLAG_SECURE/.test(textOf(f) ?? ''));
  const lifecycle = LIB_FILES.some((f) => f.code.some((l) => /AppLifecycleState\s*\.\s*(inactive|hidden)/.test(l)));
  const pkg = /^\s{2}(flutter_windowmanager|secure_application|no_screenshot|screen_protector)\s*:/m.test(readText('pubspec.yaml') ?? '');
  if (flagSecure || lifecycle || pkg) return [];
  return [{
    level: 'INFO',
    msg: 'tidak ada lapisan privasi di daftar aplikasi terbaru; diputuskan tidak dibuat di Fase 1 (OQ-P29); tinjau ulang saat data tidur dan catatan ada (TL-P29)',
    where: 'lib/ dan android/',
  }];
});

check('crisis-contacts', 'Kontak bantuan bawaan tidak kosong, rusak, atau dummy', 'RULE-P048, P008', () => {
  const path = 'assets/crisis/contacts.json';
  const text = readText(path);
  if (text === null) return [{ level: 'FAIL', msg: 'berkas tidak ada (fallback kosong, RULE-P048)', where: path }];
  let data;
  try { data = JSON.parse(text); } catch { return [{ level: 'FAIL', msg: 'JSON rusak', where: path }]; }
  const list = Array.isArray(data?.contacts) ? data.contacts : [];
  if (list.length === 0) return [{ level: 'FAIL', msg: 'daftar kontak kosong (RULE-P048)', where: path }];
  const issues = [];
  list.forEach((c, i) => {
    const phone = String(c?.phone ?? '');
    const blob = `${c?.name ?? ''} ${phone} ${c?.note ?? ''}`;
    if (!c?.name || !phone) issues.push({ level: 'FAIL', msg: `kontak #${i + 1} tanpa nama atau nomor`, where: path });
    if (c?.dummy === true || /dummy/i.test(blob) || /(\d)\1{5,}/.test(phone.replace(/\D/g, '')) || /^0{3}/.test(phone.replace(/\D/g, ''))) {
      issues.push({ level: lvl('WARN', 'FAIL'), msg: `kontak #${i + 1} tampak dummy (RULE-P008, P048)`, where: path });
    }
  });
  return issues;
});

check('api-base-url', 'API_BASE_URL build rilis memakai HTTPS ke host produksi', 'RULE-P048, P026', () => {
  if (!API_URL_ARG) return [{ level: 'SKIP', msg: 'DILEWATI (beri --api-base-url URL untuk memeriksa nilai yang dipakai build)' }];
  let url;
  try { url = new URL(String(API_URL_ARG)); } catch { return [{ level: 'FAIL', msg: 'bukan URL yang valid' }]; }
  const issues = [];
  const host = url.hostname.toLowerCase();
  const level = lvl('WARN', 'FAIL');
  if (url.protocol !== 'https:') issues.push({ level, msg: 'bukan HTTPS' });
  if (/^(localhost|127\.|10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.|0\.0\.0\.0)/.test(host)
    || /\.(test|local|localhost|internal)$/.test(host) || /^\d+\.\d+\.\d+\.\d+$/.test(host)) {
    issues.push({ level, msg: 'host lokal, privat, atau alamat IP; bukan produksi' });
  }
  if (url.pathname !== '/' && url.pathname !== '') issues.push({ level: 'WARN', msg: 'API_BASE_URL hanya host dan port, tanpa jalur (AppConfig menolak)' });
  return issues;
});

// -------------------------------------------------------------------- keluaran

const counts = { FAIL: 0, WARN: 0, SKIP: 0, PASS: 0, INFO: 0 };
for (const r of results) {
  counts[r.status] += 1;
  counts.INFO += r.issues.filter((i) => i.level === 'INFO').length;
}

const MANUAL = [
  'Pengingat diuji di >= 2 perangkat nyata, termasuk Oppo dan Xiaomi (RULE-P076, TASK-P061).',
  'Versi consent cocok dengan server (belum berlaku sebelum TASK-P022).',
  'Nomor di kontak bantuan sudah dicoba ditelepon (OQ-P27).',
  'Build prod: flavor prod, keystore rilis di luar repo, API_BASE_URL https (TASK-P062).',
  'Jalankan ulang dengan --release dan manifest gabungan prodRelease sebelum mengunggah.',
];

if (AS_JSON) {
  console.log(JSON.stringify({ root: ROOT, mode: RELEASE ? 'release' : 'standard', counts, checks: results, manual: MANUAL }, null, 2));
} else {
  console.log(`Audit privasi Relaxplan (TASK-P060) | mode: ${RELEASE ? 'RILIS (RULE-P048)' : 'standar'} | berkas: ${PROJECT_FILES.length} (${LIST_MODE})`);
  console.log('');
  for (const r of results) {
    console.log(`[${r.status}] ${r.id}: ${r.title}  (${r.rules})`);
    const shown = r.issues;
    shown.slice(0, 14).forEach((i) => {
      const tag = { INFO: 'i', SKIP: '-', FAIL: '!' }[i.level] ?? '~';
      console.log(`    ${tag} ${i.msg}${i.where ? `  [${i.where}]` : ''}`);
    });
    if (shown.length > 14) console.log(`    ... dan ${shown.length - 14} lagi`);
  }
  console.log('');
  console.log(`Ringkasan: ${counts.PASS} lolos, ${counts.SKIP} dilewati, ${counts.WARN} peringatan, ${counts.FAIL} gagal.`);
  console.log('Periksa manual (tidak dapat diperiksa alat ini):');
  MANUAL.forEach((m) => console.log(`  - ${m}`));
}

process.exit(counts.FAIL > 0 ? 1 : 0);
