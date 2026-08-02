import 'dart:math';

class IdGenerator {
  static final Random _random = Random();

  static String generate({String prefix = 'id'}) {
    final now = DateTime.now().microsecondsSinceEpoch;
    final suffix = _random.nextInt(99999).toString().padLeft(5, '0');
    return '${prefix}_$now$suffix';
  }
}
