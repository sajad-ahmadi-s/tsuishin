import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:pro_image_editor/pro_image_editor.dart';

import 'package:ui_kit/ui_kit.dart';

import '../data/avatar_frame.dart';
import 'image_adjustment_page.dart';
import 'photo_editor_style.dart';

Future<Uint8List?> adjustAvatar(BuildContext context, Uint8List bytes) async {
  if (!context.mounted) return null;
  final edited = await adjustImage(context, bytes, avatar: true);
  if (!context.mounted || edited == null || edited.isEmpty) return null;
  final colors = UiTheme.of(context).colors;
  Uint8List? output;
  Exception? frameError;
  final framed = await Navigator.of(context).push<Uint8List>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (context) => ColoredBox(
        color: colors.cream1,
        child: CropRotateEditor.memory(
          edited,
          initConfigs: CropRotateEditorInitConfigs(
            theme: Theme.of(context),
            convertToUint8List: true,
            enableCloseButton: true,
            callbacks: ProImageEditorCallbacks(
              onImageEditingComplete: (bytes) async {
                try {
                  output = await avatarFrame(bytes);
                } on Exception catch (error) {
                  frameError = error;
                }
              },
              onCloseEditor: (_) {
                if (context.mounted) Navigator.pop(context, output);
              },
            ),
            configs: ProImageEditorConfigs(
              cropRotateEditor: CropRotateEditorConfigs(
                style: PhotoEditorStyle(colors).crop,
                initialCropMode: CropMode.oval,
                initAspectRatio: 1,
                exportOvalMask: false,
                tools: const [
                  CropRotateTool.rotate,
                  CropRotateTool.flip,
                  CropRotateTool.tilt,
                  CropRotateTool.reset,
                ],
              ),
              imageGeneration: const ImageGenerationConfigs(
                outputFormat: OutputFormat.png,
                enableUseOriginalBytes: false,
                cropToDrawingBounds: false,
                maxOutputSize: Size.square(1024),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  if (frameError case final error?) throw error;
  return framed;
}
