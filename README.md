# Relaxplan Mobile

Aplikasi Android (Flutter) manajemen waktu dan belajar untuk mahasiswa: to-do list, pembagian tugas dengan AI, Pomodoro, catatan belajar, dan pengingat istirahat. Backend memakai RelaxBoss (Laravel).

Dokumen proyek ada di `docs/` (mulai dari `docs/progress.md`).

## Menjalankan

```bash
flutter pub get
flutter run --flavor dev -t lib/main_dev.dart --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

`API_BASE_URL` hanya host dan port (tanpa `/api/v1`). Flavor `prod` hanya menerima HTTPS:

```bash
flutter run --flavor prod -t lib/main_prod.dart --dart-define=API_BASE_URL=https://relaxboss.my.id
```

## Pemeriksaan

```bash
dart format .
flutter analyze
flutter test
```

Audit privasi statis (Node 18+, tanpa dependensi; `--release` untuk pengaman rilis RULE-P048):

```bash
node tool/privacy_audit.mjs
node --test tool/privacy_audit.test.mjs
```
