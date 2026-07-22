import 'package:uuid_dash/uuid_dash.dart';

void main() {
  final v4 = Uuid.newV4();
  final v7 = Uuid.nowV7();
  final v8 = Uuid.newV8(Uint8List.fromList(List.generate(16, (i) => i)));

  print('v4 $v4  version=${v4.version.value}');
  print('v7 $v7  version=${v7.version.value}');
  print('v8 $v8  version=${v8.version.value}');

  final parsed = Uuid.parse(v4.hyphenated);
  print('round-trip equal: ${parsed == v4}');
  print('urn:   ${v7.urn}');
  print('brace: ${v7.braced}');
  print('simple: ${v7.simple}');
}
