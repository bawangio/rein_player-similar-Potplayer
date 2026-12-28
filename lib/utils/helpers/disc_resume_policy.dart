import 'package:rein_player/utils/constants/rp_enums.dart';

class DiscResumeDecision {
  const DiscResumeDecision({
    required this.positionSeconds,
    required this.skipIntro,
  });

  final int? positionSeconds;
  final bool skipIntro;
}

bool shouldPromptDiscResume({
  required bool isOpticalDisc,
  required DiscResumeBehavior behavior,
  required int? savedPosition,
}) =>
    isOpticalDisc &&
    behavior == DiscResumeBehavior.prompt &&
    savedPosition != null &&
    savedPosition > 5;

DiscResumeDecision resolveDiscResumeDecision({
  required bool isOpticalDisc,
  required DiscResumeBehavior behavior,
  required int? savedPosition,
  bool? promptAccepted,
}) {
  if (!isOpticalDisc) {
    return DiscResumeDecision(positionSeconds: savedPosition, skipIntro: false);
  }

  return switch (behavior) {
    DiscResumeBehavior.resumeAutomatically => DiscResumeDecision(
        positionSeconds:
            savedPosition != null && savedPosition > 5 ? savedPosition : null,
        skipIntro: false,
      ),
    DiscResumeBehavior.prompt => DiscResumeDecision(
        positionSeconds: promptAccepted == true ? savedPosition : null,
        skipIntro: savedPosition != null &&
            savedPosition > 5 &&
            promptAccepted != true,
      ),
    DiscResumeBehavior.startFromBeginning => const DiscResumeDecision(
        positionSeconds: null,
        skipIntro: true,
      ),
  };
}
