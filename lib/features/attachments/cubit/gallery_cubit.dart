import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/attachments/data/gallery_repository.dart';
import 'package:tsuishin/features/attachments/models/gallery_photo.dart';
import 'package:tsuishin/features/attachments/logic/gallery_selection.dart';

part 'gallery_state.dart';
part 'gallery_cubit.mapper.dart';

final class GalleryCubit extends Cubit<GalleryState> {
  GalleryCubit(this._repository) : super(const GalleryState());
  final GalleryRepository _repository;

  Future<void> load() async {
    if (isClosed || state.status == GalleryStatus.loading) return;
    emit(const GalleryState(status: GalleryStatus.loading));
    try {
      final photos = await _repository.recent();
      if (isClosed) return;
      emit(
        GalleryState(
          status: photos == null ? GalleryStatus.denied : GalleryStatus.success,
          photos: photos ?? const [],
        ),
      );
    } on Exception {
      if (!isClosed) emit(const GalleryState(status: GalleryStatus.error));
    }
  }

  void toggle(String id) {
    if (isClosed || !state.photos.any((photo) => photo.id == id)) return;
    final selected = state.selectedIds;
    final updated = toggleGallerySelection(selected, id);
    emit(
      state.copyWith(
        selectedIds: updated,
        selectionLimitReached:
            identical(updated, selected) && !selected.contains(id),
      ),
    );
  }
}
