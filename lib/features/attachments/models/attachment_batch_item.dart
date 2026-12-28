import 'package:dart_mappable/dart_mappable.dart';

import 'dart:typed_data';

import 'package:tsuishin/features/attachments/models/picked_attachment.dart';

part 'attachment_batch_item.mapper.dart';

enum AttachmentBatchItemStatus { pending, loading, sent, failed, cancelling }

@MappableClass(generateMethods: GenerateMethods.copy)
final class AttachmentBatchItem with AttachmentBatchItemMappable {
  const AttachmentBatchItem({
    required this.sourceId,
    required this.id,
    this.file,
    this.status = AttachmentBatchItemStatus.pending,
    this.attempted = false,
    this.transferred = 0,
    this.thumbnail,
    this.cleanupFailed = false,
    this.fileName,
    this.isPhoto = false,
    this.width,
    this.height,
    this.caption,
  });
  final String sourceId;
  final String id;
  final PickedAttachment? file;
  final AttachmentBatchItemStatus status;
  final bool attempted;
  final int transferred;
  final Uint8List? thumbnail;
  final bool cleanupFailed;
  final String? fileName;
  final bool isPhoto;
  final int? width;
  final int? height;
  final String? caption;
}
