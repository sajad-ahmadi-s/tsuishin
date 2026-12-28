import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/attachments/models/media_caption.dart';

part 'media_caption_state.dart';
part 'media_caption_cubit.mapper.dart';

final class MediaCaptionCubit extends Cubit<MediaCaptionState> {
  MediaCaptionCubit(int count)
    : super(MediaCaptionState(edits: List.filled(count, const MediaEdit())));

  void select(int index) {
    if (index >= 0 && index < state.edits.length) {
      emit(state.copyWith(index: index));
    }
  }

  void adjust(int index, MediaEdit edit) => emit(
    state.copyWith(
      edits: List.unmodifiable([
        for (var i = 0; i < state.edits.length; i++)
          if (i == index) edit else state.edits[i],
      ]),
    ),
  );
}
