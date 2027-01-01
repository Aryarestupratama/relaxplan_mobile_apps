import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/floating.dart';
import 'package:relaxplan/shared/widgets/land_in.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Galat umum layar penuh (mockup 47): "Ada yang belum berjalan". Baru
/// halaman; belum ada alur yang membukanya otomatis. [code] (mis. ERR-502)
/// hanya teks kecil di bawah tombol. "Coba lagi" kembali ke layar sebelumnya
/// (atau Beranda bila tidak ada).
class ServerErrorScreen extends StatelessWidget {
  const ServerErrorScreen({super.key, this.code});

  final String? code;

  void _retry(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? errorCode = (code == null || code!.trim().isEmpty)
        ? null
        : code!.trim();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: EdgeInsets.all(space.sm),
                child: IconButton(
                  key: const Key('server_error_back'),
                  tooltip: AppTexts.back,
                  constraints: const BoxConstraints(
                    minWidth: RbSize.touchTarget,
                    minHeight: RbSize.touchTarget,
                  ),
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Icon(RbIcons.back, color: colors.primary),
                ),
              ),
            ),
            Expanded(
              // Isi di tengah layar (mockup 47); tetap bisa digulir saat
              // teks diperbesar.
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Padding(
                        // Bawah = tinggi baris tombol kembali, agar isi
                        // berada di tengah layar, bukan di tengah sisa ruang.
                        padding: EdgeInsets.fromLTRB(
                          space.screenPadding,
                          space.md,
                          space.screenPadding,
                          RbSize.touchTarget + 2 * space.sm,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            // Awan melayang pelan: loop tak hingga ke-3
                            // (Design 9, OQ-P144), berhenti saat pengurangan
                            // gerak (P149).
                            Center(
                              child: LandIn(
                                child: Floating(
                                  key: const Key('server_error_cloud'),
                                  child: Container(
                                    width: RbSize.stoppedIconCircle,
                                    height: RbSize.stoppedIconCircle,
                                    decoration: BoxDecoration(
                                      color: colors.soft,
                                      shape: BoxShape.circle,
                                    ),
                                    child: ExcludeSemantics(
                                      child: Icon(
                                        RbIcons.cloudOff,
                                        size: RbSize.icon,
                                        color: colors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: space.xl),
                            Semantics(
                              header: true,
                              child: Text(
                                AppTexts.serverErrorTitle,
                                textAlign: TextAlign.center,
                                style: text.h2,
                              ),
                            ),
                            SizedBox(height: space.sm),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: space.sm,
                              ),
                              child: Text(
                                AppTexts.serverErrorMessage,
                                textAlign: TextAlign.center,
                                style: text.small.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                            SizedBox(height: space.xl),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: RbRadius.pill,
                                boxShadow: RbShadow.panel(colors),
                              ),
                              child: TapShrink(
                                child: FilledButton(
                                  key: const Key('server_error_retry'),
                                  onPressed: () => _retry(context),
                                  child: const Text(AppTexts.retry),
                                ),
                              ),
                            ),
                            SizedBox(height: space.sm),
                            TextButton(
                              key: const Key('server_error_home'),
                              onPressed: () => context.go(AppRoutes.home),
                              child: const Text(AppTexts.serverErrorBackHome),
                            ),
                            if (errorCode != null) ...<Widget>[
                              SizedBox(height: space.xs),
                              Text(
                                AppTexts.serverErrorCode(errorCode),
                                textAlign: TextAlign.center,
                                style: text.caption.copyWith(
                                  color: colors.textMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
