import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/app_nav_item.dart';

/// Navigasi bawah (CMP-P06): empat item dan tombol "+" bulat di tengah.
///
/// [items] berisi tepat empat item; dua pertama di kiri tombol "+", dua
/// berikutnya di kanan. Item aktif: ikon dan label tebal `primary` dengan
/// pil tint `soft`; tidak aktif `textSecondary`; label selalu tampil
/// (makna tidak hanya lewat warna, RULE-P052). Label menyusut agar utuh
/// pada teks 200% (RULE-P055).
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.onAdd,
    required this.addLabel,
  }) : assert(items.length == 4, 'Navigasi bawah memuat tepat empat item.');

  final List<AppNavItem> items;

  /// Indeks item aktif pada [items], atau null bila tidak ada.
  final int? selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onAdd;

  /// Nama tombol "+" untuk pembaca layar.
  final String addLabel;

  Widget _item(int index) {
    return Expanded(
      child: _NavItemButton(
        item: items[index],
        selected: selectedIndex == index,
        onTap: () => onSelected(index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        boxShadow: RbShadow.navBar(colors),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: RbSize.navBarHeight),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: space.xs),
            child: Row(
              children: <Widget>[
                _item(0),
                _item(1),
                _AddButton(label: addLabel, onTap: onAdd),
                _item(2),
                _item(3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItemButton extends StatelessWidget {
  const _NavItemButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Color ink = selected ? colors.primary : colors.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        key: Key('nav_${item.id}'),
        onTap: onTap,
        borderRadius: RbRadius.card,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: space.xs),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: RbSize.navPillWidth,
                  height: RbSize.navPillHeight,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    // Tint hanya pada item aktif; yang lain tanpa latar.
                    color: selected
                        ? colors.soft.withValues(alpha: 0.5)
                        : null,
                    borderRadius: RbRadius.pill,
                  ),
                  child: Icon(item.icon, size: RbSize.icon, color: ink),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: text.caption.copyWith(
                      color: ink,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatefulWidget {
  const _AddButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<_AddButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final String label = widget.label;
    final VoidCallback onTap = widget.onTap;
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: space.sm),
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: Material(
          color: colors.primary,
          shape: const CircleBorder(),
          child: InkWell(
            key: const Key('nav_add_button'),
            customBorder: const CircleBorder(),
            onTap: onTap,
            onHighlightChanged: (bool pressed) =>
                setState(() => _pressed = pressed),
            // Mengecil sedikit saat ditekan (P150).
            child: AnimatedScale(
              scale: _pressed ? 0.92 : 1,
              duration: RbMotion.resolve(context, RbMotion.feedback),
              curve: RbMotion.curve,
              child: SizedBox(
                width: RbSize.navAddButton,
                height: RbSize.navAddButton,
                child: Icon(
                  RbIcons.add,
                  size: RbSize.icon,
                  color: colors.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
