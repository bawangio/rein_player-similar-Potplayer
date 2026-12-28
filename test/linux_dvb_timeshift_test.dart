import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/linux_dvb_timeshift.dart';

void main() {
  test('DVB EIT current-event section yields title and UTC timing', () {
    final parser = LinuxDvbEitParser();
    final events = parser.add(_eitTransportPacket());

    expect(events, hasLength(1));
    expect(events.single.serviceId, 0x1234);
    expect(events.single.eventId, 7);
    expect(events.single.title, 'Morning news');
    expect(events.single.description, 'Headlines');
    expect(events.single.language, 'eng');
    expect(events.single.startsAt, DateTime.utc(2026, 12, 28, 12, 34, 56));
    expect(events.single.duration, const Duration(hours: 1, minutes: 30));
    expect(parser.eventsForService(0x1234), events);
  });

  test('DVB text selectors decode common UTF and Western encodings', () {
    final parser = LinuxDvbEitParser();
    final events = parser.add(
      _eitTransportPacket(
        encodedTitle: [0xc2, 0x65],
      ),
    );
    expect(events.single.title, 'e\u0301');

    final utf8Events = LinuxDvbEitParser().add(
      _eitTransportPacket(
        encodedTitle: [0x15, ...utf8.encode('mañana')],
      ),
    );
    expect(utf8Events.single.title, 'mañana');

    final latinEvents = LinuxDvbEitParser().add(
      _eitTransportPacket(encodedTitle: [0x0b, 0xa4]),
    );
    expect(latinEvents.single.title, '€');

    final iso88591Events = LinuxDvbEitParser().add(
      _eitTransportPacket(encodedTitle: [0x10, 0x00, 0x01, 0xe9]),
    );
    expect(iso88591Events.single.title, 'é');

    final utf16Events = LinuxDvbEitParser().add(
      _eitTransportPacket(encodedTitle: [0x11, 0x00, 0xe9]),
    );
    expect(utf16Events.single.title, 'é');
  });

  test('unsupported DVB character tables are visibly marked', () {
    final events = LinuxDvbEitParser().add(
      _eitTransportPacket(encodedTitle: [0x01, 0xd0]),
    );

    expect(events.single.title, '\uFFFD');
  });

  test('DVB EIT packet sections can span input chunks', () {
    final parser = LinuxDvbEitParser();
    final packet = _eitTransportPacket();

    expect(parser.add(packet.sublist(0, 70)), isEmpty);
    expect(parser.add(packet.sublist(70)), hasLength(1));
  });

  test('DVB extended-event descriptors are ordered and merged by language', () {
    final parser = LinuxDvbEitParser();
    final events = parser.add(
      _eitTransportPacket(
        additionalDescriptors: [
          _extendedEventDescriptor(
            number: 1,
            lastNumber: 1,
            text: 'Continued details',
          ),
          _extendedEventDescriptor(
            number: 0,
            lastNumber: 1,
            items: [const MapEntry('Host', 'Ada')],
            text: 'An extended summary',
          ),
          _extendedEventDescriptor(
            number: 0,
            lastNumber: 0,
            language: 'ind',
            text: 'Deskripsi bahasa Indonesia',
          ),
        ],
      ),
    );

    expect(events.single.description,
        'Headlines\nHost: Ada\nAn extended summary\nContinued details');
  });

  test('DVB content and parental-rating descriptors are exposed in EPG events',
      () {
    final parser = LinuxDvbEitParser();
    final descriptors = [
      [0x54, 4, 0x14, 0x00, 0x42, 0x00],
      [0x55, 8, 0x47, 0x42, 0x52, 0x0f, 0x55, 0x53, 0x41, 0x00],
    ];

    final events = parser.add(
      _eitTransportPacket(additionalDescriptors: descriptors),
    );

    expect(events.single.contentDescriptorCodes, [0x14, 0x42]);
    expect(events.single.parentalRatings, ['GBR:18+', 'USA:unrated']);
    expect(
      parser.add(_eitTransportPacket(additionalDescriptors: descriptors)),
      isEmpty,
    );
  });

  test('malformed EIT content and rating descriptors are ignored', () {
    final events = LinuxDvbEitParser().add(
      _eitTransportPacket(
        additionalDescriptors: [
          [0x54, 3, 0x14, 0x00, 0x42],
          [0x55, 3, 0x47, 0x42, 0x52],
        ],
      ),
    );

    expect(events.single.contentDescriptorCodes, isEmpty);
    expect(events.single.parentalRatings, isEmpty);
  });

  test('malformed extended-event descriptors leave short-event data intact',
      () {
    final events = LinuxDvbEitParser().add(
      _eitTransportPacket(
        additionalDescriptors: [
          [0x4e, 4, 0x00, 0x65, 0x6e, 0x67],
        ],
      ),
    );

    expect(events.single.title, 'Morning news');
    expect(events.single.description, 'Headlines');
  });

  test('non-EIT sections are ignored', () {
    final packet = _eitTransportPacket()..[5] = 0x00;
    _writePacketCrc(packet);
    expect(LinuxDvbEitParser().add(packet), isEmpty);
  });

  test('sections with an invalid MPEG transport CRC are ignored', () {
    final packet = _eitTransportPacket()..[packetCrcOffset] ^= 1;
    expect(LinuxDvbEitParser().add(packet), isEmpty);
  });
}

const packetCrcOffset =
    5 + 14 + 12 + 2 + 3 + 1 + 'Morning news'.length + 1 + 'Headlines'.length;

Uint8List _eitTransportPacket({
  List<int>? encodedTitle,
  List<List<int>> additionalDescriptors = const [],
}) {
  const title = 'Morning news';
  const description = 'Headlines';
  final titleBytes = encodedTitle ?? title.codeUnits;
  final descriptorBody = <int>[
    0x65,
    0x6e,
    0x67,
    titleBytes.length,
    ...titleBytes,
    description.length,
    ...description.codeUnits,
  ];
  final descriptor = [0x4d, descriptorBody.length, ...descriptorBody];
  final descriptors = [descriptor, ...additionalDescriptors].expand((e) => e);
  final event = <int>[
    0x00,
    0x07,
    ..._mjdDate(DateTime.utc(2026, 12, 28)),
    0x12,
    0x34,
    0x56,
    0x01,
    0x30,
    0x00,
    0xf0 | ((descriptors.length >> 8) & 0x0f),
    descriptors.length & 0xff,
    ...descriptors,
  ];
  final section = <int>[
    0x4e,
    0,
    0,
    0x12,
    0x34,
    0xc1,
    0,
    0,
    0,
    1,
    0,
    1,
    0,
    0x50,
    ...event,
    0,
    0,
    0,
    0,
  ];
  final sectionLength = section.length - 3;
  section[1] = 0xb0 | ((sectionLength >> 8) & 0x0f);
  section[2] = sectionLength & 0xff;
  final crc = _mpeg2Crc(section.sublist(0, section.length - 4));
  section[section.length - 4] = (crc >> 24) & 0xff;
  section[section.length - 3] = (crc >> 16) & 0xff;
  section[section.length - 2] = (crc >> 8) & 0xff;
  section[section.length - 1] = crc & 0xff;

  final packet = Uint8List(LinuxDvbEitParser.packetSize)
    ..fillRange(0, LinuxDvbEitParser.packetSize, 0xff);
  packet[0] = 0x47;
  packet[1] = 0x40;
  packet[2] = LinuxDvbEitParser.eitPid;
  packet[3] = 0x10;
  packet[4] = 0;
  packet.setRange(5, 5 + section.length, section);
  return packet;
}

List<int> _extendedEventDescriptor({
  required int number,
  required int lastNumber,
  String language = 'eng',
  List<MapEntry<String, String>> items = const [],
  required String text,
}) {
  final itemData = <int>[];
  for (final item in items) {
    final description = item.key.codeUnits;
    final value = item.value.codeUnits;
    itemData
      ..add(description.length)
      ..addAll(description)
      ..add(value.length)
      ..addAll(value);
  }
  final textBytes = text.codeUnits;
  final body = [
    (number << 4) | lastNumber,
    ...language.codeUnits,
    itemData.length,
    ...itemData,
    textBytes.length,
    ...textBytes,
  ];
  return [0x4e, body.length, ...body];
}

List<int> _mjdDate(DateTime date) {
  final mjd = date.difference(DateTime.utc(1858, 11, 17)).inDays;
  return [(mjd >> 8) & 0xff, mjd & 0xff];
}

void _writePacketCrc(Uint8List packet) {
  final sectionLength = ((packet[6] & 0x0f) << 8) | packet[7];
  final sectionEnd = 5 + sectionLength + 3;
  final crc = _mpeg2Crc(packet.sublist(5, sectionEnd - 4));
  packet[sectionEnd - 4] = (crc >> 24) & 0xff;
  packet[sectionEnd - 3] = (crc >> 16) & 0xff;
  packet[sectionEnd - 2] = (crc >> 8) & 0xff;
  packet[sectionEnd - 1] = crc & 0xff;
}

int _mpeg2Crc(List<int> bytes) {
  var crc = 0xffffffff;
  for (final byte in bytes) {
    crc ^= byte << 24;
    for (var bit = 0; bit < 8; bit++) {
      crc = (crc & 0x80000000) != 0
          ? ((crc << 1) ^ 0x04c11db7) & 0xffffffff
          : (crc << 1) & 0xffffffff;
    }
  }
  return crc;
}
