import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';

/// Menunggu usulan pembagian (SCR-P14).
class SplitLoadingView extends StatelessWidget {
  const SplitLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(space.screenPadding),
        child: Semantics(
          liveRegion: true,
          container: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const CircularProgressIndicator(),
              SizedBox(height: space.xl),
              Text(
                AppTexts.splitLoadingTitle,
                style: text.h2,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: space.sm),
              Text(
                AppTexts.splitLoadingMessage,
                style: text.small,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
