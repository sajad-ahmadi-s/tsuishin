import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:tsuishin/features/attachments/logic/attachment_id.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';

abstract interface class VoiceRecordingRepository {
  Stream<void> get interruptions;
  Future<bool> start();
  Future<PickedAttachment> finish();
  Future<void> cancel();
  Future<void> close();
}

final class DeviceVoiceRecordingRepository implements VoiceRecordingRepository {
  AudioRecorder? _recorder;
  String? _path;

  @override
  Stream<void> get interruptions => _recorder!
      .onStateChanged()
      .where((state) => state == RecordState.pause)
      .map((_) {});

  @override
  Future<bool> start() async {
    final recorder = _recorder ??= AudioRecorder();
    if (!await recorder.hasPermission()) return false;
    final directory = await getTemporaryDirectory();
    final path = '${directory.path}/voice-${newAttachmentId()}.m4a';
    _path = path;
    try {
      await recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: path,
      );
      return true;
    } on Exception {
      await _removeFile();
      rethrow;
    }
  }

  @override
  Future<PickedAttachment> finish() async {
    try {
      final path = await _recorder?.stop();
      if (path == null) throw StateError('Recording unavailable');
      final file = File(path);
      final size = await file.length();
      if (size == 0 || size > 20971520) {
        throw StateError('Invalid recording size');
      }
      return PickedAttachment(
        name: 'voice-message.m4a',
        contentType: 'audio/mp4',
        bytes: await file.readAsBytes(),
      );
    } finally {
      await _removeFile();
    }
  }

  Future<void> _removeFile() async {
    final path = _path;
    _path = null;
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  @override
  Future<void> cancel() async {
    try {
      if (_path != null) await _recorder?.cancel();
    } finally {
      await _removeFile();
    }
  }

  @override
  Future<void> close() async {
    try {
      await cancel();
    } finally {
      await _recorder?.dispose();
    }
  }
}
