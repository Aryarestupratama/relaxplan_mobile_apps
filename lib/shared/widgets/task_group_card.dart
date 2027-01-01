import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';

/// Satu kartu putih berisi beberapa baris tugas, dipisah garis tipis.
class TaskGroupCard extends StatelessWidget {
  const TaskGroupCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    return Container(
      decoration: BoxDecoration(
        borderRadius: RbRadius.bubble,
        border: Border.all(color: colors.hairline),
        boxShadow: RbShadow.card(colors),
      ),
      child: Material(
        color: colors.card,
        borderRadius: RbRadius.bubble,
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: <Widget>[
            for (final (int i, Widget child) in children.indexed) ...<Widget>[
              if (i > 0)
                Divider(height: 1, thickness: 1, color: colors.hairline),
              child,
            ],
          ],
        ),
      ),
    );
  }
}
