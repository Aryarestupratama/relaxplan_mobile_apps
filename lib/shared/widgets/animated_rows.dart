import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';

/// Kolom yang menganimasikan baris masuk dan keluar, dikenali lewat key.
class AnimatedRows extends StatefulWidget {
  const AnimatedRows({
    required this.children,
    required this.divider,
    super.key,
  });
  final List<Widget> children;
  final Widget divider;

  @override
  State<AnimatedRows> createState() => _AnimatedRowsState();
}

class _AnimatedRowsState extends State<AnimatedRows>
    with TickerProviderStateMixin {
  final List<_Row> _rows = <_Row>[];

  @override
  void initState() {
    super.initState();
    for (final (int i, Widget w) in widget.children.indexed) {
      _rows.add(_Row(w.key ?? ValueKey<int>(i), w, _controller(1)));
    }
  }

  AnimationController _controller(double value) =>
      AnimationController(vsync: this, duration: RbMotion.normal, value: value);

  @override
  void didUpdateWidget(AnimatedRows old) {
    super.didUpdateWidget(old);
    final bool reduced = RbMotion.reduced(context);
    final Map<Key, Widget> next = <Key, Widget>{
      for (final (int i, Widget w) in widget.children.indexed)
        w.key ?? ValueKey<int>(i): w,
    };
    for (final _Row row in _rows.toList()) {
      final Widget? w = next[row.key];
      if (w != null) {
        row.child = w;
        row.leaving = false;
        row.c.forward();
      } else if (!row.leaving) {
        row.leaving = true;
        if (reduced) row.c.value = 0;
        row.c.reverse().whenComplete(() {
          if (!mounted || !row.leaving) return;
          setState(() => _rows.remove(row));
          row.c.dispose();
        });
      }
    }
    int at = 0;
    for (final MapEntry<Key, Widget> e in next.entries) {
      final int i = _rows.indexWhere((_Row r) => r.key == e.key);
      if (i >= 0) {
        at = i + 1;
      } else {
        final _Row row = _Row(e.key, e.value, _controller(reduced ? 1 : 0));
        row.c.forward();
        _rows.insert(at++, row);
      }
    }
  }

  @override
  void dispose() {
    for (final _Row row in _rows) {
      row.c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      for (final (int i, _Row row) in _rows.indexed)
        SizeTransition(
          key: ObjectKey(row),
          sizeFactor: row.c,
          child: FadeTransition(
            opacity: row.c,
            child: IgnorePointer(
              ignoring: row.leaving,
              child: Column(
                children: <Widget>[if (i > 0) widget.divider, row.child],
              ),
            ),
          ),
        ),
    ],
  );
}

class _Row {
  _Row(this.key, this.child, this.c);
  final Key key;
  Widget child;
  final AnimationController c;
  bool leaving = false;
}
