import 'package:test/test.dart';
import 'package:uuid_dash/uuid_dash.dart';

void main() {
  group('v4', () {
    test('version and variant bits are correct', () {
      final u = Uuid.newV4();
      expect(u.version, Version.v4);
      expect(u.variant, 2); // 0b10
      expect(u.bytes[6] >> 4, 4);
      expect(u.bytes[8] >> 6, 2);
    });

    test('length is 16', () {
      expect(Uuid.newV4().bytes.length, 16);
    });

    test('two generations are almost surely different', () {
      expect(Uuid.newV4(), isNot(equals(Uuid.newV4())));
    });
  });

  group('v7', () {
    test('first 48 bits are the timestamp', () {
      final ms = 0x123456789ABC;
      final u = Uuid.newV7(DateTime.fromMillisecondsSinceEpoch(ms));
      final b = u.bytes;
      final got = (b[0] << 40) |
          (b[1] << 32) |
          (b[2] << 24) |
          (b[3] << 16) |
          (b[4] << 8) |
          b[5];
      expect(got, ms);
      expect(u.version, Version.v7);
      expect(u.variant, 2);
    });

    test('zero timestamp', () {
      final u = Uuid.newV7(DateTime.fromMillisecondsSinceEpoch(0));
      for (var i = 0; i < 6; i++) {
        expect(u.bytes[i], 0);
      }
    });

    test('max 48-bit timestamp is valid', () {
      final u = Uuid.newV7(DateTime.fromMillisecondsSinceEpoch(0xFFFFFFFFFFFF));
      expect(u.version, Version.v7);
    });

    test('out-of-range timestamp throws', () {
      expect(() => Uuid.newV7(DateTime.fromMillisecondsSinceEpoch(-1)),
          throwsArgumentError);
      expect(
          () =>
              Uuid.newV7(DateTime.fromMillisecondsSinceEpoch(0x1000000000000)),
          throwsArgumentError);
    });

    test('nowV7 generates v7 with the current time', () {
      final before = DateTime.now().millisecondsSinceEpoch;
      final u = Uuid.nowV7();
      final after = DateTime.now().millisecondsSinceEpoch;
      final ts = (u.bytes[0] << 40) |
          (u.bytes[1] << 32) |
          (u.bytes[2] << 24) |
          (u.bytes[3] << 16) |
          (u.bytes[4] << 8) |
          u.bytes[5];
      expect(u.version, Version.v7);
      expect(u.variant, 2);
      expect(ts >= before && ts <= after, isTrue);
    });

    test('monotonicity: a later timestamp sorts after an earlier one', () {
      final a = Uuid.newV7(DateTime.fromMillisecondsSinceEpoch(1700000000000));
      final b = Uuid.newV7(DateTime.fromMillisecondsSinceEpoch(1700000000001));
      expect(b.compareTo(a), greaterThan(0));
    });
  });

  group('v8', () {
    test('version and variant are forced', () {
      final input = Uint8List.fromList(List.filled(16, 0xFF));
      final u = Uuid.newV8(input);
      expect(u.version, Version.v8);
      expect(u.variant, 2);
      // input is copied, not mutated
      expect(input[6], 0xFF);
      expect(input[8], 0xFF);
    });

    test('length validation', () {
      expect(() => Uuid.newV8(Uint8List(15)), throwsArgumentError);
    });
  });

  group('parsing', () {
    final canonical = '550e8400-e29b-41d4-a716-446655440000';
    final simple = '550e8400e29b41d4a716446655440000';
    final braced = '{550e8400-e29b-41d4-a716-446655440000}';
    final urn = 'urn:uuid:550e8400-e29b-41d4-a716-446655440000';
    final urnUpper = 'URN:UUID:550e8400-e29b-41d4-a716-446655440000';
    final upper = '550E8400-E29B-41D4-A716-446655440000';

    test('all formats parse equivalently', () {
      final a = Uuid.parse(canonical);
      expect(Uuid.parse(simple), equals(a));
      expect(Uuid.parse(braced), equals(a));
      expect(Uuid.parse(urn), equals(a));
      expect(Uuid.parse(urnUpper), equals(a));
      expect(Uuid.parse(upper), equals(a));
    });

    test('round-trip is consistent', () {
      final u = Uuid.newV4();
      expect(Uuid.parse(u.hyphenated), equals(u));
      expect(Uuid.parse(u.simple), equals(u));
      expect(Uuid.parse(u.braced), equals(u));
      expect(Uuid.parse(u.urn), equals(u));
    });

    test('encode(parse(s)) yields the canonical hyphenated form', () {
      for (final s in [canonical, simple, braced, urn, urnUpper, upper]) {
        expect(Uuid.parse(s).hyphenated, canonical);
      }
    });

    test('tryParse returns null for invalid input', () {
      expect(Uuid.tryParse('zzzz'), isNull);
      expect(Uuid.tryParse('550e8400-e29b-41d4-a716-44665544'), isNull);
      expect(Uuid.tryParse(''), isNull);
      expect(Uuid.tryParse('g50e8400e29b41d4a716446655440000'), isNull);
    });

    test('parse throws FormatException on invalid input', () {
      expect(() => Uuid.parse('not-a-uuid'), throwsFormatException);
    });

    test('parsed version is correct', () {
      // canonical is v4
      expect(Uuid.parse(canonical).version, Version.v4);
      final v7 = Uuid.nowV7();
      expect(Uuid.parse(v7.hyphenated).version, Version.v7);
    });
  });

  group('encoding', () {
    final u = Uuid.parse('550e8400-e29b-41d4-a716-446655440000');

    test('hyphenated', () {
      expect(u.hyphenated, '550e8400-e29b-41d4-a716-446655440000');
    });

    test('simple', () {
      expect(u.simple, '550e8400e29b41d4a716446655440000');
    });

    test('braced', () {
      expect(u.braced, '{550e8400-e29b-41d4-a716-446655440000}');
    });

    test('urn', () {
      expect(u.urn, 'urn:uuid:550e8400-e29b-41d4-a716-446655440000');
    });

    test('toString == hyphenated', () {
      expect(u.toString(), u.hyphenated);
    });
  });

  group('bytes and immutability', () {
    test('fromBytes copies the input', () {
      final input = Uint8List.fromList(List.generate(16, (i) => i));
      final u = Uuid.fromBytes(input);
      input[0] = 255;
      expect(u.bytes[0], 0);
    });

    test('bytes getter returns a copy', () {
      final u = Uuid.newV4();
      final b = u.bytes;
      b[0] = 255;
      expect(u.bytes[0], isNot(255));
    });

    test('fromBytes length validation', () {
      expect(() => Uuid.fromBytes(Uint8List(17)), throwsArgumentError);
    });

    test('tryFromBytes returns Uuid for valid, null for invalid', () {
      final ok =
          Uuid.tryFromBytes(Uint8List.fromList(List.generate(16, (i) => i)));
      expect(ok, isNotNull);
      expect(ok!.bytes[15], 15);
      expect(Uuid.tryFromBytes(Uint8List(17)), isNull);
      expect(Uuid.tryFromBytes(Uint8List(15)), isNull);
    });
  });

  group('equality and ordering', () {
    test('equality and hashCode', () {
      final a = Uuid.parse('550e8400-e29b-41d4-a716-446655440000');
      final b = Uuid.parse('550e8400e29b41d4a716446655440000');
      expect(a == b, isTrue);
      expect(a.hashCode, b.hashCode);
    });

    test('ordering is byte-lexicographic', () {
      final small = Uuid.fromBytes(Uint8List(16));
      final big = Uuid.fromBytes(Uint8List.fromList(List.filled(16, 255)));
      expect(small.compareTo(big), lessThan(0));
      expect(big.compareTo(small), greaterThan(0));
      expect(small.compareTo(small), 0);
    });
  });
}
