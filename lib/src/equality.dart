import 'dart:typed_data';

/// Returns `true` if [a] and [b] hold the same 16 bytes.
bool bytesEqual16(Uint8List a, Uint8List b) {
  return a[0] == b[0] &&
      a[1] == b[1] &&
      a[2] == b[2] &&
      a[3] == b[3] &&
      a[4] == b[4] &&
      a[5] == b[5] &&
      a[6] == b[6] &&
      a[7] == b[7] &&
      a[8] == b[8] &&
      a[9] == b[9] &&
      a[10] == b[10] &&
      a[11] == b[11] &&
      a[12] == b[12] &&
      a[13] == b[13] &&
      a[14] == b[14] &&
      a[15] == b[15];
}

/// Compares [a] and [b] byte by byte (lexicographic), returning a negative,
/// zero, or positive value as [a] sorts before, equal to, or after [b].
int compareBytes16(Uint8List a, Uint8List b) {
  for (var i = 0; i < 16; i++) {
    final d = a[i] - b[i];
    if (d != 0) return d < 0 ? -1 : 1;
  }
  return 0;
}

/// Returns a hash code for the 16 bytes of [a], consistent with
/// [bytesEqual16] (equal byte arrays yield equal hash codes).
int hashBytes16(Uint8List a) => Object.hashAll(a);
