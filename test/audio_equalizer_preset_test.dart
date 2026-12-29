import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playback/models/audio_equalizer_preset.dart';

void main() {
  test('includes the PotPlayer equalizer presets with ten supported bands', () {
    expect(
      AudioEqualizerPreset.values.map((preset) => preset.name),
      [
        'Default',
        'Classical',
        'Club',
        'Dance',
        'Full Bass',
        'Full Bass & Treble',
        'Full Treble',
        'Laptop',
        'Large Hall',
        'Live',
        'Loudness',
        'Party',
        'Pop',
        'Reggae',
        'Rock',
        'Ska',
        'Soft',
        'Soft Rock',
        'Techno',
      ],
    );
    for (final preset in AudioEqualizerPreset.values) {
      expect(preset.gains, hasLength(10));
      expect(preset.gains.every((gain) => gain.isFinite), isTrue);
    }
  });
}
