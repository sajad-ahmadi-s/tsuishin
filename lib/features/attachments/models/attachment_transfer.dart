import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

import 'dart:async';

enum AttachmentTransferFailure {
  unavailable,
  unauthenticated,
  cancelled,
  invalidResponse,
}

enum AttachmentCancelResult { cancelled, alreadySent }

final class AttachmentTransferException implements Exception {
  const AttachmentTransferException(this.reason);
  final AttachmentTransferFailure reason;
}

/// A cancellation signal shared by the UI and a single transfer.
final class AttachmentCancellation {
  final _cancelled = Completer<void>();

  bool get isCancelled => _cancelled.isCompleted;
  Future<void> get whenCancelled => _cancelled.future;

  void cancel() {
    if (!_cancelled.isCompleted) _cancelled.complete();
  }
}

typedef AttachmentProgress = void Function(int transferred, int total);

final class MessageAttachment {
  const MessageAttachment(this.messageId, this.attachment);

  final String messageId;
  final DirectAttachment attachment;
}
