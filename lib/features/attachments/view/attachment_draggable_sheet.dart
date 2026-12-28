import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_batch_cubit.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_cubit.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/data/camera_preview_repository.dart';
import 'package:tsuishin/features/attachments/data/gallery_repository.dart';
import 'package:tsuishin/features/attachments/view/attachment_sheet.dart';

final class AttachmentDraggableSheet extends StatefulWidget {
  const AttachmentDraggableSheet({
    super.key,
    required this.repository,
    required this.conversationId,
    required this.onDismiss,
    this.title,
    this.galleryRepository,
    this.cameraRepository,
    this.batchCubit,
  });
  final AttachmentRepository repository;
  final String conversationId;
  final ValueChanged<bool> onDismiss;
  final Widget? title;
  final GalleryRepository? galleryRepository;
  final CameraPreviewRepository? cameraRepository;
  final AttachmentBatchCubit? batchCubit;
  @override
  State<AttachmentDraggableSheet> createState() =>
      _AttachmentDraggableSheetState();
}

final class _AttachmentDraggableSheetState
    extends State<AttachmentDraggableSheet> {
  final _controller = DraggableScrollableController();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            AttachmentCubit(widget.repository, widget.conversationId),
      ),
      if (widget.batchCubit case final batch?)
        BlocProvider<AttachmentBatchCubit>.value(value: batch)
      else
        BlocProvider(
          create: (_) =>
              AttachmentBatchCubit(widget.repository, widget.conversationId),
        ),
    ],
    child: DraggableScrollableSheet(
      controller: _controller,
      initialChildSize: .65,
      minChildSize: .45,
      maxChildSize: 1,
      snap: true,
      snapSizes: const [.65],
      shouldCloseOnMinExtent: false,
      builder: (context, scrollController) => AttachmentSheet(
        title: widget.title,
        onDismiss: widget.onDismiss,
        scrollController: scrollController,
        sheetController: _controller,
        galleryRepository: widget.galleryRepository,
        cameraRepository: widget.cameraRepository,
      ),
    ),
  );
}
