// Uji untuk tool/privacy_audit.mjs (alat bantu pengembangan, A-RP2).
// Tanpa dependensi: `node --test tool/privacy_audit.test.mjs` (Node 18+).
// Setiap kasus membangun project tiruan kecil yang bersih, menyuntikkan satu
// pelanggaran, lalu memastikan pemeriksaan yang tepat menangkapnya. Tidak ada
// data nyata; semua isian berupa contoh.

import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { after, test } from 'node:test';
import { fileURLToPath } from 'node:url';

const TOOL = resolve(dirname(fileURLToPath(import.meta.url)), 'privacy_audit.mjs');
const dirs = [];
after(() => dirs.forEach((d) => rmSync(d, { recursive: true, force: true })));

const MAIN_MANIFEST = `<manifest xmlns:android="http://schemas.android.com/apk/res/android">
  <uses-permission android:name="android.permission.INTERNET"/>
  <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
  <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
  <uses-permission android:name="android.permission.VIBRATE"/>
  <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
  <application android:label="x" android:allowBackup="false" android:name="\${applicationName}">
    <activity android:name=".MainActivity" android:exported="true">
      <intent-filter>
        <action android:name="android.intent.action.MAIN"/>
        <category android:name="android.intent.category.LAUNCHER"/>
      </intent-filter>
    </activity>
    <receiver android:name="com.example.BootReceiver" android:exported="false">
      <intent-filter><action android:name="android.intent.action.BOOT_COMPLETED"/></intent-filter>
    </receiver>
  </application>
  <queries><intent><action android:name="android.intent.action.PROCESS_TEXT"/><data android:mimeType="text/plain"/></intent></queries>
</manifest>`;

const BASE = {
  'pubspec.yaml': 'name: demo\ndependencies:\n  flutter:\n    sdk: flutter\n  dio: ^5.9.0\n',
  'pubspec.lock': 'packages:\n  dio:\n    dependency: "direct main"\n    version: "5.9.0"\n',
  '.gitignore': '*.jks\n*.keystore\nkey.properties\n.env\ngoogle-services.json\n*.jsonl\n*.sqlite\n*.db\n',
  'android/app/src/main/AndroidManifest.xml': MAIN_MANIFEST,
  'android/app/src/debug/AndroidManifest.xml': '<manifest xmlns:android="http://schemas.android.com/apk/res/android"><uses-permission android:name="android.permission.INTERNET"/><application android:usesCleartextTraffic="true"/></manifest>',
  'android/app/src/profile/AndroidManifest.xml': '<manifest xmlns:android="http://schemas.android.com/apk/res/android"><uses-permission android:name="android.permission.INTERNET"/></manifest>',
  'android/app/build.gradle.kts': 'android {\n  defaultConfig {\n    applicationId = "id.my.relaxboss.relaxplan"\n  }\n}\n',
  'lib/main.dart': "void main() {}\n// print('komentar tidak dihitung');\n",
  'lib/core/config/app_constants.dart': "class AppConstants {\n  static const String prefSetupDone = 'setup_done';\n}\n",
  'lib/core/notifications/planner.dart': 'final r = Reminder(payload: ReminderPayload.forTask(task.id));\n',
  'lib/app.dart': 'void f(AppLifecycleState s) { if (s == AppLifecycleState.inactive) {} }\n',
  'assets/crisis/contacts.json': JSON.stringify({ version: 'fallback', contacts: [{ name: 'Layanan', phone: '119 ext 8', dummy: false }] }),
};

function run(files = {}, args = [], { git = true } = {}) {
  const dir = mkdtempSync(join(tmpdir(), 'rp-audit-'));
  dirs.push(dir);
  const all = { ...BASE, ...files };
  for (const [path, content] of Object.entries(all)) {
    if (content === null) continue;
    mkdirSync(dirname(join(dir, path)), { recursive: true });
    writeFileSync(join(dir, path), content);
  }
  if (git) spawnSync('git', ['init', '-q'], { cwd: dir });
  const res = spawnSync(process.execPath, [TOOL, '--root', dir, '--json', ...args], { encoding: 'utf8' });
  let report = null;
  try { report = JSON.parse(res.stdout); } catch { /* keluaran bukan JSON */ }
  return { code: res.status, report, stdout: res.stdout, stderr: res.stderr, dir };
}

// Rangkai string palsu agar berkas ini sendiri tidak terbaca sebagai temuan.
const cat = (...parts) => parts.join('');
const problems = (r, id) => r.report.checks.find((c) => c.id === id)?.issues.filter((i) => i.level !== 'INFO').map((i) => i.msg).join(' | ') ?? '';
const status = (r, id) => r.report.checks.find((c) => c.id === id)?.status;
const messages = (r, id) => r.report.checks.find((c) => c.id === id)?.issues.map((i) => i.msg).join(' | ') ?? '';

test('proyek bersih: tanpa FAIL dan kode keluar 0', () => {
  const r = run();
  assert.equal(r.code, 0, r.stdout);
  assert.equal(r.report.counts.FAIL, 0);
  for (const c of r.report.checks) assert.notEqual(c.status, 'FAIL', c.id);
});

test('tanpa pubspec.yaml: salah pakai, kode keluar 2', () => {
  const r = run({ 'pubspec.yaml': null });
  assert.equal(r.code, 2);
});

// [id pemeriksaan, nama kasus, berkas yang diubah, status yang diharapkan]
const MANIFEST_CASES = [
  ['izin kamera', MAIN_MANIFEST.replace('<application', '<uses-permission android:name="android.permission.CAMERA"/><application')],
  ['USE_EXACT_ALARM', MAIN_MANIFEST.replace('<application', '<uses-permission android:name="android.permission.USE_EXACT_ALARM"/><application')],
  ['izin tak dikenal', MAIN_MANIFEST.replace('<application', '<uses-permission android:name="android.permission.NFC"/><application')],
  ['allowBackup true', MAIN_MANIFEST.replace('android:allowBackup="false"', 'android:allowBackup="true"')],
  ['allowBackup hilang', MAIN_MANIFEST.replace('android:allowBackup="false"', '')],
  ['cleartext di manifest utama', MAIN_MANIFEST.replace('android:allowBackup="false"', 'android:allowBackup="false" android:usesCleartextTraffic="true"')],
  ['debuggable', MAIN_MANIFEST.replace('android:allowBackup="false"', 'android:allowBackup="false" android:debuggable="true"')],
  ['receiver diekspor', MAIN_MANIFEST.replace('android:exported="false"', 'android:exported="true"')],
  ['intent-filter tanpa exported', MAIN_MANIFEST.replace(' android:exported="false"', '')],
  ['layanan latar depan', MAIN_MANIFEST.replace('</application>', '<service android:name=".S" android:exported="false" android:foregroundServiceType="location"/></application>')],
  ['AccessibilityService', MAIN_MANIFEST.replace('</application>', '<service android:name=".A" android:exported="false" android:permission="android.permission.BIND_ACCESSIBILITY_SERVICE"/></application>')],
];
for (const [name, xml] of MANIFEST_CASES) {
  test(`manifest-main menangkap: ${name}`, () => {
    const r = run({ 'android/app/src/main/AndroidManifest.xml': xml });
    assert.equal(status(r, 'manifest-main'), 'FAIL', messages(r, 'manifest-main'));
    assert.equal(r.code, 1);
  });
}

test('manifest-main: izin yang dicabut lewat tools:node="remove" tidak dihitung', () => {
  const xml = MAIN_MANIFEST.replace('<application', '<uses-permission android:name="android.permission.CAMERA" tools:node="remove"/><application');
  assert.notEqual(status(run({ 'android/app/src/main/AndroidManifest.xml': xml }), 'manifest-main'), 'FAIL');
});

test('manifest-main: WRITE_EXTERNAL_STORAGE hanya lolos dengan maxSdkVersion 28 atau kurang', () => {
  const add = (attrs) => MAIN_MANIFEST.replace('<application', `<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"${attrs}/><application`);
  assert.notEqual(status(run({ 'android/app/src/main/AndroidManifest.xml': add(' android:maxSdkVersion="28"') }), 'manifest-main'), 'FAIL');
  assert.equal(status(run({ 'android/app/src/main/AndroidManifest.xml': add('') }), 'manifest-main'), 'FAIL');
  assert.equal(status(run({ 'android/app/src/main/AndroidManifest.xml': add(' android:maxSdkVersion="30"') }), 'manifest-main'), 'FAIL');
});

test('manifest-overlay: debug yang menambah izin lain gagal', () => {
  const r = run({ 'android/app/src/debug/AndroidManifest.xml': '<manifest xmlns:android="http://schemas.android.com/apk/res/android"><uses-permission android:name="android.permission.CAMERA"/></manifest>' });
  assert.equal(status(r, 'manifest-overlay'), 'FAIL');
});

test('manifest-overlay: cleartext di profile gagal', () => {
  const r = run({ 'android/app/src/profile/AndroidManifest.xml': '<manifest xmlns:android="http://schemas.android.com/apk/res/android"><application android:usesCleartextTraffic="true"/></manifest>' });
  assert.equal(status(r, 'manifest-overlay'), 'FAIL');
});

test('manifest gabungan (--merged): izin tambahan WARN lalu FAIL di --release; izin tanda tangan AndroidX boleh', () => {
  const merged = MAIN_MANIFEST.replace('<application',
    '<uses-permission android:name="android.permission.WAKE_LOCK"/><uses-permission android:name="id.x.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION"/><application');
  const dir = mkdtempSync(join(tmpdir(), 'rp-merged-'));
  dirs.push(dir);
  const file = join(dir, 'prodRelease-AndroidManifest.xml');
  writeFileSync(file, merged);
  const std = run({}, ['--merged', file]);
  assert.equal(status(std, 'manifest-merged'), 'FAIL', 'WAKE_LOCK ada di daftar terlarang, jadi FAIL');
  assert.match(problems(std, 'manifest-merged'), /WAKE_LOCK/);
  writeFileSync(file, merged.replace('WAKE_LOCK', 'NFC'));
  const unknownStd = run({}, ['--merged', file]);
  assert.equal(status(unknownStd, 'manifest-merged'), 'WARN');
  assert.match(problems(unknownStd, 'manifest-merged'), /NFC/);
  assert.doesNotMatch(problems(unknownStd, 'manifest-merged'), /DYNAMIC_RECEIVER/, 'izin tanda tangan AndroidX tidak boleh dilaporkan');
  assert.equal(status(run({}, ['--merged', file, '--release']), 'manifest-merged'), 'FAIL');
  writeFileSync(file, merged.replace('<uses-permission android:name="android.permission.WAKE_LOCK"/>', ''));
  assert.equal(status(run({}, ['--merged', file, '--release']), 'manifest-merged'), 'PASS', 'hanya izin daftar + izin tanda tangan AndroidX');
});

test('manifest gabungan: provider diekspor tanpa izin gagal; receiver lain berizin WARN; ProfileInstallReceiver hanya INFO', () => {
  const file = join(mkdtempSync(join(tmpdir(), 'rp-merged-')), 'prodRelease.xml');
  dirs.push(dirname(file));
  writeFileSync(file, MAIN_MANIFEST.replace('</application>',
    '<provider android:name="x.P" android:exported="true"/><receiver android:name="x.R" android:exported="true" android:permission="android.permission.DUMP"/><receiver android:name="androidx.profileinstaller.ProfileInstallReceiver" android:exported="true" android:permission="android.permission.DUMP"/></application>'));
  const r = run({}, ['--merged', file]);
  assert.equal(status(r, 'manifest-merged'), 'FAIL');
  const bad = problems(r, 'manifest-merged');
  assert.match(bad, /provider x\.P: diekspor/);
  assert.match(bad, /receiver x\.R: diekspor, dilindungi izin/);
  assert.doesNotMatch(bad, /ProfileInstallReceiver/, 'komponen AndroidX dikenal hanya INFO');
  assert.match(messages(r, 'manifest-merged'), /ProfileInstallReceiver: diekspor, dilindungi izin DUMP/);
});

test('gradle: debuggable, applicationId salah, kata sandi keystore, kunci debug', () => {
  assert.equal(status(run({ 'android/app/build.gradle.kts': 'android { buildTypes { release { isDebuggable = true } } defaultConfig { applicationId = "id.my.relaxboss.relaxplan" } }' }), 'gradle'), 'FAIL');
  assert.equal(status(run({ 'android/app/build.gradle.kts': 'defaultConfig { applicationId = "com.example.app" }' }), 'gradle'), 'FAIL');
  assert.equal(status(run({ 'android/app/build.gradle.kts': cat('defaultConfig { applicationId = "id.my.relaxboss.relaxplan" }\nstore', 'Pass', 'word = "hunter2hunter2"') }), 'gradle'), 'FAIL');
  const debugSigned = { 'android/app/build.gradle.kts': 'defaultConfig { applicationId = "id.my.relaxboss.relaxplan" }\nsigningConfig = signingConfigs.getByName("debug")' };
  assert.equal(status(run(debugSigned), 'gradle'), 'WARN');
  assert.equal(status(run(debugSigned, ['--release']), 'gradle'), 'FAIL');
});

test('tracked-files dan gitignore', () => {
  assert.equal(status(run({ 'certs/cert.pem': 'x' }), 'tracked-files'), 'FAIL');
  assert.equal(status(run({ '.env.example': 'A=' }), 'tracked-files'), 'PASS');
  assert.equal(status(run({ '.gitignore': '*.jks\n' }), 'gitignore'), 'FAIL');
  assert.equal(status(run({ 'x.jks': 'x' }), 'tracked-files'), 'PASS', 'berkas yang di-ignore git tidak akan masuk repo');
});

test('secrets: terdeteksi tanpa mencetak nilainya', () => {
  const secret = cat('gsk', '_', 'a1B2c3D4'.repeat(4));
  const r = run({ 'lib/leak.dart': `const k = '${secret}';\n` });
  assert.equal(status(r, 'secrets'), 'FAIL');
  assert.ok(!r.stdout.includes(secret), 'nilai rahasia tidak boleh muncul di keluaran');
  assert.equal(status(run({ 'lib/leak.dart': cat('const api', "Key = 'abcdefghijklmnopqrstu';\n") }), 'secrets'), 'FAIL');
  assert.equal(status(run({ 'docs/a.md': cat('-----BEGIN RSA ', 'PRIVATE KEY-----') }), 'secrets'), 'FAIL');
});

test('personal-data: email nyata WARN, domain contoh lolos', () => {
  assert.equal(status(run({ 'docs/a.md': cat('hubungi budi', '@gmail.com') }), 'personal-data'), 'WARN');
  assert.equal(status(run({ 'docs/a.md': 'akun uji@example.test' }), 'personal-data'), 'PASS');
});

test('packages: SDK terlarang di lock (transitif) dan dependensi langsung', () => {
  assert.equal(status(run({ 'pubspec.lock': BASE['pubspec.lock'] + '  firebase_core:\n    dependency: transitive\n'.replace('transitive', '"transitive"') }), 'packages'), 'FAIL');
  assert.equal(status(run({ 'pubspec.yaml': BASE['pubspec.yaml'] + '  geolocator: ^10.0.0\n' }), 'packages'), 'FAIL');
  assert.equal(status(run({ 'pubspec.yaml': BASE['pubspec.yaml'] + '  workmanager: ^0.5.0\n' }), 'packages'), 'FAIL');
});

const LIB_CASES = [
  ['logging', 'print()', "void f() { print('x'); }"],
  ['logging', 'debugPrint', "void f() { debugPrint('x'); }"],
  ['logging', 'dart:developer', "import 'dart:developer' as developer;"],
  ['logging', 'LogInterceptor', 'final d = Dio()..interceptors.add(LogInterceptor());'],
  ['ai-direct', 'Groq langsung', "const u = 'https://api.groq.com/x';"],
  ['data-leaks', 'papan klip', "void f() { Clipboard.setData(ClipboardData(text: t)); }"],
  ['data-leaks', 'unduhan', 'void f() { getDownloadsDirectory(); }'],
  ['notification-payload', 'payload berisi judul', 'final r = Reminder(payload: task.title);'],
];
for (const [id, name, code] of LIB_CASES) {
  test(`${id} menangkap: ${name}`, () => {
    assert.equal(status(run({ 'lib/bad.dart': `${code}\n` }), id), 'FAIL');
  });
}

test('logging: komentar dan berkas .g.dart tidak dihitung', () => {
  const r = run({ 'lib/ok.dart': "// print('x');\n/* debugPrint('y'); */\nconst s = 'a // b';\n", 'lib/gen.g.dart': "void f() { print('x'); }\n" });
  assert.equal(status(r, 'logging'), 'PASS');
});

test('url-literals: WARN di luar core/config, lolos di dalamnya', () => {
  assert.equal(status(run({ 'lib/x.dart': "const u = 'https://example.org/a';\n" }), 'url-literals'), 'WARN');
  assert.equal(status(run({ 'lib/core/config/c.dart': "const u = 'https://example.org/a';\n" }), 'url-literals'), 'PASS');
});

test('dev-leftovers: WARN standar, FAIL di --release; main_dev dikecualikan', () => {
  const files = { 'lib/x.dart': "const h = '10.0.2.2';\n" };
  assert.equal(status(run(files), 'dev-leftovers'), 'WARN');
  assert.equal(status(run(files, ['--release']), 'dev-leftovers'), 'FAIL');
  assert.equal(status(run({ 'lib/main_dev.dart': "const h = '10.0.2.2';\n" }, ['--release']), 'dev-leftovers'), 'PASS');
  assert.equal(status(run({ 'assets/seed.json': '{"email":"a@example.test"}' }, ['--release']), 'dev-leftovers'), 'FAIL');
});

test('prefs-keys: kunci bernama sensitif gagal, literal WARN', () => {
  assert.equal(status(run({ 'lib/core/config/app_constants.dart': "class A { static const String prefUserEmail = 'user_email'; }\n" }), 'prefs-keys'), 'FAIL');
  assert.equal(status(run({ 'lib/p.dart': "void f(p) { p.setBool('x', true); }\n" }), 'prefs-keys'), 'WARN');
});

test('app-switcher: tanpa pelindung hanya INFO (OQ-P29 diputuskan); FLAG_SECURE tanpa catatan', () => {
  const none = run({ 'lib/app.dart': 'void f() {}\n' });
  assert.equal(status(none, 'app-switcher'), 'PASS');
  assert.match(messages(none, 'app-switcher'), /OQ-P29/);
  assert.equal(status(run({ 'lib/app.dart': 'void f() {}\n', 'android/app/src/main/kotlin/MainActivity.kt': 'window.setFlags(FLAG_SECURE, FLAG_SECURE)' }), 'app-switcher'), 'PASS');
  assert.equal(messages(run({ 'lib/app.dart': 'void f() {}\n', 'android/app/src/main/kotlin/MainActivity.kt': 'window.setFlags(FLAG_SECURE, FLAG_SECURE)' }), 'app-switcher'), '');
});

test('notification-payload: NotificationVisibility.private tanpa teks netral diberi WARN (OQ-P30)', () => {
  const r = run({ 'lib/n.dart': 'final v = NotificationVisibility.private;\n' });
  assert.equal(status(r, 'notification-payload'), 'WARN');
  assert.match(messages(r, 'notification-payload'), /OQ-P30/);
});

test('crisis-contacts: kosong, rusak, dummy', () => {
  const put = (v) => ({ 'assets/crisis/contacts.json': typeof v === 'string' ? v : JSON.stringify(v) });
  assert.equal(status(run(put({ contacts: [] })), 'crisis-contacts'), 'FAIL');
  assert.equal(status(run(put('{rusak')), 'crisis-contacts'), 'FAIL');
  assert.equal(status(run({ 'assets/crisis/contacts.json': null }), 'crisis-contacts'), 'FAIL');
  const dummy = put({ contacts: [{ name: 'Layanan', phone: '0000 0000', dummy: true }] });
  assert.equal(status(run(dummy), 'crisis-contacts'), 'WARN');
  assert.equal(status(run(dummy, ['--release']), 'crisis-contacts'), 'FAIL');
});

test('pemeriksaan yang tidak dijalankan berstatus SKIP, bukan PASS', () => {
  const r = run();
  assert.equal(status(r, 'api-base-url'), 'SKIP');
  assert.equal(status(r, 'manifest-merged'), 'SKIP');
  assert.equal(r.report.counts.SKIP, 2);
  assert.equal(status(run({}, ['--release']), 'manifest-merged'), 'WARN');
});

test('api-base-url: hanya diperiksa bila diberikan', () => {
  assert.equal(status(run({}, ['--api-base-url', 'https://relaxboss.my.id']), 'api-base-url'), 'PASS');
  assert.equal(status(run({}, ['--api-base-url', 'http://10.0.2.2:8000']), 'api-base-url'), 'WARN');
  assert.equal(status(run({}, ['--api-base-url', 'http://10.0.2.2:8000', '--release']), 'api-base-url'), 'FAIL');
  assert.equal(status(run({}, ['--api-base-url', 'https://192.168.1.5']), 'api-base-url'), 'WARN');
});
