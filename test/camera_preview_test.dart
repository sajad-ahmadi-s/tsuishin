import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/attachments/cubit/camera_preview_cubit.dart';
import 'package:tsuishin/features/attachments/data/camera_preview_repository.dart';
import 'package:tsuishin/features/attachments/view/camera_preview_scope.dart';

final class CameraFixture implements CameraPreviewRepository {
  final started = Completer<int>();
  int stops = 0;
  @override
  Future<int> start() => started.future;
  @override
  Future<void> stop() async {
    stops++;
  }
}

void main() {
  test('an unavailable camera leaves a recoverable error state', () async {
    final repository = _UnavailableCameraFixture();
    final cubit = CameraPreviewCubit(repository);
    await cubit.start();
    expect(cubit.state.status, CameraPreviewStatus.error);
    expect(cubit.state.textureId, isNull);
    await cubit.close();
  });

  test('stopping ignores a late camera initialization', () async {
    final repository = CameraFixture();
    final cubit = CameraPreviewCubit(repository);
    final start = cubit.start();
    await cubit.stop();
    repository.started.complete(7);
    await start;
    expect(cubit.state.textureId, isNull);
    expect(cubit.state.status, CameraPreviewStatus.initial);
    await cubit.close();
    expect(repository.stops, 2);
  });

  testWidgets('camera preview stops in background and restarts on resume', (
    tester,
  ) async {
    final repository = _ImmediateCameraFixture();
    final cubit = CameraPreviewCubit(repository);
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: const CameraPreviewScope(enabled: true, child: SizedBox()),
      ),
    );
    await tester.pump();
    expect(repository.starts, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(repository.stops, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(repository.starts, 2);
    await tester.pumpWidget(const SizedBox());
    await cubit.close();
  });
}

final class _UnavailableCameraFixture implements CameraPreviewRepository {
  @override
  Future<int> start() async => throw Exception('No camera');
  @override
  Future<void> stop() async {}
}

final class _ImmediateCameraFixture implements CameraPreviewRepository {
  int starts = 0;
  int stops = 0;
  @override
  Future<int> start() async => ++starts;
  @override
  Future<void> stop() async {
    stops++;
  }
}
