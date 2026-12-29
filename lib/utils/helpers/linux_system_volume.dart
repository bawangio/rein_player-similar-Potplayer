import 'dart:io';

typedef LinuxAudioProcessRunner = Future<ProcessResult> Function(
    String executable, List<String> arguments);

class LinuxSystemVolume {
  LinuxSystemVolume({LinuxAudioProcessRunner? runProcess})
      : _runProcess = runProcess ?? Process.run;

  static const _sink = '@DEFAULT_SINK@';
  final LinuxAudioProcessRunner _runProcess;

  Future<int> readPercent() async {
    final result = await _runProcess(
      'pactl',
      ['get-sink-volume', _sink],
    );
    if (result.exitCode != 0) {
      throw StateError(
        'Could not read the default system audio volume: '
        '${result.stderr.toString().trim()}',
      );
    }
    final channels = parseChannelVolumes(result.stdout.toString());
    final average =
        channels.reduce((total, volume) => total + volume) / channels.length;
    return average.round().clamp(0, 100).toInt();
  }

  Future<void> setPercent(int percent) async {
    if (percent < 0 || percent > 100) {
      throw RangeError.range(percent, 0, 100, 'percent');
    }

    final result = await _runProcess(
      'pactl',
      ['get-sink-volume', _sink],
    );
    if (result.exitCode != 0) {
      throw StateError(
        'Could not read the default system audio volume: '
        '${result.stderr.toString().trim()}',
      );
    }
    final channels = parseChannelVolumes(result.stdout.toString());
    final average =
        channels.reduce((total, volume) => total + volume) / channels.length;
    final factor = average == 0 ? null : percent / average;
    final arguments = [
      'set-sink-volume',
      _sink,
      ...channels.map(
        (volume) =>
            '${(factor == null ? percent : (volume * factor).round()).clamp(0, 100)}%',
      ),
    ];
    final setResult = await _runProcess('pactl', arguments);
    if (setResult.exitCode != 0) {
      throw StateError(
        'Could not change the default system audio volume: '
        '${setResult.stderr.toString().trim()}',
      );
    }
  }

  static List<double> parseChannelVolumes(String output) {
    final matches = RegExp(r'/\s*(\d+(?:\.\d+)?)%').allMatches(output);
    final channels = matches
        .map((match) => double.parse(match.group(1)!))
        .toList(growable: false);
    if (channels.isEmpty ||
        channels.any((volume) => !volume.isFinite || volume < 0)) {
      throw const FormatException(
        'The system audio volume response contained no valid channel levels.',
      );
    }
    return channels;
  }
}
