import 'package:simlifegame/domain/random_source.dart';

// Deterministic RandomSource test double: returns a fixed sequence of
// [0,1) values, repeating the last one once exhausted.
class FakeRandomSource implements RandomSource {
  FakeRandomSource(this._values);

  FakeRandomSource.constant(double value) : _values = [value];

  final List<double> _values;
  int _index = 0;

  @override
  double nextDouble() {
    final value = _values[_index < _values.length ? _index : _values.length - 1];
    _index++;
    return value;
  }
}
