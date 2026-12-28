import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:tsuishin/features/attachments/logic/attachment_id.dart';

final class VideoAttachmentFiles {
  const VideoAttachmentFiles();

  Future<File> prepare(Uint8List bytes, String contentType) async {
    final directory = await getTemporaryDirectory();
    final extension = switch (contentType.toLowerCase()) {
      'video/quicktime' => 'mov',
      'video/webm' => 'webm',
      'video/3gpp' => '3gp',
      _ => 'mp4',
    };
    final file = File(
      '${directory.path}/tsuishin-video-${newAttachmentId()}.$extension',
    );
    return file.writeAsBytes(bytes, flush: true);
  }

  Future<void> remove(File file) async {
    if (await file.exists()) await file.delete();
  }
}
