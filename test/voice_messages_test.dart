import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/voice_messages/cubit/voice_playback_cubit.dart';
import 'package:tsuishin/features/voice_messages/cubit/voice_recording_cubit.dart';
import 'package:tsuishin/features/voice_messages/data/voice_playback_repository.dart';
import 'package:tsuishin/features/voice_messages/data/voice_recording_repository.dart';

final class RecordingFixture implements VoiceRecordingRepository {
  bool allowed = true;
  bool failed = false;
  int cancellations = 0;
  bool closed = false;
  Completer<bool>? permission;

  @override
  Stream<void> get interruptions => interruptionEvents.stream;
  final interruptionEvents = StreamController<void>.broadcast();

  @override
  Future<bool> start() async => permission?.future ?? allowed;
  @override
  Future<PickedAttachment> finish() async {
    if (failed) throw Exception('recording failed');
    return PickedAttachment(
      name: voiceMessageFileName,
      contentType: 'audio/mp4',
      bytes: Uint8List.fromList([1, 2]),
    );
  }

  @override
  Future<void> cancel() async {
    cancellations++;
  }

  @override
  Future<void> close() async {
    closed = true;
    await interruptionEvents.close();
  }
}

final class PlaybackFixture implements VoicePlaybackRepository {
  final events = StreamController<VoicePlaybackProgress>.broadcast();
  final loaded = <String>[];
  int plays = 0;
  double rate = 1;
  Duration position = Duration.zero;
  @override
  Future<void> speed(double value) async {
    rate = value;
  }

  @override
  Future<void> seek(Duration value) async {
    position = value;
  }

  @override
  Future<List<double>> peaks() async => const [.2, 1];
  int pauses = 0;
  bool failed = false;
  @override
  Stream<VoicePlaybackProgress> get progress => events.stream;
  @override
  Future<void> load(DirectAttachment attachment) async {
    if (failed) throw Exception('download failed');
    loaded.add(attachment.objectPath);
  }

  @override
  Future<void> play() async {
    plays++;
  }

  @override
  Future<void> pause() async {
    pauses++;
  }

  @override
  Future<void> close() => events.close();
}

void main() {
  test(
    'recording handles permission denial, cancel, finish and failure',
    () async {
      final repository = RecordingFixture()..allowed = false;
      final cubit = VoiceRecordingCubit(repository);
      await cubit.start();
      expect(cubit.state.status, VoiceRecordingStatus.denied);
      cubit.dismissError();
      repository.allowed = true;
      await cubit.start();
      expect(cubit.state.status, VoiceRecordingStatus.recording);
      await cubit.cancel();
      expect(repository.cancellations, 1);
      await cubit.start();
      expect((await cubit.finish())?.contentType, 'audio/mp4');
      expect(cubit.state.status, VoiceRecordingStatus.initial);
      repository.failed = true;
      await cubit.start();
      expect(await cubit.finish(), isNull);
      expect(cubit.state.status, VoiceRecordingStatus.error);
      await cubit.close();
      expect(repository.closed, isTrue);
    },
  );

  test('an interruption cancels recording and reports an error', () async {
    final repository = RecordingFixture();
    final cubit = VoiceRecordingCubit(repository);
    await cubit.start();
    repository.interruptionEvents.add(null);
    await Future<void>.delayed(Duration.zero);
    expect(repository.cancellations, 1);
    expect(cubit.state.status, VoiceRecordingStatus.error);
    await cubit.close();
  });

  test(
    'closing while requesting permission waits for recording startup',
    () async {
      final repository = RecordingFixture()..permission = Completer<bool>();
      final cubit = VoiceRecordingCubit(repository);
      final starting = cubit.start();
      final closing = cubit.close();
      expect(repository.closed, isFalse);
      repository.permission!.complete(true);
      await starting;
      await closing;
      expect(repository.closed, isTrue);
    },
  );

  test('playback switches messages, pauses and retries failures', () async {
    const attachment = DirectAttachment(
      objectPath: 'one',
      fileName: voiceMessageFileName,
      contentType: 'audio/mp4',
      sizeBytes: 2,
    );
    final repository = PlaybackFixture();
    final cubit = VoicePlaybackCubit(repository);
    await cubit.toggle('one', attachment);
    expect(cubit.state.status, VoicePlaybackStatus.playing);
    await cubit.cycleSpeed();
    expect(repository.rate, 1.5);
    repository.events.add(
      const VoicePlaybackProgress(Duration.zero, Duration(seconds: 8), true),
    );
    await Future<void>.delayed(Duration.zero);
    await cubit.seek(.25);
    expect(repository.position, const Duration(seconds: 2));
    expect(cubit.state.peaks, [.2, 1]);
    await cubit.toggle('one', attachment);
    expect(cubit.state.status, VoicePlaybackStatus.paused);
    await cubit.toggle('one', attachment);
    expect(repository.loaded, ['one']);
    repository.failed = true;
    await cubit.toggle('two', attachment);
    expect(cubit.state.status, VoicePlaybackStatus.error);
    repository.failed = false;
    await cubit.toggle('two', attachment);
    expect(cubit.state.messageId, 'two');
    expect(cubit.state.status, VoicePlaybackStatus.playing);
    await cubit.close();
  });
}
