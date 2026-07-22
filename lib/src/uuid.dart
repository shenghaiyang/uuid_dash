import 'dart:typed_data';

import 'encoding.dart';
import 'generating.dart';
import 'version.dart';

/// A 128-bit UUID.
///
/// Internally backed by a 16-byte [Uint8List]. Immutable: the constructor
/// copies its input, and the [bytes] getter returns a copy.
class Uuid implements Comparable<Uuid> {
  final Uint8List _bytes;

  Uuid._(this._bytes);

  /// Constructs from 16 bytes. `bytes` is copied; length must be 16.
  /// Does not validate version/variant bits — for already-valid internal data.
  factory Uuid.fromBytes(Uint8List bytes) {
    if (bytes.length != 16) {
      throw ArgumentError('UUID requires 16 bytes, got ${bytes.length}');
    }
    return Uuid._(Uint8List.fromList(bytes));
  }

  /// Same as [fromBytes], but returns `null` when length is not 16.
  static Uuid? tryFromBytes(Uint8List bytes) {
    if (bytes.length != 16) return null;
    return Uuid._(Uint8List.fromList(bytes));
  }

  // ---------------------------------------------------------------------------
  // Generation
  // ---------------------------------------------------------------------------

  /// Generates a v4 (random) UUID.
  static Uuid newV4() {
    final b = secureBytes(16);
    setVersion(b, 4);
    setVariant(b);
    return Uuid._(b);
  }

  /// Generates a v7 (Unix millisecond timestamp + random) UUID with the
  /// current time.
  static Uuid nowV7() => newV7(DateTime.now());

  /// Generates a v7 (Unix millisecond timestamp + random) UUID.
  ///
  /// The millisecond part of [time] is used as the epoch timestamp, which must
  /// be in `0 ~ 2^48-1`; out of range throws [ArgumentError]. Use [nowV7] for
  /// the current time.
  static Uuid newV7(DateTime time) {
    final ms = time.millisecondsSinceEpoch;
    if (ms < 0 || ms > 0xFFFFFFFFFFFF) {
      throw ArgumentError(
          'v7 timestamp must fit in 48 bits (0 ~ 2^48-1), got $ms');
    }
    final b = secureBytes(16);
    writeTimestampV7(b, ms);
    setVersion(b, 7);
    setVariant(b);
    return Uuid._(b);
  }

  /// Generates a v8 (custom) UUID.
  ///
  /// The user supplies 16 bytes; the version bits are forced to 8 and the
  /// variant bits to RFC 4122. The high 4 bits of byte 6 and the high 2 bits
  /// of byte 8 are overwritten.
  static Uuid newV8(Uint8List bytes) {
    if (bytes.length != 16) {
      throw ArgumentError('v8 requires 16 bytes, got ${bytes.length}');
    }
    final b = Uint8List.fromList(bytes);
    setVersion(b, 8);
    setVariant(b);
    return Uuid._(b);
  }

  // ---------------------------------------------------------------------------
  // Parsing
  // ---------------------------------------------------------------------------

  /// Parses a UUID string. Supports the following formats:
  /// - Simple: `550e8400e29b41d4a716446655440000`
  /// - Hyphenated: `550e8400-e29b-41d4-a716-446655440000`
  /// - Braced: `{550e8400-e29b-41d4-a716-446655440000}`
  /// - URN: `urn:uuid:550e8400-e29b-41d4-a716-446655440000`
  ///
  /// Throws [FormatException] on invalid input.
  static Uuid parse(String input) {
    final r = tryParse(input);
    if (r == null) {
      throw FormatException('Invalid UUID string: $input');
    }
    return r;
  }

  /// Same as [parse], but returns `null` on failure.
  static Uuid? tryParse(String input) {
    final stripped = normalizeHex(input);
    if (stripped == null || stripped.length != 32) return null;
    final b = Uint8List(16);
    for (var i = 0; i < 16; i++) {
      final hi = hexDigitValue(stripped.codeUnitAt(i * 2));
      final lo = hexDigitValue(stripped.codeUnitAt(i * 2 + 1));
      if (hi < 0 || lo < 0) return null;
      b[i] = (hi << 4) | lo;
    }
    return Uuid._(b);
  }

  // ---------------------------------------------------------------------------
  // Properties
  // ---------------------------------------------------------------------------

  /// A copy of the 16 bytes.
  Uint8List get bytes => Uint8List.fromList(_bytes);

  /// The version (from the high 4 bits of byte 6).
  Version get version => Version.fromNibble(_bytes[6] >> 4);

  /// The variant high bits; RFC 4122 is `0b10` (i.e. 2).
  int get variant => _bytes[8] >> 6;

  /// Hyphenated form: `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`
  String get hyphenated => formatUuid(_bytes, false, HexStyle.hyphen);

  /// Simple form: 32 hex characters, no separators.
  String get simple => formatUuid(_bytes, false, HexStyle.none);

  /// Braced form: `{xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx}`
  String get braced => formatUuid(_bytes, true, HexStyle.hyphen);

  /// URN form: `urn:uuid:xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`
  String get urn => 'urn:uuid:$hyphenated';

  @override
  String toString() => hyphenated;

  @override
  int get hashCode => Object.hashAll(_bytes);

  @override
  bool operator ==(Object other) =>
      other is Uuid &&
      // Length is always 16; compare byte by byte.
      _bytes[0] == other._bytes[0] &&
      _bytes[1] == other._bytes[1] &&
      _bytes[2] == other._bytes[2] &&
      _bytes[3] == other._bytes[3] &&
      _bytes[4] == other._bytes[4] &&
      _bytes[5] == other._bytes[5] &&
      _bytes[6] == other._bytes[6] &&
      _bytes[7] == other._bytes[7] &&
      _bytes[8] == other._bytes[8] &&
      _bytes[9] == other._bytes[9] &&
      _bytes[10] == other._bytes[10] &&
      _bytes[11] == other._bytes[11] &&
      _bytes[12] == other._bytes[12] &&
      _bytes[13] == other._bytes[13] &&
      _bytes[14] == other._bytes[14] &&
      _bytes[15] == other._bytes[15];

  @override
  int compareTo(Uuid other) {
    for (var i = 0; i < 16; i++) {
      final d = _bytes[i] - other._bytes[i];
      if (d != 0) return d < 0 ? -1 : 1;
    }
    return 0;
  }
}
