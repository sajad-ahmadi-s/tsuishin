import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:tsuishin/features/attachments/logic/attachment_validation.dart';
import 'package:tsuishin/features/attachments/data/attachment_image_preview.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';

typedef PickedAttachmentFile = ({XFile file, String name});

/// Native picker boundary; cancellation returns null and platform errors propagate.
final class AttachmentPicker {
  AttachmentPicker({
    Future<XFile?> Function(ImageSource source)? pickImage,
    Future<PickedAttachmentFile?> Function()? pickFile,
  }) : _pickImage = pickImage ?? _nativeImage,
       _pickFile = pickFile ?? _nativeFile;

  final Future<XFile?> Function(ImageSource source) _pickImage;
  final Future<PickedAttachmentFile?> Function() _pickFile;

  static Future<XFile?> _nativeImage(ImageSource source) =>
      ImagePicker().pickImage(source: source, requestFullMetadata: false);

  static Future<PickedAttachmentFile?> _nativeFile() async {
    final files = await _nativeFiles(multiple: false);
    return files?.firstOrNull;
  }

  static Future<List<PickedAttachmentFile>?> _nativeFiles({
    bool multiple = true,
  }) async {
    final selection = await FilePicker.pickFiles(
      allowMultiple: multiple,
      withReadStream: kIsWeb,
    );
    if (selection == null) return null;
    final files = <PickedAttachmentFile>[];
    for (final file in selection.files) {
      if (file.size > attachmentMaxBytes) {
        throw const AttachmentPickException(AttachmentPickFailure.tooLarge);
      }
      if (!kIsWeb) {
        files.add((file: file.xFile, name: file.name));
        continue;
      }
      final stream = file.readStream;
      if (stream == null) throw Exception('Selected file is unavailable');
      final data = BytesBuilder(copy: false);
      var length = 0;
      await for (final chunk in stream) {
        length += chunk.length;
        if (length > attachmentMaxBytes) {
          throw const AttachmentPickException(AttachmentPickFailure.tooLarge);
        }
        data.add(chunk);
      }
      files.add((
        file: XFile.fromData(data.takeBytes(), name: file.name),
        name: file.name,
      ));
    }
    return files;
  }

  Future<List<PickedAttachment>> pickFiles() async {
    final files = await _nativeFiles();
    if (files == null) return const [];
    final result = <PickedAttachment>[];
    for (final file in files) {
      if (await file.file.length() > attachmentMaxBytes) {
        throw const AttachmentPickException(AttachmentPickFailure.tooLarge);
      }
      result.add(
        await withImagePreview(
          validatedAttachment(file.name, await file.file.readAsBytes()),
        ),
      );
    }
    return result;
  }

  Future<PickedAttachment?> pick(AttachmentSource source) async {
    final PickedAttachmentFile? selected;
    if (source == AttachmentSource.file) {
      selected = await _pickFile();
    } else {
      final file = await _pickImage(
        source == AttachmentSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
      );
      selected = file == null ? null : (file: file, name: file.name);
    }
    if (selected == null) return null;
    if (await selected.file.length() > attachmentMaxBytes) {
      throw const AttachmentPickException(AttachmentPickFailure.tooLarge);
    }
    return withImagePreview(
      validatedAttachment(selected.name, await selected.file.readAsBytes()),
    );
  }

  Future<PickedAttachment?> pickRecent(String id) async {
    final asset = await AssetEntity.fromId(id);
    if (asset == null) throw Exception('Selected photo is unavailable');
    final file = await asset.originFile;
    if (file == null) throw Exception('Selected photo is unavailable');
    if (await file.length() > attachmentMaxBytes) {
      throw const AttachmentPickException(AttachmentPickFailure.tooLarge);
    }
    final data = await file.readAsBytes();
    final title = asset.title;
    final picked = validatedGalleryAttachment(
      title == null || title.isEmpty ? file.path.split('/').last : title,
      data,
    );
    return PickedAttachment(
      name: picked.name,
      contentType: picked.contentType,
      bytes: picked.bytes,
      width: asset.width,
      height: asset.height,
    );
  }
}
