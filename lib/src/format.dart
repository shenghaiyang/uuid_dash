import 'dart:typed_data';

/// Lowercase hex digit lookup table, indexed by a nibble (0–15) to obtain
/// the corresponding character code.
const _hexDigits = '0123456789abcdef';

/// Formats [b] (16 bytes) as a hyphenated UUID string:
/// `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`.
String formatHyphenated(Uint8List b) {
  final h = _hexDigits;
  final out = Uint8List(36);
  out[0] = h.codeUnitAt(b[0] >> 4);
  out[1] = h.codeUnitAt(b[0] & 0x0f);
  out[2] = h.codeUnitAt(b[1] >> 4);
  out[3] = h.codeUnitAt(b[1] & 0x0f);
  out[4] = h.codeUnitAt(b[2] >> 4);
  out[5] = h.codeUnitAt(b[2] & 0x0f);
  out[6] = h.codeUnitAt(b[3] >> 4);
  out[7] = h.codeUnitAt(b[3] & 0x0f);
  out[8] = 0x2d; // '-'
  out[9] = h.codeUnitAt(b[4] >> 4);
  out[10] = h.codeUnitAt(b[4] & 0x0f);
  out[11] = h.codeUnitAt(b[5] >> 4);
  out[12] = h.codeUnitAt(b[5] & 0x0f);
  out[13] = 0x2d; // '-'
  out[14] = h.codeUnitAt(b[6] >> 4);
  out[15] = h.codeUnitAt(b[6] & 0x0f);
  out[16] = h.codeUnitAt(b[7] >> 4);
  out[17] = h.codeUnitAt(b[7] & 0x0f);
  out[18] = 0x2d; // '-'
  out[19] = h.codeUnitAt(b[8] >> 4);
  out[20] = h.codeUnitAt(b[8] & 0x0f);
  out[21] = h.codeUnitAt(b[9] >> 4);
  out[22] = h.codeUnitAt(b[9] & 0x0f);
  out[23] = 0x2d; // '-'
  out[24] = h.codeUnitAt(b[10] >> 4);
  out[25] = h.codeUnitAt(b[10] & 0x0f);
  out[26] = h.codeUnitAt(b[11] >> 4);
  out[27] = h.codeUnitAt(b[11] & 0x0f);
  out[28] = h.codeUnitAt(b[12] >> 4);
  out[29] = h.codeUnitAt(b[12] & 0x0f);
  out[30] = h.codeUnitAt(b[13] >> 4);
  out[31] = h.codeUnitAt(b[13] & 0x0f);
  out[32] = h.codeUnitAt(b[14] >> 4);
  out[33] = h.codeUnitAt(b[14] & 0x0f);
  out[34] = h.codeUnitAt(b[15] >> 4);
  out[35] = h.codeUnitAt(b[15] & 0x0f);
  return String.fromCharCodes(out);
}

/// Formats [b] (16 bytes) as a simple (no separators) UUID string:
/// 32 hex characters.
String formatSimple(Uint8List b) {
  final h = _hexDigits;
  final out = Uint8List(32);
  out[0] = h.codeUnitAt(b[0] >> 4);
  out[1] = h.codeUnitAt(b[0] & 0x0f);
  out[2] = h.codeUnitAt(b[1] >> 4);
  out[3] = h.codeUnitAt(b[1] & 0x0f);
  out[4] = h.codeUnitAt(b[2] >> 4);
  out[5] = h.codeUnitAt(b[2] & 0x0f);
  out[6] = h.codeUnitAt(b[3] >> 4);
  out[7] = h.codeUnitAt(b[3] & 0x0f);
  out[8] = h.codeUnitAt(b[4] >> 4);
  out[9] = h.codeUnitAt(b[4] & 0x0f);
  out[10] = h.codeUnitAt(b[5] >> 4);
  out[11] = h.codeUnitAt(b[5] & 0x0f);
  out[12] = h.codeUnitAt(b[6] >> 4);
  out[13] = h.codeUnitAt(b[6] & 0x0f);
  out[14] = h.codeUnitAt(b[7] >> 4);
  out[15] = h.codeUnitAt(b[7] & 0x0f);
  out[16] = h.codeUnitAt(b[8] >> 4);
  out[17] = h.codeUnitAt(b[8] & 0x0f);
  out[18] = h.codeUnitAt(b[9] >> 4);
  out[19] = h.codeUnitAt(b[9] & 0x0f);
  out[20] = h.codeUnitAt(b[10] >> 4);
  out[21] = h.codeUnitAt(b[10] & 0x0f);
  out[22] = h.codeUnitAt(b[11] >> 4);
  out[23] = h.codeUnitAt(b[11] & 0x0f);
  out[24] = h.codeUnitAt(b[12] >> 4);
  out[25] = h.codeUnitAt(b[12] & 0x0f);
  out[26] = h.codeUnitAt(b[13] >> 4);
  out[27] = h.codeUnitAt(b[13] & 0x0f);
  out[28] = h.codeUnitAt(b[14] >> 4);
  out[29] = h.codeUnitAt(b[14] & 0x0f);
  out[30] = h.codeUnitAt(b[15] >> 4);
  out[31] = h.codeUnitAt(b[15] & 0x0f);
  return String.fromCharCodes(out);
}
