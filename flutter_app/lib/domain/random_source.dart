import 'dart:math' as math;

// Random utilities used by command handlers. reduce() must stay
// deterministic -- never call these from it. Command handlers roll the dice
// once and bake the result into the event, so replay produces identical
// state.
abstract class RandomSource {
  double nextDouble();
}

class DefaultRandomSource implements RandomSource {
  final _random = math.Random();

  @override
  double nextDouble() => _random.nextDouble();
}

double randomBetween(RandomSource random, num min, num max) => min + random.nextDouble() * (max - min);

int randomInt(RandomSource random, num min, num max) => randomBetween(random, min, max + 1).floor();
