import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';

/// Streams a bounded file and reports bytes consumed by the HTTP transport.
final class AttachmentUploadRequest extends http.BaseRequest
    with http.Abortable {
  AttachmentUploadRequest(
    super.method,
    super.url, {
    required this.bytes,
    required this.cancellation,
    required this.onProgress,
  }) {
    contentLength = bytes.length;
  }

  final Uint8List bytes;
  final AttachmentCancellation cancellation;
  final AttachmentProgress onProgress;

  @override
  Future<void>? get abortTrigger => cancellation.whenCancelled;

  @override
  http.ByteStream finalize() {
    super.finalize();
    return http.ByteStream(_chunks());
  }

  Stream<List<int>> _chunks() async* {
    const chunkSize = 64 * 1024;
    for (var start = 0; start < bytes.length; start += chunkSize) {
      if (cancellation.isCancelled) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.cancelled,
        );
      }
      final end = (start + chunkSize).clamp(0, bytes.length);
      yield Uint8List.sublistView(bytes, start, end);
      onProgress(end, bytes.length);
    }
  }
}
