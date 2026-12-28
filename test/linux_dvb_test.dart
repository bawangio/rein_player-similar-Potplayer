import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/linux_dvb.dart';

void main() {
  test('DVBv5 channel groups are parsed in file order', () {
    expect(
      LinuxDvbScanner.parseChannels(
        '# generated\n'
        '[News One]\nFREQUENCY = 506000000\n\n'
        '[Culture]\nSERVICE_ID = 2\n',
      ),
      ['News One', 'Culture'],
    );
  });

  test('empty DVBv5 channel sections are ignored', () {
    expect(
      LinuxDvbScanner.parseChannels('[  ]\n[News One]\n'),
      ['News One'],
    );
  });

  test('DVB service IDs are associated with channel sections', () {
    expect(
      LinuxDvbScanner.parseServiceIds(
        '[News One]\nSERVICE_ID = 42\n\n'
        '[Culture]\nSERVICE_ID= 65535\n'
        '[Invalid]\nSERVICE_ID = 70000\n',
      ),
      {'News One': 42, 'Culture': 65535},
    );
  });
}
