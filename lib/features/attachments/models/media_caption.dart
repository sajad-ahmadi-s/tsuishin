import 'dart:typed_data';

import 'package:dart_mappable/dart_mappable.dart';

part 'media_caption.mapper.dart';

@MappableClass(generateMethods: GenerateMethods.copy)
final class MediaEdit with MediaEditMappable {
  const MediaEdit({this.rendered});

  final Uint8List? rendered;

  bool get changed => rendered != null;
}

final class MediaCaption {
  const MediaCaption(this.caption, this.edits);

  final String caption;
  final List<MediaEdit> edits;
}
