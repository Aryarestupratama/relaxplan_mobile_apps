import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Tombol kaca pembesar yang membuka Pencarian (SCR-P34), dipakai Beranda
/// dan layar Tugas.
class SearchButton extends StatelessWidget {
  const SearchButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('search_button'),
      tooltip: AppTexts.searchOpen,
      constraints: const BoxConstraints(
        minWidth: RbSize.touchTarget,
        minHeight: RbSize.touchTarget,
      ),
      onPressed: () => unawaited(context.push(AppRoutes.search)),
      icon: const Icon(RbIcons.search),
    );
  }
}
