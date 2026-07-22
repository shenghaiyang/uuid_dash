import 'dart:typed_data';

/// The segment style of a UUID hex string.
enum HexStyle { none, hyphen }

/// Converts a hex character code to its numeric value; returns -1 if invalid.
int hexDigitValue(int c) {
  if (c >= 0x30 && c <= 0x39) return c - 0x30;
  if (c >= 0x41 && c <= 0x46) return c - 0x41 + 10;
  if (c >= 0x61 && c <= 0x66) return c - 0x61 + 10;
  return -1;
}

/// Strips hyphens, braces, and the URN prefix, returning a lowercase 32-char
/// hex string; returns `null` if any character is invalid.
String? normalizeHex(String input) {
  var s = input;
  if (s.startsWith('urn:uuid:')) {
    s = s.substring(9);
  } else if (s.startsWith('URN:UUID:')) {
    s = s.substring(9);
  }
  if (s.startsWith('{') && s.endsWith('}')) {
    s = s.substring(1, s.length - 1);
  }
  final sb = StringBuffer();
  for (final c in s.codeUnits) {
    if (c == 0x2D /* - */ ) continue; // skip hyphen
    if (hexDigitValue(c) < 0) return null;
    sb.writeCharCode(c);
  }
  return sb.toString().toLowerCase();
}

/// Encodes [bytes] in `[offset, offset+length)` as a hex string.
String hexEncode(Uint8List b, int offset, int length) {
  const digits = '0123456789abcdef';
  final buf = StringBuffer();
  for (var i = 0; i < length; i++) {
    final v = b[offset + i];
    buf
      ..write(digits[v >> 4])
      ..write(digits[v & 0x0F]);
  }
  return buf.toString();
}

/// Formats [bytes] as a UUID string.
/// When [braces] is true, wraps the result in braces; [style] selects the
/// separator.
String formatUuid(Uint8List bytes, bool braces, HexStyle style) {
  final p0 = hexEncode(bytes, 0, 4);
  final p1 = hexEncode(bytes, 4, 2);
  final p2 = hexEncode(bytes, 6, 2);
  final p3 = hexEncode(bytes, 8, 2);
  final p4 = hexEncode(bytes, 10, 6);
  final sep = style == HexStyle.hyphen ? '-' : '';
  final core = '$p0$sep$p1$sep$p2$sep$p3$sep$p4';
  return braces ? '{$core}' : core;
}
