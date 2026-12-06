import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:uuid/uuid.dart';

/// Pembuat ID UUID v4 (ADR-P03). Di-override pada pengujian.
final Provider<String Function()> idGeneratorProvider =
    Provider<String Function()>((ref) {
      const Uuid uuid = Uuid();
      return uuid.v4;
    });

/// Jam sistem. Di-override pada pengujian.
final Provider<DateTime Function()> clockProvider =
    Provider<DateTime Function()>((ref) => DateTime.now);

/// Basis data lokal di penyimpanan privat aplikasi (RULE-P031).
final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>((ref) {
  final AppDatabase db = AppDatabase(
    driftDatabase(name: AppConstants.databaseName),
  );
  ref.onDispose(db.close);
  return db;
});

final Provider<Outbox> outboxProvider = Provider<Outbox>((ref) {
  return Outbox(
    ref.watch(appDatabaseProvider),
    newId: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
  );
});
