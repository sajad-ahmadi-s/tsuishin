import 'package:just_waveform/just_waveform.dart';
import 'package:tsuishin/features/voice_messages/logic/voice_progress.dart';

import 'dart:async';
import 'dart:io';

import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/logic/attachment_id.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

const voiceMessageFileName = 'voice-message.m4a';

bool isVoiceMessage(DirectAttachment attachment) =>
    attachment.fileName == voiceMessageFileName &&
    attachment.contentType == 'audio/mp4';

final class VoicePlaybackProgress {
  const VoicePlaybackProgress(
    this.position,
    this.duration,
    this.playing, {
    this.completed = false,
    this.failed = false,
  });
  final Duration position;
  final Duration duration;
  final bool playing;
  final bool completed;
  final bool failed;
}

abstract interface class VoicePlaybackRepository {
  Stream<VoicePlaybackProgress> get progress;
  Future<void> load(DirectAttachment attachment);
  Future<void> play();
  Future<List<double>> peaks();
  Future<void> seek(Duration position);
  Future<void> speed(double value);
  Future<void> pause();
  Future<void> close();
}

final class DeviceVoicePlaybackRepository implements VoicePlaybackRepository {
  DeviceVoicePlaybackRepository(this._attachments);
  final AttachmentRepository _attachments;
  final _player = AudioPlayer();
  final _events = StreamController<VoicePlaybackProgress>.broadcast();
  final _subscriptions = <StreamSubscription<dynamic>>[];
  File? _file;
  AttachmentCancellation? _download;
  bool _closed = false;

  @override
  Stream<VoicePlaybackProgress> get progress => _events.stream;

  void _emit({bool failed = false}) {
    if (_closed) return;
    _events.add(
      VoicePlaybackProgress(
        _player.position,
        _player.duration ?? Duration.zero,
        _player.playing,
        completed: _player.processingState == ProcessingState.completed,
        failed: failed,
      ),
    );
  }

  void _listen() {
    if (_subscriptions.isNotEmpty) return;
    _subscriptions.addAll([
      _player.positionStream.listen((_) => _emit()),
      _player.durationStream.listen((_) => _emit()),
      _player.playerStateStream.listen((_) => _emit()),
      _player.errorStream.listen((_) => _emit(failed: true)),
    ]);
  }

  @override
  Future<void> load(DirectAttachment attachment) async {
    _listen();
    await _player.stop();
    await _removeFile();
    final cancellation = AttachmentCancellation();
    _download = cancellation;
    final bytes = await _attachments.download(
      attachment: attachment,
      cancellation: cancellation,
      onProgress: (_, _) {},
    );
    if (_closed || cancellation.isCancelled) {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.cancelled,
      );
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/playback-${newAttachmentId()}.m4a');
    _file = file;
    await file.writeAsBytes(bytes, flush: true);
    if (_closed) {
      await _removeFile();
      throw const AttachmentTransferException(
        AttachmentTransferFailure.cancelled,
      );
    }
    await _player.setFilePath(file.path);
    _download = null;
    _emit();
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);
  @override
  Future<void> speed(double value) => _player.setSpeed(value);
  @override
  Future<List<double>> peaks() async {
    final file = _file;
    if (file == null ||
        !(Platform.isAndroid || Platform.isIOS || Platform.isMacOS)) {
      return const [];
    }
    final output = File('${file.path}.${newAttachmentId()}.wave');
    try {
      final result = await JustWaveform.extract(
        audioInFile: file,
        waveOutFile: output,
        zoom: const WaveformZoom.pixelsPerSecond(32),
      ).last.timeout(const Duration(seconds: 30));
      return voicePeaks(result.waveform?.data ?? const []);
    } finally {
      if (await output.exists()) await output.delete();
    }
  }

  @override
  Future<void> play() async {
    if (_player.processingState == ProcessingState.completed) {
      await _player.seek(Duration.zero);
    }
    unawaited(_play());
  }

  Future<void> _play() async {
    try {
      await _player.play();
    } on Exception {
      _emit(failed: true);
    }
  }

  @override
  Future<void> pause() => _player.pause();

  Future<void> _removeFile() async {
    final file = _file;
    _file = null;
    if (file != null && await file.exists()) await file.delete();
  }

  @override
  Future<void> close() async {
    _closed = true;
    _download?.cancel();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _player.dispose();
    await _removeFile();
    await _events.close();
  }
}
