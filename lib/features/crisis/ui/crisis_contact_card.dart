import 'dart:async';

import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/crisis/data/contact_launcher.dart';
import 'package:relaxplan/features/crisis/data/crisis_contact.dart';
import 'package:relaxplan/features/crisis/state/phone_dial.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu satu kontak bantuan: nama, keterangan, nomor, dan tombol Telepon
/// serta Buka situs. Nomor selalu tertulis agar bisa dihubungi manual.
class CrisisContactCard extends StatelessWidget {
  const CrisisContactCard({
    required this.contact,
    required this.launcher,
    super.key,
  });

  final CrisisContact contact;
  final ContactLauncher launcher;

  Future<void> _open(
    BuildContext context,
    Future<bool> Function() action,
    String failure,
  ) async {
    final bool ok = await action();
    if (!ok && context.mounted) {
      Snack.show(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;
    final String? phone = contact.phone;
    final String? url = contact.url;
    final String? note = contact.note;
    final PhoneDial? dial = phone == null ? null : PhoneDial.tryParse(phone);
    final String? extension = dial?.extension;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(header: true, child: Text(contact.name, style: text.h3)),
          if (contact.dummy) ...<Widget>[
            SizedBox(height: space.sm),
            const Align(
              alignment: Alignment.centerLeft,
              child: AppChip(
                icon: RbIcons.info,
                label: AppTexts.crisisDummyLabel,
              ),
            ),
          ],
          if (note != null) ...<Widget>[
            SizedBox(height: space.xs),
            Text(note, style: text.small),
          ],
          if (phone != null) ...<Widget>[
            SizedBox(height: space.sm),
            SelectableText(phone, style: text.h2),
          ],
          if (extension != null)
            Text(AppTexts.crisisExtensionHint(extension), style: text.small),
          if (phone != null && dial != null) ...<Widget>[
            SizedBox(height: space.md),
            FilledButton.icon(
              onPressed: () => unawaited(
                _open(
                  context,
                  () => launcher.dial(dial.uri),
                  AppTexts.crisisCallFailed(phone),
                ),
              ),
              icon: const Icon(RbIcons.phone, size: RbSize.iconSmall),
              label: const Text(AppTexts.crisisCall),
            ),
          ],
          if (url != null) ...<Widget>[
            SizedBox(height: space.sm),
            OutlinedButton.icon(
              onPressed: () => unawaited(
                _open(
                  context,
                  () => launcher.openWeb(url),
                  AppTexts.crisisWebFailed(url),
                ),
              ),
              icon: const Icon(RbIcons.externalLink, size: RbSize.iconSmall),
              label: const Text(AppTexts.crisisOpenWeb),
            ),
          ],
        ],
      ),
    );
  }
}
