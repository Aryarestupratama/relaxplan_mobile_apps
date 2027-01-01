import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Membungkus satu baris Kotak Notifikasi agar bisa digeser ke kiri dan
/// membuka dua tombol, Tunda dan Hapus (CMP-P23, mockup 31).
///
/// Buka atau tutup dipegang pemanggil ([revealed], [onRevealedChanged]) supaya
/// hanya satu baris terbuka sekaligus. Geser bukan satu-satunya jalan: Tunda
/// dan Hapus juga tersedia sebagai aksi TalkBack pada baris
/// ([snoozeSemantics], [deleteSemantics]), jadi tidak butuh gestur
/// (RULE-P055). Tombol hanya dibangun saat terbuka atau sedang digeser,
/// sehingga tidak ikut terbaca saat tertutup.
class NotificationSwipe extends StatefulWidget {
  const NotificationSwipe({
    super.key,
    required this.child,
    required this.revealed,
    required this.onRevealedChanged,
    this.onSnooze,
    required this.onDelete,
    this.snoozeSemantics = '',
    required this.deleteSemantics,
    this.primaryIcon = RbIcons.clock,
    this.primaryLabel = AppTexts.inboxSnooze,
    this.primaryKey = const Key('inbox_swipe_snooze'),
    this.deleteKey = const Key('inbox_swipe_delete'),
    this.hint = AppTexts.inboxSwipeHint,
    this.flat = false,
    this.primaryBackground,
    this.deleteBackground,
    this.deleteColor,
  });

  /// Warna tombol Hapus; bawaan `card` dengan teks `danger`.
  final Color? deleteBackground;
  final Color? deleteColor;

  /// Latar tombol pertama pada mode [flat]; bawaan `tint`.
  final Color? primaryBackground;

  /// Tombol datar tanpa garis dan sudut, untuk daftar tanpa kartu (mockup 31).
  final bool flat;

  /// Aksi pertama (bawaan Tunda); daftar Catatan memakainya untuk
  /// "Sematkan" (mockup 32).
  final IconData primaryIcon;
  final String primaryLabel;
  final Key primaryKey;
  final Key deleteKey;
  final String hint;

  final Widget child;
  final bool revealed;
  final ValueChanged<bool> onRevealedChanged;

  /// Null bila hanya ada aksi Hapus (daftar Acara).
  final VoidCallback? onSnooze;
  final VoidCallback onDelete;

  /// Label aksi TalkBack dan tombol, mis. "Tunda: Deadline besok".
  final String snoozeSemantics;
  final String deleteSemantics;

  @override
  State<NotificationSwipe> createState() => _NotificationSwipeState();
}

class _NotificationSwipeState extends State<NotificationSwipe> {
  /// Posisi geser selama jari menyentuh (0 sampai -lebar aksi).
  double _drag = 0;
  bool _dragging = false;

  /// Kecepatan geser (piksel per detik) yang dianggap sengaja membuka atau
  /// menutup, tanpa melihat jarak.
  static const double _flingVelocity = 300;

  double _actionWidth(BuildContext context) {
    final double scale = MediaQuery.textScalerOf(context)
        .scale(1)
        .clamp(1.0, 1.6)
        .toDouble();
    return RbSize.inboxActionWidth * scale;
  }

  void _close() => widget.onRevealedChanged(false);

  void _snooze() {
    _close();
    widget.onSnooze?.call();
  }

  void _delete() {
    _close();
    widget.onDelete();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasPrimary = widget.onSnooze != null;
    final double extent = _actionWidth(context) * (hasPrimary ? 2 : 1);
    final double offset = _dragging ? _drag : (widget.revealed ? -extent : 0.0);
    final bool showActions = widget.revealed || _dragging;
    final bool instant = _dragging || MediaQuery.disableAnimationsOf(context);
    // Kartu menyempit seperti mockup 31. Pada teks besar ruangnya tidak
    // cukup, jadi kartu digeser keluar layar.
    final bool shrink = MediaQuery.textScalerOf(context).scale(1) <= 1.3;
    final double gap = widget.flat ? 0 : context.rbSpace.xs;
    final Duration duration = instant ? Duration.zero : RbMotion.feedback;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: (DragStartDetails details) {
        setState(() {
          _dragging = true;
          _drag = widget.revealed ? -extent : 0;
        });
      },
      onHorizontalDragUpdate: (DragUpdateDetails details) {
        setState(() {
          _drag = (_drag + details.delta.dx).clamp(-extent, 0.0).toDouble();
        });
      },
      onHorizontalDragEnd: (DragEndDetails details) {
        final double velocity = details.primaryVelocity ?? 0;
        final bool open = velocity.abs() > _flingVelocity
            ? velocity < 0
            : _drag < -extent / 2;
        setState(() => _dragging = false);
        if (open != widget.revealed) {
          widget.onRevealedChanged(open);
        }
      },
      onHorizontalDragCancel: () => setState(() => _dragging = false),
      child: Stack(
        children: <Widget>[
          if (showActions)
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: extent - gap,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (hasPrimary) ...<Widget>[
                        Expanded(
                          child: _SwipeAction(
                            key: widget.primaryKey,
                            icon: widget.primaryIcon,
                            label: widget.primaryLabel,
                            semanticsLabel: widget.snoozeSemantics,
                            background: widget.flat
                                ? widget.primaryBackground ??
                                      context.rbColors.tint
                                : context.rbColors.soft,
                            color: context.rbColors.primary,
                            onTap: _snooze,
                            flat: widget.flat,
                          ),
                        ),
                        SizedBox(width: gap),
                      ],
                      Expanded(
                        child: _SwipeAction(
                          key: widget.deleteKey,
                          icon: RbIcons.delete,
                          label: AppTexts.delete,
                          semanticsLabel: widget.deleteSemantics,
                          background:
                              widget.deleteBackground ?? context.rbColors.card,
                          color: widget.deleteColor ?? context.rbColors.danger,
                          onTap: _delete,
                          flat: widget.flat,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          AnimatedPadding(
            duration: duration,
            padding: EdgeInsets.only(right: shrink ? -offset : 0),
            child: AnimatedContainer(
              duration: duration,
              transform: Matrix4.translationValues(shrink ? 0 : offset, 0, 0),
              child: MergeSemantics(
                child: Semantics(
                  hint: widget.hint,
                  customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
                    if (widget.onSnooze case final VoidCallback snooze)
                      CustomSemanticsAction(label: widget.snoozeSemantics):
                          snooze,
                    CustomSemanticsAction(label: widget.deleteSemantics):
                        widget.onDelete,
                  },
                  child: widget.child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwipeAction extends StatelessWidget {
  const _SwipeAction({
    super.key,
    required this.icon,
    required this.label,
    required this.semanticsLabel,
    required this.background,
    required this.color,
    required this.onTap,
    required this.flat,
  });

  final bool flat;
  final IconData icon;
  final String label;
  final String semanticsLabel;
  final Color background;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Material(
        color: background,
        shape: flat
            ? const RoundedRectangleBorder()
            : RoundedRectangleBorder(
                borderRadius: RbRadius.card,
                side: BorderSide(color: context.rbColors.border),
              ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: RbSize.touchTarget,
              minHeight: RbSize.touchTarget,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(icon, size: RbSize.iconSmall, color: color),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: text.caption.copyWith(color: color),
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
