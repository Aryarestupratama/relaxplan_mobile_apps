import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/features/events/data/event_reminder_repository.dart';

final Provider<EventReminderRepository> eventReminderRepositoryProvider =
    Provider<EventReminderRepository>(
      (ref) => EventReminderRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(outboxProvider),
        newId: ref.watch(idGeneratorProvider),
        clock: ref.watch(clockProvider),
      ),
    );

final StreamProvider<List<EventReminder>> eventRemindersProvider =
    StreamProvider<List<EventReminder>>(
      (ref) => ref.watch(eventReminderRepositoryProvider).watchAll(),
    );
