import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';

/// Kolom "Cari tugas" di Beranda (mockup 8). Hanya pintu: mengetuknya
/// membuka layar Pencarian (SCR-P34), tempat mengetik.
class HomeSearchField extends StatelessWidget {
  const HomeSearchField({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('home_search_field'),
      tooltip: AppTexts.searchOpen,
      icon: const Icon(RbIcons.search),
      onPressed: () => unawaited(context.push(AppRoutes.search)),
    );
  }
}
