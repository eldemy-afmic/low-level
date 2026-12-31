/// Pure Dart injectable RNG interface for deterministic stealing/trace tests.
library;

import 'dart:math';

/// Supplies pseudo-random doubles in `[0.0, 1.0)`.
abstract interface class RngSource {
  double nextDouble();
}

/// Default runtime RNG backed by `dart:math` [Random].
class RandomRngSource implements RngSource {
  RandomRngSource([Random? random]) : _random = random ?? Random();

  final Random _random;

  @override
  double nextDouble() => _random.nextDouble();
}

/// Deterministic RNG for unit tests (cycles through [values] if exhausted).
class FixedRngSource implements RngSource {
  FixedRngSource(this.values) : assert(values.isNotEmpty);

  final List<double> values;
  int _index = 0;

  @override
  double nextDouble() {
    final value = values[_index % values.length];
    _index += 1;
    return value;
  }
}

