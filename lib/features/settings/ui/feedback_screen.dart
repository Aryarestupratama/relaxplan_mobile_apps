import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Batas panjang masukan (mockup: 0/500).
const int kFeedbackMaxChars = 500;

enum FeedbackKind {
  idea(AppTexts.feedbackIdea),
  issue(AppTexts.feedbackIssue),
  other(AppTexts.feedbackOther);

  const FeedbackKind(this.label);
  final String label;
}

/// Kirim masukan (mockup). Hanya tampilan: isian diperiksa di perangkat,
/// belum dikirim ke mana pun karena belum ada tujuan umpan balik (OQ-P108).
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final TextEditingController _message = TextEditingController();
  FeedbackKind _kind = FeedbackKind.idea;
  bool _withDevice = true;
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  void _send() {
    if (_message.text.trim().isEmpty) {
      setState(() => _error = AppTexts.feedbackEmpty);
      return;
    }
    Snack.show(context, AppTexts.settingsSoon);
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final text = context.rbText;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(space.screenPadding),
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(AppTexts.feedbackTitle, style: text.h1),
                  ),
                  SizedBox(height: space.sm),
                  Text(AppTexts.feedbackIntro, style: text.small),
                  SizedBox(height: space.lg),
                  Semantics(
                    header: true,
                    child: Text(AppTexts.feedbackKindLabel, style: text.h3),
                  ),
                  SizedBox(height: space.sm),
                  Wrap(
                    spacing: space.sm,
                    children: <Widget>[
                      for (final FeedbackKind k in FeedbackKind.values)
                        ChoiceChip(
                          key: Key('feedback_kind_${k.name}'),
                          label: Text(k.label),
                          selected: _kind == k,
                          showCheckmark: true,
                          shape: const StadiumBorder(),
                          onSelected: (_) => setState(() => _kind = k),
                        ),
                    ],
                  ),
                  SizedBox(height: space.lg),
                  InputField(
                    key: const Key('feedback_message'),
                    label: AppTexts.feedbackMessageLabel,
                    hint: AppTexts.feedbackMessageHint,
                    controller: _message,
                    maxLines: 6,
                    errorText: _error,
                    keyboardType: TextInputType.multiline,
                    inputFormatters: <TextInputFormatter>[
                      LengthLimitingTextInputFormatter(kFeedbackMaxChars),
                    ],
                    onChanged: (_) => setState(() => _error = null),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: EdgeInsets.only(top: space.sm / 2),
                      child: Text(
                        '${_message.text.length}/$kFeedbackMaxChars',
                        key: const Key('feedback_counter'),
                        style: text.small,
                      ),
                    ),
                  ),
                  SizedBox(height: space.md),
                  Divider(height: 1, color: context.rbColors.hairline),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: space.md),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(AppTexts.feedbackDevice, style: text.h3),
                              Text(
                                AppTexts.feedbackDeviceHint,
                                style: text.small,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          key: const Key('feedback_device'),
                          value: _withDevice,
                          onChanged: (bool v) =>
                              setState(() => _withDevice = v),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: context.rbColors.hairline),
                ],
              ),
            ),
            Divider(height: 1, color: context.rbColors.hairline),
            Padding(
              padding: EdgeInsets.all(space.screenPadding),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('feedback_send'),
                  onPressed: _send,
                  child: const Text(AppTexts.feedbackSend),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
