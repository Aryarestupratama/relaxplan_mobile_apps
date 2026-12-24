import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Kolom "Cari tugas" di Beranda (mockup 8). Hanya pintu: mengetuknya
/// membuka layar Pencarian (SCR-P34), tempat mengetik.
class HomeSearchField extends StatelessWidget {
  const HomeSearchField({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Semantics(
      button: true,
      label: AppTexts.searchOpen,
      excludeSemantics: true,
      onTap: () => unawaited(context.push(AppRoutes.search)),
      child: Material(
        color: colors.card,
        shape: RoundedRectangleBorder(
          borderRadius: RbRadius.card,
          side: BorderSide(color: colors.border, width: RbSize.borderWidth),
        ),
        child: InkWell(
          key: const Key('home_search_field'),
          borderRadius: RbRadius.card,
          onTap: () => unawaited(context.push(AppRoutes.search)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: space.md),
              child: Row(
                children: <Widget>[
                  Icon(
                    RbIcons.search,
                    size: RbSize.iconSmall,
                    color: colors.textSecondary,
                  ),
                  SizedBox(width: space.md),
                  Expanded(
                    child: Text(
                      AppTexts.searchFieldHint,
                      style: context.rbText.small,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
