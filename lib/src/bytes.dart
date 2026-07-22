import 'dart:typed_data';

/// Copies the 16 bytes of [src] into a fresh, independent [Uint8List].
///
/// The result does not share storage with [src] — safe to mutate either
/// without affecting the other.
Uint8List copyToNewBytes16(Uint8List src) {
  final b = Uint8List(16);
  b[0] = src[0];
  b[1] = src[1];
  b[2] = src[2];
  b[3] = src[3];
  b[4] = src[4];
  b[5] = src[5];
  b[6] = src[6];
  b[7] = src[7];
  b[8] = src[8];
  b[9] = src[9];
  b[10] = src[10];
  b[11] = src[11];
  b[12] = src[12];
  b[13] = src[13];
  b[14] = src[14];
  b[15] = src[15];
  return b;
}
