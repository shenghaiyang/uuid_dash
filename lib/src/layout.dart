import 'dart:typed_data';

/// Sets the high 4 bits of byte 6 to [version].
void setVersion(Uint8List b, int version) {
  b[6] = (b[6] & 0x0F) | (version << 4);
}

/// Sets the high 2 bits of byte 8 to the RFC 4122 variant (`0b10`).
void setVariant(Uint8List b) {
  b[8] = (b[8] & 0x3F) | 0x80;
}

/// Writes the 48-bit millisecond timestamp into the first 6 bytes of [b]
/// (big-endian).
void writeTimestampV7(Uint8List b, int ms) {
  b[0] = (ms >> 40) & 0xFF;
  b[1] = (ms >> 32) & 0xFF;
  b[2] = (ms >> 24) & 0xFF;
  b[3] = (ms >> 16) & 0xFF;
  b[4] = (ms >> 8) & 0xFF;
  b[5] = ms & 0xFF;
}
