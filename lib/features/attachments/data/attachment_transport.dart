import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:tsuishin/features/attachments/data/attachment_upload_request.dart';
import 'package:tsuishin/features/attachments/logic/attachment_validation.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';

/// Authenticated Storage transfers. URLs and bearer tokens are never persisted.
final class AttachmentTransport {
  AttachmentTransport(
    this._storageUrl,
    this._publishableKey,
    this._accessToken,
    this._client,
  );

  final Uri _storageUrl;
  final String _publishableKey;
  final String _accessToken;
  final http.Client _client;

  Uri _objectUri(String path) {
    final parts = path.split('/');
    final uuid = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    if (parts.length != 3 || parts.any((part) => !uuid.hasMatch(part))) {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.invalidResponse,
      );
    }
    return _storageUrl.replace(
      pathSegments: [
        ..._storageUrl.pathSegments.where((part) => part.isNotEmpty),
        'object',
        'direct-attachments',
        ...parts,
      ],
    );
  }

  /// Returns false only when the object already exists, allowing safe finalize retry.
  Future<bool> upload({
    required String objectPath,
    required PickedAttachment file,
    required AttachmentCancellation cancellation,
    required AttachmentProgress onProgress,
  }) async {
    if (cancellation.isCancelled) {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.cancelled,
      );
    }
    final request = AttachmentUploadRequest(
      'POST',
      _objectUri(objectPath),
      bytes: file.bytes,
      cancellation: cancellation,
      onProgress: onProgress,
    );
    request.headers.addAll({
      'apikey': _publishableKey,
      'Authorization': 'Bearer $_accessToken',
      'Content-Type': file.contentType,
      'Cache-Control': 'private, max-age=0',
    });
    try {
      final response = await _client.send(request);
      await response.stream.drain<void>();
      if (cancellation.isCancelled) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.cancelled,
        );
      }
      if (response.statusCode == 409) return false;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.unavailable,
        );
      }
      return true;
    } on AttachmentTransferException {
      rethrow;
    } on Exception {
      throw AttachmentTransferException(
        cancellation.isCancelled
            ? AttachmentTransferFailure.cancelled
            : AttachmentTransferFailure.unavailable,
      );
    }
  }

  Future<Uint8List> download({
    required String objectPath,
    required int expectedSize,
    required AttachmentCancellation cancellation,
    required AttachmentProgress onProgress,
  }) async {
    if (expectedSize < 1 || expectedSize > attachmentMaxBytes) {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.invalidResponse,
      );
    }
    if (cancellation.isCancelled) {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.cancelled,
      );
    }
    final request = http.AbortableRequest(
      'GET',
      _objectUri(objectPath),
      abortTrigger: cancellation.whenCancelled,
    );
    request.headers.addAll({
      'apikey': _publishableKey,
      'Authorization': 'Bearer $_accessToken',
    });
    try {
      final response = await _client.send(request);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        await response.stream.drain<void>();
        throw const AttachmentTransferException(
          AttachmentTransferFailure.unavailable,
        );
      }
      final data = BytesBuilder(copy: false);
      var received = 0;
      await for (final chunk in response.stream) {
        if (cancellation.isCancelled) {
          throw const AttachmentTransferException(
            AttachmentTransferFailure.cancelled,
          );
        }
        received += chunk.length;
        if (received > expectedSize) {
          throw const AttachmentTransferException(
            AttachmentTransferFailure.invalidResponse,
          );
        }
        data.add(chunk);
        onProgress(received, expectedSize);
      }
      if (cancellation.isCancelled) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.cancelled,
        );
      }
      if (received != expectedSize) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.invalidResponse,
        );
      }
      return data.takeBytes();
    } on AttachmentTransferException {
      rethrow;
    } on Exception {
      throw AttachmentTransferException(
        cancellation.isCancelled
            ? AttachmentTransferFailure.cancelled
            : AttachmentTransferFailure.unavailable,
      );
    }
  }
}
