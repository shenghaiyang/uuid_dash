/// UUID version.
///
/// Only [Version.v4], [Version.v7], and [Version.v8] are generated; when
/// parsing an arbitrary UUID, an out-of-range version yields [Version.unknown].
enum Version {
  v4,
  v7,
  v8,
  unknown;

  /// Constructs from the version nibble (high 4 bits of byte 6).
  static Version fromNibble(int nibble) {
    return switch (nibble) {
      4 => Version.v4,
      7 => Version.v7,
      8 => Version.v8,
      _ => Version.unknown,
    };
  }

  /// The numeric version value.
  int get value => switch (this) {
        Version.v4 => 4,
        Version.v7 => 7,
        Version.v8 => 8,
        Version.unknown => 0,
      };
}
