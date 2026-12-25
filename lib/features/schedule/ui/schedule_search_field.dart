import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Kolom "Cari tugas" di atas Jadwal minggu; ketuk untuk membuka Pencarian Tugas.
class ScheduleSearchField extends StatelessWidget {
  const ScheduleSearchField({
    super.key,
    this.fieldKey = const Key('search_button'),
    this.hint = AppTexts.searchOpen,
    this.route = AppRoutes.taskSearch,
  });

  final Key fieldKey;
  final String hint;
  final String route;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Semantics(
      button: true,
      child: InkWell(
        key: fieldKey,
        borderRadius: RbRadius.card,
        onTap: () => unawaited(context.push(route)),
        child: Container(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          padding: EdgeInsets.symmetric(horizontal: space.md),
          decoration: BoxDecoration(
            borderRadius: RbRadius.card,
            border: Border.all(color: colors.hairline),
          ),
          child: Row(
            children: <Widget>[
              const Icon(RbIcons.search, size: RbSize.iconSmall),
              SizedBox(width: space.sm),
              Expanded(
                child: Text(hint, style: context.rbText.caption),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
