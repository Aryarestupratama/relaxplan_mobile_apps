import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/schedule/state/block_conflicts.dart';

BlockSpan _span(String id, int start, int end) =>
    BlockSpan(id: id, start: start, end: end);

void main() {
  test('tanpa blok atau satu blok tidak bentrok', () {
    expect(BlockConflicts.detect(const <BlockSpan>[]), isEmpty);
    expect(BlockConflicts.detect(<BlockSpan>[_span('a', 540, 600)]), isEmpty);
  });

  test('dua blok yang beririsan keduanya bentrok', () {
    final Set<String> ids = BlockConflicts.detect(<BlockSpan>[
      _span('a', 540, 600),
      _span('b', 570, 630),
    ]);
    expect(ids, <String>{'a', 'b'});
  });

  test('blok yang hanya bersentuhan tidak bentrok', () {
    final Set<String> ids = BlockConflicts.detect(<BlockSpan>[
      _span('a', 540, 600),
      _span('b', 600, 660),
    ]);
    expect(ids, isEmpty);
  });

  test('blok di dalam blok lain bentrok; blok terpisah tidak ikut', () {
    final Set<String> ids = BlockConflicts.detect(<BlockSpan>[
      _span('outer', 480, 720),
      _span('inner', 540, 600),
      _span('apart', 800, 860),
    ]);
    expect(ids, <String>{'outer', 'inner'});
  });

  test('urutan masukan tidak memengaruhi hasil', () {
    final Set<String> ids = BlockConflicts.detect(<BlockSpan>[
      _span('c', 650, 700),
      _span('a', 540, 600),
      _span('b', 580, 660),
    ]);
    expect(ids, <String>{'a', 'b', 'c'});
  });

  test('rantai: a-b dan b-c bertumpuk, a-c tidak, ketiganya ditandai', () {
    final Set<String> ids = BlockConflicts.detect(<BlockSpan>[
      _span('a', 540, 600),
      _span('b', 590, 650),
      _span('c', 640, 700),
    ]);
    expect(ids, <String>{'a', 'b', 'c'});
  });

  test('tiga blok berurutan tanpa irisan tidak bentrok', () {
    final Set<String> ids = BlockConflicts.detect(<BlockSpan>[
      _span('a', 540, 600),
      _span('b', 600, 660),
      _span('c', 660, 720),
    ]);
    expect(ids, isEmpty);
  });
}
