import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Tekan lama lalu seret untuk memindahkan tugas; tekan lama lalu lepas di
/// tempat memanggil [onHold] (sheet pindah). Pembaca layar mendapat aksi
/// [actionLabel].
class HoldToDrag extends StatefulWidget {
  const HoldToDrag({
    super.key,
    required this.task,
    required this.actionLabel,
    required this.onHold,
    required this.child,
  });

  final Task task;
  final String actionLabel;
  final VoidCallback onHold;
  final Widget child;

  @override
  State<HoldToDrag> createState() => _HoldToDragState();
}

class _HoldToDragState extends State<HoldToDrag> {
  static const double _feedbackWidth = 220;
  double _moved = 0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
        CustomSemanticsAction(label: widget.actionLabel): widget.onHold,
      },
      child: LongPressDraggable<Task>(
        data: widget.task,
        dragAnchorStrategy: (_, _, _) => const Offset(_feedbackWidth / 2, 24),
        onDragStarted: () => _moved = 0,
        onDragUpdate: (DragUpdateDetails d) => _moved += d.delta.distance,
        onDraggableCanceled: (_, _) {
          if (mounted && _moved < kTouchSlop) {
            widget.onHold();
          }
        },
        childWhenDragging: Opacity(opacity: 0.4, child: widget.child),
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: _feedbackWidth,
            child: SurfaceCard(
              child: Text(
                widget.task.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.rbText.h3,
              ),
            ),
          ),
        ),
        child: widget.child,
      ),
    );
  }
}
