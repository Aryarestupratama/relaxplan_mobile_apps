import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/focus/state/focus_providers.dart';

final StreamProvider<List<FocusSession>> statsFocusProvider =
    StreamProvider<List<FocusSession>>(
      (ref) => ref.watch(focusSessionRepositoryProvider).watchFocusSessions(),
    );
