class AudioEqualizerPreset {
  const AudioEqualizerPreset({
    required this.id,
    required this.name,
    required this.gains,
  });

  final String id;
  final String name;
  final List<double> gains;

  static const bandFrequencies = <double>[
    60,
    170,
    310,
    600,
    1000,
    3000,
    6000,
    12000,
    14000,
    16000,
  ];

  static final List<AudioEqualizerPreset> values = [
    _preset('default', 'Default', const [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]),
    _preset('classical', 'Classical', const [0, 0, 0, 0, 0, 0, -4, -4, -4, -5]),
    _preset('club', 'Club', const [0, 0, 2, 4, 4, 4, 2, 0, 0, 0]),
    _preset('dance', 'Dance', const [5, 4, 2, 0, 0, -3, -4, -4, 0, 0]),
    _preset('fullBass', 'Full Bass', const [5, 5, 5, 3, 1, -2, -4, -5, -5, -5]),
    _preset(
      'fullBassAndTreble',
      'Full Bass & Treble',
      const [5, 5, 4, 1, -1, 0, 4, 6, 6, 6],
    ),
    _preset(
        'fullTreble', 'Full Treble', const [-5, -5, -5, -2, 1, 5, 7, 7, 7, 7]),
    _preset('laptop', 'Laptop', const [2, 1, -2, -2, 1, 3, 3, 2, 0, -1]),
    _preset('largeHall', 'Large Hall', const [4, 4, 2, 2, 0, -2, -2, -2, 0, 0]),
    _preset('live', 'Live', const [-3, 0, 2, 3, 3, 3, 2, 1, 1, 1]),
    _preset('loudness', 'Loudness', const [8, 6, 2, 0, -1, -1, 0, 2, 4, 5]),
    _preset('party', 'Party', const [4, 4, 0, 0, 0, 0, 0, 0, 4, 4]),
    _preset('pop', 'Pop', const [-1, 2, 4, 5, 3, 0, -1, -1, -1, -1]),
    _preset('reggae', 'Reggae', const [0, 0, -1, -3, 0, 4, 4, 0, 0, 0]),
    _preset('rock', 'Rock', const [4, 3, 1, -1, -2, 1, 4, 5, 5, 5]),
    _preset('ska', 'Ska', const [-2, -4, -4, -1, 2, 3, 4, 5, 5, 5]),
    _preset('soft', 'Soft', const [2, 1, 0, -1, 0, 2, 4, 5, 5, 5]),
    _preset('softRock', 'Soft Rock', const [2, 2, 1, -1, -2, 0, 3, 4, 4, 5]),
    _preset('techno', 'Techno', const [4, 3, 0, -3, -2, 0, 4, 5, 5, 4]),
  ];

  static AudioEqualizerPreset _preset(
    String id,
    String name,
    List<double> gains,
  ) =>
      AudioEqualizerPreset(
        id: id,
        name: name,
        gains: List<double>.unmodifiable(gains),
      );

  static AudioEqualizerPreset? byId(String id) {
    for (final preset in values) {
      if (preset.id == id) return preset;
    }
    return null;
  }
}
