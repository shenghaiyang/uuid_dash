import 'dart:math';
import 'dart:typed_data';

/// Generates 16 cryptographically secure random bytes for a UUID.
///
/// Each call to `Random.secure().nextInt` yields up to 32 bits (the API
/// ceiling is `2^32`), so we pull 4 bytes per call to minimize the per-call
/// overhead of `nextInt`.
Uint8List randomBytes16() {
  final r = Random.secure();
  final b = Uint8List(16);
  for (var i = 0; i < 16; i += 4) {
    final k = r.nextInt(0x100000000);
    b[i] = k;
    b[i + 1] = k >> 8;
    b[i + 2] = k >> 16;
    b[i + 3] = k >> 24;
  }
  return b;
}
