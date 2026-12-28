import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/helpers/disc_resume_policy.dart';

void main() {
  test('automatic disc resume keeps the saved position without prompting', () {
    expect(
      shouldPromptDiscResume(
        isOpticalDisc: true,
        behavior: DiscResumeBehavior.resumeAutomatically,
        savedPosition: 42,
      ),
      isFalse,
    );

    final decision = resolveDiscResumeDecision(
      isOpticalDisc: true,
      behavior: DiscResumeBehavior.resumeAutomatically,
      savedPosition: 42,
    );
    expect(decision.positionSeconds, 42);
    expect(decision.skipIntro, isFalse);
  });

  test('prompt mode asks only when a useful saved position exists', () {
    expect(
      shouldPromptDiscResume(
        isOpticalDisc: true,
        behavior: DiscResumeBehavior.prompt,
        savedPosition: 5,
      ),
      isFalse,
    );
    expect(
      shouldPromptDiscResume(
        isOpticalDisc: true,
        behavior: DiscResumeBehavior.prompt,
        savedPosition: 42,
      ),
      isTrue,
    );

    final resume = resolveDiscResumeDecision(
      isOpticalDisc: true,
      behavior: DiscResumeBehavior.prompt,
      savedPosition: 42,
      promptAccepted: true,
    );
    expect(resume.positionSeconds, 42);
    expect(resume.skipIntro, isFalse);

    final startOver = resolveDiscResumeDecision(
      isOpticalDisc: true,
      behavior: DiscResumeBehavior.prompt,
      savedPosition: 42,
      promptAccepted: false,
    );
    expect(startOver.positionSeconds, isNull);
    expect(startOver.skipIntro, isTrue);
  });

  test('start-from-beginning bypasses disc resume and intro skip', () {
    final decision = resolveDiscResumeDecision(
      isOpticalDisc: true,
      behavior: DiscResumeBehavior.startFromBeginning,
      savedPosition: 42,
    );

    expect(decision.positionSeconds, isNull);
    expect(decision.skipIntro, isTrue);
  });

  test('disc resume preferences do not change ordinary media', () {
    final decision = resolveDiscResumeDecision(
      isOpticalDisc: false,
      behavior: DiscResumeBehavior.startFromBeginning,
      savedPosition: 42,
    );

    expect(decision.positionSeconds, 42);
    expect(decision.skipIntro, isFalse);
  });
}
