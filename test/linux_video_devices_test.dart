import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/linux_video_devices.dart';

void main() {
  test('V4L2 discrete video sizes and frame rates are parsed', () {
    final modes = LinuxV4l2VideoMode.parseModes(
      "ioctl: VIDIOC_ENUM_FMT\n"
      "  [0]: 'MJPG' (Motion-JPEG, compressed)\n"
      '    Size: Discrete 1280x720\n'
      '      Interval: Discrete 0.033s (30.000 fps)\n'
      '      Interval: Discrete 0.040s (25.000 fps)\n'
      '    Size: Stepwise 320x240 - 1920x1080 with step 16/8\n'
      "  [1]: 'YUYV' (YUYV 4:2:2)\n"
      '    Size: Discrete 640x480\n'
      '      Interval: Discrete 0.033s (30.000 fps)',
    );

    expect(modes, hasLength(3));
    expect(
      modes.map(
        (mode) => (
          mode.pixelFormat,
          mode.width,
          mode.height,
          mode.framesPerSecond,
        ),
      ),
      [
        ('MJPG', 1280, 720, 30.0),
        ('MJPG', 1280, 720, 25.0),
        ('YUYV', 640, 480, 30.0),
      ],
    );
  });

  test('V4L2 mode without a discrete frame rate remains selectable', () {
    final modes = LinuxV4l2VideoMode.parseModes(
      "  [0]: 'RGB3' (24-bit RGB 8-8-8)\n"
      '    Size: Discrete 640x480\n'
      '      Interval: Stepwise 0.033s - 0.100s with step 0.001s',
    );

    expect(modes, hasLength(1));
    expect(modes.single.pixelFormat, 'RGB3');
    expect(modes.single.framesPerSecond, isNull);
    expect(modes.single.isValid, isTrue);
  });

  test('V4L2 modes reject invalid format and frame-rate values', () {
    expect(
      const LinuxV4l2VideoMode(
        pixelFormat: 'TOO-LONG',
        width: 640,
        height: 480,
      ).isValid,
      isFalse,
    );
    expect(
      const LinuxV4l2VideoMode(
        pixelFormat: 'YUYV',
        width: 640,
        height: 480,
        framesPerSecond: double.infinity,
      ).isValid,
      isFalse,
    );
  });

  test('V4L2 integer controls are parsed with their range and value', () {
    final parsedControl = LinuxV4l2Control.tryParse(
      'brightness 0x00980900 (int) : min=0 max=255 step=1 '
      'default=128 value=96',
    );

    expect(parsedControl, isNotNull);
    final control = parsedControl!;
    expect(control.name, 'brightness');
    expect(control.minimum, 0);
    expect(control.maximum, 255);
    expect(control.step, 1);
    expect(control.value, 96);
    expect(control.isAdjustableInteger, isTrue);
  });

  test('V4L2 boolean controls are parsed for switch settings', () {
    final control = LinuxV4l2Control.tryParse(
      'focus_auto 0x009a090c (bool) : default=1 value=1',
    );

    expect(control, isNotNull);
    expect(control!.minimum, 0);
    expect(control.maximum, 1);
    expect(control.value, 1);
    expect(control.isBooleanSwitch, isTrue);
    expect(control.acceptsValue(0), isTrue);
    expect(control.acceptsValue(2), isFalse);
  });

  test('V4L2 controls with invalid numeric ranges are ignored', () {
    expect(
      LinuxV4l2Control.tryParse(
        'brightness 0x00980900 (int) : min=10 max=0 step=0 value=2',
      ),
      isNull,
    );
  });

  test('V4L2 menu controls include labeled options and validate selections',
      () {
    final controls = LinuxV4l2Control.parseControls(
      'brightness 0x00980900 (int) : min=0 max=255 step=1 '
      'default=128 value=96\n'
      'power_line_frequency 0x00980918 (menu) : min=0 max=2 step=1 '
      'default=2 value=2\n'
      '  0: Disabled\n'
      '  2: 60 Hz\n'
      'exposure_time 0x009a0902 (intmenu) : min=1 max=3 step=1 '
      'default=1 value=2\n'
      '  1: Short\n'
      '  2: Medium\n'
      '  3: Long',
    );

    expect(controls, hasLength(3));
    expect(controls[0].isAdjustableInteger, isTrue);
    expect(controls[1].isSelectableMenu, isTrue);
    expect(
      controls[1]
          .menuOptions
          .map((option) => (option.value, option.label))
          .toList(),
      [(0, 'Disabled'), (2, '60 Hz')],
    );
    expect(controls[1].acceptsValue(2), isTrue);
    expect(controls[1].acceptsValue(1), isFalse);
    expect(controls[1].acceptsValue(3), isFalse);
    expect(controls[2].isSelectableMenu, isTrue);
    expect(controls[2].acceptsValue(2), isTrue);
  });
}
