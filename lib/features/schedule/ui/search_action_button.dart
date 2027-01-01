import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';

/// Ikon cari di bar atas Eisenhower, Kanban, dan Daftar.
class SearchActionButton extends StatelessWidget {
  const SearchActionButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('search_button'),
      tooltip: AppTexts.searchOpen,
      onPressed: () => unawaited(context.push(AppRoutes.taskSearch)),
      icon: const Icon(RbIcons.search),
    );
  }
}
