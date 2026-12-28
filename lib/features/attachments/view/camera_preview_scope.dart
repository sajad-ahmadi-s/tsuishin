import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/attachments/cubit/camera_preview_cubit.dart';

/// Starts and stops the camera with the attachment sheet and app lifecycle.
final class CameraPreviewScope extends StatefulWidget {
  const CameraPreviewScope({
    super.key,
    required this.enabled,
    required this.child,
  });
  final bool enabled;
  final Widget child;
  @override
  State<CameraPreviewScope> createState() => _CameraPreviewScopeState();
}

final class _CameraPreviewScopeState extends State<CameraPreviewScope> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: _onState);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.enabled) {
        unawaited(context.read<CameraPreviewCubit>().start());
      }
    });
  }

  void _onState(AppLifecycleState state) {
    if (!mounted) return;
    final cubit = context.read<CameraPreviewCubit>();
    if (state == AppLifecycleState.resumed && widget.enabled) {
      unawaited(cubit.start());
    } else if (state != AppLifecycleState.resumed) {
      unawaited(cubit.stop());
    }
  }

  @override
  void didUpdateWidget(CameraPreviewScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled == widget.enabled) return;
    final enabled = widget.enabled;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.enabled != enabled) return;
      final cubit = context.read<CameraPreviewCubit>();
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (enabled &&
          (lifecycle == null || lifecycle == AppLifecycleState.resumed)) {
        unawaited(cubit.start());
      } else {
        unawaited(cubit.stop());
      }
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
