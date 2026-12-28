import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/attachments/cubit/gallery_cubit.dart';
import 'package:tsuishin/features/attachments/data/gallery_repository.dart';
import 'package:tsuishin/features/attachments/models/gallery_photo.dart';

final class GalleryFixture implements GalleryRepository {
  List<GalleryPhoto>? photos;
  bool fail = false;
  @override
  Future<List<GalleryPhoto>?> recent() async {
    if (fail) throw Exception('unavailable');
    return photos;
  }
}

void main() {
  test('selection preserves order, toggles and reports its limit', () async {
    final repository = GalleryFixture()
      ..photos = List.generate(11, (index) => GalleryPhoto('$index', null));
    final cubit = GalleryCubit(repository);
    await cubit.load();
    for (var index = 0; index < 11; index++) {
      cubit.toggle('$index');
    }
    expect(cubit.state.selectedIds, List.generate(10, (index) => '$index'));
    expect(cubit.state.selectionLimitReached, isTrue);
    cubit.toggle('2');
    expect(cubit.state.selectionLimitReached, isFalse);
    cubit.toggle('10');
    expect(cubit.state.selectedIds.last, '10');
    await cubit.close();
  });

  test('gallery handles limited access, images and errors', () async {
    final repository = GalleryFixture();
    final cubit = GalleryCubit(repository);
    await cubit.load();
    expect(cubit.state.status, GalleryStatus.denied);
    repository.photos = [
      GalleryPhoto('photo', Uint8List.fromList([1])),
    ];
    await cubit.load();
    expect(cubit.state.status, GalleryStatus.success);
    expect(cubit.state.photos.single.id, 'photo');
    repository.fail = true;
    await cubit.load();
    expect(cubit.state.status, GalleryStatus.error);
    await cubit.close();
  });
}
