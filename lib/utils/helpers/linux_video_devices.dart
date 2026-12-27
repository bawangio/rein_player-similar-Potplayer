import 'dart:io';

class LinuxVideoDevice {
  const LinuxVideoDevice({
    required this.path,
    required this.name,
    required this.driver,
  });

  final String path;
  final String name;
  final String driver;

  static Future<List<LinuxVideoDevice>> list({bool tunersOnly = false}) async {
    final devices = <LinuxVideoDevice>[];
    await for (final entity in Directory('/dev').list(followLinks: false)) {
      final name =
          entity.uri.pathSegments.isEmpty ? '' : entity.uri.pathSegments.last;
      if (!RegExp(r'^video\d+$').hasMatch(name) ||
          FileSystemEntity.typeSync(entity.path, followLinks: true) ==
              FileSystemEntityType.notFound) {
        continue;
      }

      final sysfsPath = '/sys/class/video4linux/$name';
      final deviceName = await _readTrimmed('$sysfsPath/name');
      final driverPath = '$sysfsPath/device/driver';
      var driver = 'Unknown';
      if (await Link(driverPath).exists()) {
        driver = _basename(await Link(driverPath).resolveSymbolicLinks());
      }
      if (tunersOnly) {
        final capabilities = await Process.run(
          'v4l2-ctl',
          ['--device', entity.path, '--all'],
        );
        if (capabilities.exitCode != 0 ||
            !RegExp(
              r'^\s*Tuner\s*:',
              caseSensitive: false,
              multiLine: true,
            ).hasMatch(
              capabilities.stdout.toString(),
            )) {
          continue;
        }
      }
      devices.add(
        LinuxVideoDevice(
          path: entity.path,
          name: deviceName ?? name,
          driver: driver,
        ),
      );
    }
    devices.sort((left, right) => left.path.compareTo(right.path));
    return devices;
  }

  static Future<List<LinuxV4l2Control>> readControls(String devicePath) async {
    final result = await Process.run(
      'v4l2-ctl',
      ['--device', devicePath, '--list-ctrls-menus'],
    );
    if (result.exitCode != 0) {
      throw ProcessException(
        'v4l2-ctl',
        ['--device', devicePath, '--list-ctrls-menus'],
        result.stderr.toString(),
        result.exitCode,
      );
    }
    return LinuxV4l2Control.parseControls(result.stdout.toString());
  }

  static Future<List<LinuxV4l2VideoMode>> readVideoModes(
    String devicePath,
  ) async {
    final result = await Process.run(
      'v4l2-ctl',
      ['--device', devicePath, '--list-formats-ext'],
    );
    if (result.exitCode != 0) {
      throw ProcessException(
        'v4l2-ctl',
        ['--device', devicePath, '--list-formats-ext'],
        result.stderr.toString(),
        result.exitCode,
      );
    }
    return LinuxV4l2VideoMode.parseModes(result.stdout.toString());
  }

  static Future<void> setVideoMode({
    required String devicePath,
    required LinuxV4l2VideoMode mode,
  }) async {
    if (!mode.isValid) {
      throw ArgumentError.value(mode, 'mode', 'Invalid V4L2 video mode.');
    }
    final formatArgument =
        '--set-fmt-video=width=${mode.width},height=${mode.height},'
        'pixelformat=${mode.pixelFormat}';
    final arguments = ['--device', devicePath, formatArgument];
    if (mode.framesPerSecond != null) {
      arguments.add('--set-parm=${mode.framesPerSecond}');
    }
    final result = await Process.run('v4l2-ctl', arguments);
    if (result.exitCode != 0) {
      throw ProcessException(
        'v4l2-ctl',
        arguments,
        result.stderr.toString(),
        result.exitCode,
      );
    }
  }

  static Future<void> setControl({
    required String devicePath,
    required LinuxV4l2Control control,
    required int value,
  }) async {
    if (!control.acceptsValue(value)) {
      throw ArgumentError.value(value, 'value', 'Outside control range');
    }
    final argument = '${control.name}=$value';
    final result = await Process.run(
      'v4l2-ctl',
      ['--device', devicePath, '--set-ctrl', argument],
    );
    if (result.exitCode != 0) {
      throw ProcessException(
        'v4l2-ctl',
        ['--device', devicePath, '--set-ctrl', argument],
        result.stderr.toString(),
        result.exitCode,
      );
    }
  }

  static Future<void> setTunerFrequency({
    required String devicePath,
    required double frequencyMhz,
  }) async {
    if (!frequencyMhz.isFinite || frequencyMhz <= 0) {
      throw ArgumentError.value(
        frequencyMhz,
        'frequencyMhz',
        'Frequency must be a positive number.',
      );
    }
    final argument = '--set-freq=$frequencyMhz';
    final result = await Process.run(
      'v4l2-ctl',
      ['--device', devicePath, argument],
    );
    if (result.exitCode != 0) {
      throw ProcessException(
        'v4l2-ctl',
        ['--device', devicePath, argument],
        result.stderr.toString(),
        result.exitCode,
      );
    }
  }

  static Future<String?> _readTrimmed(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) return null;
    final value = (await file.readAsString()).trim();
    return value.isEmpty ? null : value;
  }

  static String _basename(String filePath) =>
      filePath.split(Platform.pathSeparator).last;
}

class LinuxV4l2VideoMode {
  const LinuxV4l2VideoMode({
    required this.pixelFormat,
    required this.width,
    required this.height,
    this.framesPerSecond,
  });

  static final _formatPattern = RegExp(r"^\s*\[\d+\]:\s+'([^']+)'");
  static final _sizePattern = RegExp(r'^\s*Size:\s+Discrete\s+(\d+)x(\d+)');
  static final _intervalPattern = RegExp(
    r'^\s*Interval:\s+Discrete\s+[\d.]+s\s+\(([\d.]+)\s+fps\)',
  );

  final String pixelFormat;
  final int width;
  final int height;
  final double? framesPerSecond;

  bool get isValid =>
      RegExp(r'^[A-Za-z0-9]{4}$').hasMatch(pixelFormat) &&
      width > 0 &&
      height > 0 &&
      (framesPerSecond == null ||
          (framesPerSecond!.isFinite && framesPerSecond! > 0));

  String get label => '$pixelFormat, $width x $height'
      '${framesPerSecond == null ? '' : ', $framesPerSecond fps'}';

  static List<LinuxV4l2VideoMode> parseModes(String output) {
    final modes = <LinuxV4l2VideoMode>[];
    String? pixelFormat;
    int? width;
    int? height;
    var hasDiscreteInterval = false;

    void saveSizeWithoutFrameRate() {
      final format = pixelFormat;
      final sizeWidth = width;
      final sizeHeight = height;
      if (!hasDiscreteInterval &&
          format != null &&
          sizeWidth != null &&
          sizeHeight != null) {
        modes.add(
          LinuxV4l2VideoMode(
            pixelFormat: format,
            width: sizeWidth,
            height: sizeHeight,
          ),
        );
      }
    }

    for (final line in output.split(RegExp(r'\r?\n'))) {
      final formatMatch = _formatPattern.firstMatch(line);
      if (formatMatch != null) {
        saveSizeWithoutFrameRate();
        pixelFormat = formatMatch.group(1);
        width = null;
        height = null;
        hasDiscreteInterval = false;
        continue;
      }

      final sizeMatch = _sizePattern.firstMatch(line);
      if (sizeMatch != null) {
        saveSizeWithoutFrameRate();
        width = int.tryParse(sizeMatch.group(1)!);
        height = int.tryParse(sizeMatch.group(2)!);
        hasDiscreteInterval = false;
        continue;
      }

      final intervalMatch = _intervalPattern.firstMatch(line);
      if (intervalMatch == null ||
          pixelFormat == null ||
          width == null ||
          height == null) {
        continue;
      }
      final framesPerSecond = double.tryParse(intervalMatch.group(1)!);
      if (framesPerSecond == null || !framesPerSecond.isFinite) continue;
      modes.add(
        LinuxV4l2VideoMode(
          pixelFormat: pixelFormat,
          width: width,
          height: height,
          framesPerSecond: framesPerSecond,
        ),
      );
      hasDiscreteInterval = true;
    }
    saveSizeWithoutFrameRate();
    return modes.where((mode) => mode.isValid).toList();
  }
}

class LinuxV4l2Control {
  const LinuxV4l2Control({
    required this.name,
    required this.type,
    required this.minimum,
    required this.maximum,
    required this.step,
    required this.value,
    required this.writable,
    this.menuOptions = const [],
  });

  static final _controlPattern = RegExp(
    r'^\s*([a-zA-Z0-9_]+)\s+0x[0-9a-fA-F]+\s+\(([^)]+)\)\s*:\s*(.*)$',
  );
  static final _numberPattern = RegExp(r'\b(min|max|step|value)=(-?\d+)\b');
  static final _menuOptionPattern = RegExp(r'^\s+(\d+):\s*(\S.*)$');

  final String name;
  final String type;
  final int minimum;
  final int maximum;
  final int step;
  final int value;
  final bool writable;
  final List<LinuxV4l2MenuOption> menuOptions;

  bool get isAdjustableInteger =>
      writable &&
      type == 'int' &&
      maximum > minimum &&
      maximum - minimum <= 10000 &&
      maximum - minimum >= step &&
      step > 0;

  bool get isBooleanSwitch => writable && type == 'bool';

  bool get isSelectableMenu =>
      writable &&
      (type == 'menu' || type == 'intmenu') &&
      menuOptions.isNotEmpty;

  bool acceptsValue(int candidate) {
    if (candidate < minimum ||
        candidate > maximum ||
        step <= 0 ||
        (candidate - minimum) % step != 0) {
      return false;
    }
    if (type == 'menu' || type == 'intmenu') {
      return menuOptions.any((option) => option.value == candidate);
    }
    return true;
  }

  static List<LinuxV4l2Control> parseControls(String output) {
    final controls = <LinuxV4l2Control>[];
    LinuxV4l2Control? current;

    void saveCurrent() {
      final control = current;
      if (control != null) controls.add(control);
    }

    for (final line in output.split(RegExp(r'\r?\n'))) {
      final control = tryParse(line);
      if (control != null) {
        saveCurrent();
        current = control;
        continue;
      }

      final currentControl = current;
      if (currentControl == null ||
          (currentControl.type != 'menu' && currentControl.type != 'intmenu')) {
        continue;
      }
      final optionMatch = _menuOptionPattern.firstMatch(line);
      if (optionMatch == null) continue;
      current = currentControl.copyWithMenuOption(
        LinuxV4l2MenuOption(
          value: int.parse(optionMatch.group(1)!),
          label: optionMatch.group(2)!.trim(),
        ),
      );
    }

    saveCurrent();
    return controls;
  }

  static LinuxV4l2Control? tryParse(String line) {
    final controlMatch = _controlPattern.firstMatch(line);
    if (controlMatch == null) return null;
    final values = {
      for (final match in _numberPattern.allMatches(controlMatch.group(3)!))
        match.group(1)!: int.parse(match.group(2)!),
    };
    final minimum = values['min'];
    final maximum = values['max'];
    final step = values['step'];
    final value = values['value'];
    if (controlMatch.group(2) == 'bool' && value != null) {
      return LinuxV4l2Control(
        name: controlMatch.group(1)!,
        type: controlMatch.group(2)!,
        minimum: 0,
        maximum: 1,
        step: 1,
        value: value,
        writable: !RegExp(r'\b(?:read-only|inactive)\b').hasMatch(line),
      );
    }
    if (minimum == null ||
        maximum == null ||
        step == null ||
        value == null ||
        step <= 0 ||
        maximum < minimum) {
      return null;
    }
    return LinuxV4l2Control(
      name: controlMatch.group(1)!,
      type: controlMatch.group(2)!,
      minimum: minimum,
      maximum: maximum,
      step: step,
      value: value,
      writable: !RegExp(r'\b(?:read-only|inactive)\b').hasMatch(line),
    );
  }

  LinuxV4l2Control copyWithMenuOption(LinuxV4l2MenuOption option) {
    return LinuxV4l2Control(
      name: name,
      type: type,
      minimum: minimum,
      maximum: maximum,
      step: step,
      value: value,
      writable: writable,
      menuOptions: [...menuOptions, option],
    );
  }
}

class LinuxV4l2MenuOption {
  const LinuxV4l2MenuOption({
    required this.value,
    required this.label,
  });

  final int value;
  final String label;
}
