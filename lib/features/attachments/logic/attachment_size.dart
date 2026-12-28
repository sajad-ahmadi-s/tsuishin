String attachmentSizeLabel(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

String attachmentTransferLabel(int transferred, int total) => total <= 0
    ? attachmentSizeLabel(0)
    : '${attachmentSizeLabel(transferred.clamp(0, total))} / ${attachmentSizeLabel(total)}';
