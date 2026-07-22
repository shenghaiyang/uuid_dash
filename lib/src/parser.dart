import 'dart:typed_data';

/// Converts a hex character code to its numeric value; returns -1 if invalid.
int hexDigitValue(int c) {
  if (c >= 0x30 && c <= 0x39) return c - 0x30;
  if (c >= 0x41 && c <= 0x46) return c - 0x41 + 10;
  if (c >= 0x61 && c <= 0x66) return c - 0x61 + 10;
  return -1;
}

/// Decodes the two hex chars at [s.codeUnitAt(ci)] and [s.codeUnitAt(ci + 1)]
/// into a byte and stores it at [b[bi]]. Returns `false` if either char is not
/// a hex digit.
bool tryPutHexPair(String s, int ci, Uint8List b, int bi) {
  final hi = hexDigitValue(s.codeUnitAt(ci));
  final lo = hexDigitValue(s.codeUnitAt(ci + 1));
  if (hi < 0 || lo < 0) return false;
  b[bi] = (hi << 4) | lo;
  return true;
}

/// Parses any UUID-format string into 16 bytes; returns `null` on invalid
/// input. Accepts simple (32 hex), hyphenated (36), braced `{...}` (38), and
/// URN `urn:uuid:...` (45) forms. Hex digits are case-insensitive; the URN
/// prefix may be all-lowercase or all-uppercase.
Uint8List? tryParseToUuidBytes(String input) {
  switch (input.length) {
    case 32: // simple: 32 hex chars, no hyphens
      return _parseSimple(input);
    case 36: // hyphenated: 8-4-4-4-12
      return _parseHyphenated(input, 0);
    case 38: // braced: {<36-char hyphenated>}
      if (input.codeUnitAt(0) == 0x7b && input.codeUnitAt(37) == 0x7d) {
        return _parseHyphenated(input, 1);
      }
      return null;
    case 45: // URN: urn:uuid:<36-char hyphenated>
      if (_isUrnPrefix(input, 0)) {
        return _parseHyphenated(input, 9);
      }
      return null;
    default:
      return null;
  }
}

/// Returns `true` if [input] starts with `urn:uuid:` or `URN:UUID:` at
/// [offset] (case-sensitive: only all-lowercase or all-uppercase accepted).
bool _isUrnPrefix(String input, int offset) {
  const lower = 'urn:uuid:';
  const upper = 'URN:UUID:';
  var isLower = true;
  var isUpper = true;
  for (var i = 0; i < 9; i++) {
    final c = input.codeUnitAt(offset + i);
    if (c != lower.codeUnitAt(i)) isLower = false;
    if (c != upper.codeUnitAt(i)) isUpper = false;
    if (!isLower && !isUpper) return false;
  }
  return true;
}

/// Parses 32 hex characters in [input] into 16 bytes.
/// Returns `null` if any character is not a hex digit.
Uint8List? _parseSimple(String input) {
  final b = Uint8List(16);
  if (!tryPutHexPair(input, 0, b, 0)) return null;
  if (!tryPutHexPair(input, 2, b, 1)) return null;
  if (!tryPutHexPair(input, 4, b, 2)) return null;
  if (!tryPutHexPair(input, 6, b, 3)) return null;
  if (!tryPutHexPair(input, 8, b, 4)) return null;
  if (!tryPutHexPair(input, 10, b, 5)) return null;
  if (!tryPutHexPair(input, 12, b, 6)) return null;
  if (!tryPutHexPair(input, 14, b, 7)) return null;
  if (!tryPutHexPair(input, 16, b, 8)) return null;
  if (!tryPutHexPair(input, 18, b, 9)) return null;
  if (!tryPutHexPair(input, 20, b, 10)) return null;
  if (!tryPutHexPair(input, 22, b, 11)) return null;
  if (!tryPutHexPair(input, 24, b, 12)) return null;
  if (!tryPutHexPair(input, 26, b, 13)) return null;
  if (!tryPutHexPair(input, 28, b, 14)) return null;
  if (!tryPutHexPair(input, 30, b, 15)) return null;
  return b;
}

/// Parses a hyphenated UUID (36 chars) starting at [start] in [input] into 16
/// bytes. Hyphens must be at relative positions 8, 13, 18, 23. Returns `null`
/// if a hyphen is missing or any non-hyphen character is not a hex digit.
Uint8List? _parseHyphenated(String input, int start) {
  if (input.codeUnitAt(start + 8) != 0x2d ||
      input.codeUnitAt(start + 13) != 0x2d ||
      input.codeUnitAt(start + 18) != 0x2d ||
      input.codeUnitAt(start + 23) != 0x2d) {
    return null;
  }
  final b = Uint8List(16);
  // segment 1: 8 hex chars at start+0..start+7 -> bytes 0..3
  if (!tryPutHexPair(input, start + 0, b, 0)) return null;
  if (!tryPutHexPair(input, start + 2, b, 1)) return null;
  if (!tryPutHexPair(input, start + 4, b, 2)) return null;
  if (!tryPutHexPair(input, start + 6, b, 3)) return null;
  // hyphen at start+8
  // segment 2: 4 hex chars at start+9..start+12 -> bytes 4..5
  if (!tryPutHexPair(input, start + 9, b, 4)) return null;
  if (!tryPutHexPair(input, start + 11, b, 5)) return null;
  // hyphen at start+13
  // segment 3: 4 hex chars at start+14..start+17 -> bytes 6..7
  if (!tryPutHexPair(input, start + 14, b, 6)) return null;
  if (!tryPutHexPair(input, start + 16, b, 7)) return null;
  // hyphen at start+18
  // segment 4: 4 hex chars at start+19..start+22 -> bytes 8..9
  if (!tryPutHexPair(input, start + 19, b, 8)) return null;
  if (!tryPutHexPair(input, start + 21, b, 9)) return null;
  // hyphen at start+23
  // segment 5: 12 hex chars at start+24..start+35 -> bytes 10..15
  if (!tryPutHexPair(input, start + 24, b, 10)) return null;
  if (!tryPutHexPair(input, start + 26, b, 11)) return null;
  if (!tryPutHexPair(input, start + 28, b, 12)) return null;
  if (!tryPutHexPair(input, start + 30, b, 13)) return null;
  if (!tryPutHexPair(input, start + 32, b, 14)) return null;
  if (!tryPutHexPair(input, start + 34, b, 15)) return null;
  return b;
}
