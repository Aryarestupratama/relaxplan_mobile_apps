import 'dart:async';

import 'package:drift/drift.dart';

/// Dimuat otomatis oleh `flutter test` untuk semua tes. Tes membuat banyak
/// basis data memori; peringatan Drift "database dibuat berkali-kali" hanya
/// bising di terminal dan tidak menandakan galat, jadi dimatikan agar
/// kegagalan nyata mudah terlihat.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  await testMain();
}
