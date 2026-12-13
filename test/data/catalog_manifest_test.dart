import 'package:flutter_test/flutter_test.dart';
import 'package:minioke/data/catalog_manifest.dart';

void main() {
  test('parses the manifest contract and detects changes', () {
    final manifest = CatalogManifest.fromJson({
      'version': 12,
      'since': 10,
      'songs': [
        {'id': 's1', 'title': 'Bituin'},
      ],
      'tombstones': [
        {'entity': 'lyrics', 'entity_id': 'l1', 'catalog_version': 12},
      ],
    });

    expect(manifest.version, 12);
    expect(manifest.since, 10);
    expect(manifest.songs.single['title'], 'Bituin');
    expect(manifest.tombstones.single.entity, 'lyrics');
    expect(manifest.tombstones.single.entityId, 'l1');
    expect(manifest.hasChanges, isTrue);
    expect(manifest.rowCount, 2);
  });

  test('empty or same-version manifest has no changes', () {
    expect(
      CatalogManifest.fromJson({'version': 5, 'since': 5}).hasChanges,
      isFalse,
    );
    expect(CatalogManifest.fromJson({}).hasChanges, isFalse);
    expect(CatalogManifest.fromJson({}).version, 0);
  });

  test('ignores malformed list entries instead of throwing', () {
    final manifest = CatalogManifest.fromJson({
      'version': 2,
      'since': 1,
      'songs': [
        'bad',
        42,
        {'id': 'ok'},
      ],
      'artists': 'not a list',
    });
    expect(manifest.songs, hasLength(1));
    expect(manifest.artists, isEmpty);
  });
}
