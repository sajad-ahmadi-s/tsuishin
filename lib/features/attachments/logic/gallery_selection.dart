const gallerySelectionLimit = 10;

List<String> toggleGallerySelection(List<String> selection, String id) {
  if (selection.contains(id)) {
    return List.unmodifiable(selection.where((item) => item != id));
  }
  if (selection.length >= gallerySelectionLimit) return selection;
  return List.unmodifiable([...selection, id]);
}
