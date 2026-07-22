import 'dart:typed_data';

import 'bytes.dart';
import 'equality.dart';
import 'format.dart';
import 'layout.dart';
import 'parser.dart';
import 'rng.dart';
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
    return Uuid._(copyToNewBytes16(bytes));
  }

  /// Same as [fromBytes], but returns `null` when length is not 16.
  static Uuid? tryFromBytes(Uint8List bytes) {
    if (bytes.length != 16) return null;
    return Uuid._(copyToNewBytes16(bytes));
  }

  // ---------------------------------------------------------------------------
  // Generation
  // ---------------------------------------------------------------------------

  /// Generates a v4 (random) UUID.
  static Uuid newV4() {
    final b = randomBytes16();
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
    final b = randomBytes16();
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
    final b = copyToNewBytes16(bytes);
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
    final b = tryParseToUuidBytes(input);
    return b == null ? null : Uuid._(b);
  }

  // ---------------------------------------------------------------------------
  // Properties
  // ---------------------------------------------------------------------------

  /// A copy of the 16 bytes.
  Uint8List get bytes => copyToNewBytes16(_bytes);

  /// The version (from the high 4 bits of byte 6).
  Version get version => Version.fromNibble(_bytes[6] >> 4);

  /// The variant high bits; RFC 4122 is `0b10` (i.e. 2).
  int get variant => _bytes[8] >> 6;

  /// Hyphenated form: `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`
  String get hyphenated => formatHyphenated(_bytes);

  /// Simple form: 32 hex characters, no separators.
  String get simple => formatSimple(_bytes);

  /// Braced form: `{xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx}`
  String get braced => '{$hyphenated}';

  /// URN form: `urn:uuid:xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`
  String get urn => 'urn:uuid:$hyphenated';

  @override
  String toString() => hyphenated;

  @override
  int get hashCode => hashBytes16(_bytes);

  @override
  bool operator ==(Object other) =>
      other is Uuid && bytesEqual16(_bytes, other._bytes);

  @override
  int compareTo(Uuid other) => compareBytes16(_bytes, other._bytes);
}
