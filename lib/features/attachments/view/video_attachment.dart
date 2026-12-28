import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:tsuishin/features/attachments/data/video_attachment_files.dart';
import 'package:tsuishin/features/attachments/widgets/media_frame.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:video_player/video_player.dart';

final class VideoAttachmentView extends StatefulWidget {
  const VideoAttachmentView({
    super.key,
    required this.bytes,
    required this.contentType,
    required this.label,
    this.transferControl,
    this.previewOnly = false,
    this.aspectRatio = 1.2,
  });

  final Uint8List bytes;
  final String contentType;
  final String label;
  final Widget? transferControl;
  final bool previewOnly;
  final double aspectRatio;

  @override
  State<VideoAttachmentView> createState() => _VideoAttachmentViewState();
}

final class _VideoAttachmentViewState extends State<VideoAttachmentView> {
  final _files = const VideoAttachmentFiles();
  late final Future<_VideoSession> _session = _open();

  Future<_VideoSession> _open() async {
    final file = await _files.prepare(widget.bytes, widget.contentType);
    final player = VideoPlayerController.file(file);
    try {
      await player.initialize();
      return _VideoSession(file, player);
    } on Exception {
      await player.dispose();
      await _files.remove(file);
      rethrow;
    }
  }

  Future<void> _close() async {
    try {
      final session = await _session;
      await session.player.dispose();
      await _files.remove(session.file);
    } on Exception catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          context: ErrorDescription('closing a video attachment'),
        ),
      );
    }
  }

  @override
  void dispose() {
    unawaited(_close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<_VideoSession>(
    future: _session,
    builder: (context, snapshot) {
      final session = snapshot.data;
      if (session == null) {
        return MediaFrame(
          aspectRatio: widget.aspectRatio,
          overlay:
              widget.transferControl ??
              UiIcon(
                kind: UiIconKind.play,
                color: UiTheme.of(context).colors.ink1,
              ),
          child: ColoredBox(color: UiTheme.of(context).colors.cream2),
        );
      }
      final player = session.player;
      return ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: player,
        builder: (context, value, _) => MediaFrame(
          aspectRatio: widget.aspectRatio,
          overlay:
              widget.transferControl ??
              (widget.previewOnly
                  ? const UiIcon(
                      kind: UiIconKind.play,
                      size: 32,
                      color: Color(0xFFFFFFFF),
                    )
                  : UiIconButton(
                      icon: value.isPlaying
                          ? UiIconKind.pause
                          : UiIconKind.play,
                      tooltip: widget.label,
                      onPressed: () =>
                          value.isPlaying ? player.pause() : player.play(),
                      size: 44,
                    )),
          child: Semantics(label: widget.label, child: VideoPlayer(player)),
        ),
      );
    },
  );
}

final class _VideoSession {
  const _VideoSession(this.file, this.player);
  final File file;
  final VideoPlayerController player;
}
