part of 'media_caption_cubit.dart';

@MappableClass(generateMethods: GenerateMethods.copy)
final class MediaCaptionState with MediaCaptionStateMappable {
  const MediaCaptionState({required this.edits, this.index = 0});
  final List<MediaEdit> edits;
  final int index;
}
