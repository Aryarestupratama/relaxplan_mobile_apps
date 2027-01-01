import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/consent/data/ai_consent_snapshot.dart';
import 'package:relaxplan/features/consent/state/ai_consent_controller.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Gerbang consent AI (ADR-P12, FR-P002): membungkus hanya alur Bagi dengan
/// AI. Menampilkan [child] bila consent versi terbaru sudah disetujui;
/// selain itu memuat teks dari server dan meminta persetujuan. Tugas dan
/// pengingat tidak pernah lewat gerbang ini.
///
/// [onDeclined] dipanggil saat pengguna memilih "Nanti saja"; pemanggil
/// biasanya menutup layarnya.
class AiConsentGate extends ConsumerStatefulWidget {
  const AiConsentGate({
    required this.child,
    required this.onDeclined,
    super.key,
  });

  final Widget child;
  final VoidCallback onDeclined;

  @override
  ConsumerState<AiConsentGate> createState() => _AiConsentGateState();
}

class _AiConsentGateState extends ConsumerState<AiConsentGate> {
  bool _saving = false;
  String? _saveError;

  Future<void> _accept() async {
    setState(() {
      _saving = true;
      _saveError = null;
    });
    final Object? failure = await ref.read(aiConsentProvider.notifier).accept();
    if (!mounted) {
      return;
    }
    setState(() {
      _saving = false;
      _saveError = failure == null
          ? null
          : (failure is ApiException
                ? failure.message
                : AppTexts.consentSaveFailed);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<AiConsentSnapshot> consent = ref.watch(aiConsentProvider);
    final space = context.rbSpace;

    return consent.when(
      loading: () => Center(
        child: Semantics(
          liveRegion: true,
          label: AppTexts.consentLoading,
          child: const CircularProgressIndicator(),
        ),
      ),
      error: (Object error, StackTrace stackTrace) => Padding(
        padding: EdgeInsets.all(space.screenPadding),
        child: ErrorAlert(
          icon: RbIcons.errorField,
          message: error is ApiException
              ? error.message
              : AppTexts.consentNeedsInternet,
          onRetry: () => ref.invalidate(aiConsentProvider),
        ),
      ),
      data: (AiConsentSnapshot snapshot) {
        if (snapshot.state.granted) {
          return widget.child;
        }
        return _ConsentPrompt(
          document: snapshot.document,
          saving: _saving,
          error: _saveError,
          onAccept: _accept,
          onDecline: widget.onDeclined,
        );
      },
    );
  }
}

class _ConsentPrompt extends StatelessWidget {
  const _ConsentPrompt({
    required this.document,
    required this.saving,
    required this.error,
    required this.onAccept,
    required this.onDecline,
  });

  final AiConsentDocument document;
  final bool saving;
  final String? error;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final colors = context.rbColors;
    final space = context.rbSpace;
    final String? message = error;

    return ListView(
      padding: EdgeInsets.all(space.guestPadding),
      children: <Widget>[
        ExcludeSemantics(child: Icon(RbIcons.aiConsent, color: colors.primary)),
        SizedBox(height: space.md),
        Semantics(header: true, child: Text(document.title, style: text.h1)),
        SizedBox(height: space.lg),
        Text(document.text, style: text.body),
        SizedBox(height: space.xl),
        if (message != null) ...<Widget>[
          ErrorAlert(icon: RbIcons.errorField, message: message),
          SizedBox(height: space.lg),
        ],
        TapShrink(
          child: FilledButton(
            key: const Key('consent_accept'),
            onPressed: saving ? null : onAccept,
            child: Text(saving ? AppTexts.processing : AppTexts.consentAccept),
          ),
        ),
        SizedBox(height: space.sm),
        TextButton(
          key: const Key('consent_decline'),
          onPressed: saving ? null : onDecline,
          child: const Text(AppTexts.consentDecline),
        ),
      ],
    );
  }
}
