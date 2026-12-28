import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/attachments/cubit/media_caption_cubit.dart';
import 'package:tsuishin/features/attachments/models/media_caption.dart';

void main() {
  test(
    'applying and resetting an edit affects only its original page',
    () async {
      final cubit = MediaCaptionCubit(2);
      cubit.select(1);
      final first = MediaEdit(rendered: Uint8List.fromList([1]));
      final second = MediaEdit(rendered: Uint8List.fromList([2]));
      cubit.adjust(0, first);
      expect(cubit.state.index, 1);
      expect(cubit.state.edits, [first, const MediaEdit()]);
      cubit.adjust(1, second);
      cubit.adjust(0, const MediaEdit());
      expect(cubit.state.edits, [const MediaEdit(), second]);
      await cubit.close();
    },
  );
}
