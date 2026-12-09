import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/crisis/data/contact_launcher.dart';
import 'package:relaxplan/features/crisis/data/crisis_contact.dart';
import 'package:relaxplan/features/crisis/data/crisis_contact_list.dart';
import 'package:relaxplan/features/crisis/state/crisis_providers.dart';
import 'package:relaxplan/features/crisis/ui/crisis_contact_card.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/lifestyle_note.dart';

/// Kontak bantuan (SCR-P21, FR-P050). Daftar dibaca dari perangkat sehingga
/// tampil tanpa internet; versi server diambil diam-diam saat dibuka.
class CrisisContactsScreen extends ConsumerStatefulWidget {
  const CrisisContactsScreen({super.key});

  @override
  ConsumerState<CrisisContactsScreen> createState() =>
      _CrisisContactsScreenState();
}

class _CrisisContactsScreenState extends ConsumerState<CrisisContactsScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(ref.read(crisisContactsRefreshProvider)());
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final AsyncValue<CrisisContactList> list = ref.watch(
      crisisContactsProvider,
    );
    final ContactLauncher launcher = ref.watch(contactLauncherProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppTexts.crisisTitle)),
      body: SafeArea(
        child: list.when(
          // Data lokal tampil seketika; tanpa spinner penuh layar.
          loading: () => const SizedBox.shrink(),
          error: (Object error, StackTrace stack) => Padding(
            padding: EdgeInsets.all(space.screenPadding),
            child: ErrorAlert(
              icon: RbIcons.errorField,
              message: AppTexts.crisisLoadFailed,
              onRetry: () => ref.invalidate(crisisContactsProvider),
            ),
          ),
          data: (CrisisContactList data) => ListView(
            padding: EdgeInsets.all(space.screenPadding),
            children: <Widget>[
              Text(AppTexts.crisisIntro, style: context.rbText.body),
              SizedBox(height: space.lg),
              for (final CrisisContact contact in data.contacts) ...<Widget>[
                CrisisContactCard(contact: contact, launcher: launcher),
                SizedBox(height: space.cardGap),
              ],
              SizedBox(height: space.md),
              const LifestyleNote(),
            ],
          ),
        ),
      ),
    );
  }
}
