import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

import 'photo_adjustments.dart';
import 'photo_editor_style.dart';

Future<void> showImageEditFailure(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    content: Text(AppLocalizations.of(context)!.imageEditFailed),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(MaterialLocalizations.of(context).okButtonLabel),
      ),
    ],
  ),
);

Future<Uint8List?> adjustImage(
  BuildContext context,
  Uint8List bytes, {
  bool avatar = false,
}) {
  final theme = UiTheme.of(context);
  return Navigator.of(context).push<Uint8List>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => UiTheme(
        data: theme,
        child: ColoredBox(
          color: theme.colors.cream1,
          child: ImageAdjustmentPage(bytes: bytes, avatar: avatar),
        ),
      ),
    ),
  );
}

final class ImageAdjustmentPage extends StatefulWidget {
  const ImageAdjustmentPage({
    super.key,
    required this.bytes,
    required this.avatar,
  });
  final Uint8List bytes;
  final bool avatar;

  @override
  State<ImageAdjustmentPage> createState() => _ImageAdjustmentPageState();
}

final class _ImageAdjustmentPageState extends State<ImageAdjustmentPage> {
  Uint8List? _output;

  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;

    final style = PhotoEditorStyle(colors);
    // Filter, Tune and Blur already inset their app bars below the status bar.
    const insetByAppBar = EditorSafeArea(top: false);
    final strings = AppLocalizations.of(context)!;
    return ProImageEditor.memory(
      widget.bytes,
      callbacks: ProImageEditorCallbacks(
        onImageEditingComplete: (bytes) async => _output = bytes,
        onCloseEditor: (_) {
          if (!context.mounted) return;
          if (_output?.isEmpty ?? false) {
            showImageEditFailure(context);
            return;
          }
          Navigator.pop(context, _output);
        },
      ),
      configs: ProImageEditorConfigs(
        theme: Theme.of(context),
        i18n: I18n(
          done: widget.avatar ? strings.framePhoto : 'Done',
          cropRotateEditor: const I18nCropRotateEditor(
            bottomNavigationBarText: 'Crop',
          ),
          paintEditor: const I18nPaintEditor(bottomNavigationBarText: 'Draw'),
          tuneEditor: const I18nTuneEditor(bottomNavigationBarText: 'Adjust'),
        ),
        filterEditor: FilterEditorConfigs(
          safeArea: insetByAppBar,
          style: style.filter,
        ),
        tuneEditor: TuneEditorConfigs(
          safeArea: insetByAppBar,
          style: style.tune,
          tuneAdjustmentOptions: photoAdjustments,
        ),
        blurEditor: BlurEditorConfigs(
          safeArea: insetByAppBar,
          style: style.blur,
        ),
        paintEditor: PaintEditorConfigs(style: style.paint),
        cropRotateEditor: CropRotateEditorConfigs(style: style.crop),
        mainEditor: MainEditorConfigs(
          tools: [
            if (!widget.avatar) SubEditorMode.cropRotate,
            SubEditorMode.tune,
            SubEditorMode.filter,
            SubEditorMode.paint,
            SubEditorMode.text,
            SubEditorMode.sticker,
            SubEditorMode.emoji,
            SubEditorMode.blur,
          ],
          widgets: MainEditorWidgets(
            appBar: (editor, stream) => ReactiveAppbar(
              stream: stream,
              builder: (context) => AppBar(
                backgroundColor: colors.cream1,
                foregroundColor: colors.ink0,
                elevation: 0,
                primary: false,
                leading: UiIconButton.plain(
                  icon: UiIconKind.x,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: editor.closeEditor,
                ),
                centerTitle: true,
                titleSpacing: 0,
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: editor.configs.i18n.undo,
                      onPressed: editor.canUndo ? editor.undoAction : null,
                      icon: const Icon(Icons.undo_rounded),
                    ),
                    IconButton(
                      tooltip: editor.configs.i18n.redo,
                      onPressed: editor.canRedo ? editor.redoAction : null,
                      icon: const Icon(Icons.redo_rounded),
                    ),
                  ],
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: Center(
                      child: UiAction.primary(
                        label: editor.configs.i18n.done,
                        size: UiActionSize.small,
                        onPressed: editor.doneEditing,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottomBar: (editor, stream, key) => ReactiveWidget(
              key: key,
              stream: stream,
              builder: (_) => _PhotoTools(editor: editor),
            ),
          ),
          style: MainEditorStyle(
            background: style.canvas,
            appBarColor: colors.ink0,
            appBarBackground: colors.cream1,
            bottomBarColor: colors.ink0,
            bottomBarBackground: colors.cream1,
            uiOverlayStyle: style.overlay,
          ),
        ),
        stickerEditor: StickerEditorConfigs(
          style: StickerEditorStyle(bottomSheetBackgroundColor: colors.cream1),
          builder: (setLayer, scrollController) => _StickerTray(
            controller: scrollController,
            onPick: (sticker) => setLayer(WidgetLayer(widget: sticker)),
          ),
        ),
        imageGeneration: ImageGenerationConfigs(
          allowEmptyEditingCompletion: widget.avatar,
          outputFormat: OutputFormat.png,
          maxOutputSize: const Size.square(2200),
          enableUseOriginalBytes: widget.avatar,
          enableBackgroundGeneration: false,
        ),
      ),
    );
  }
}

final class _StickerTray extends StatelessWidget {
  const _StickerTray({required this.controller, required this.onPick});
  final ScrollController controller;
  final ValueChanged<Widget> onPick;

  static const _labels = [
    'WOW!',
    'LOVE',
    'YES!',
    'NOPE',
    'LOL',
    'OMG',
    'OK!',
    'BRB',
    'THANKS',
    'YAY!',
    'OOF',
    'HEY!',
    '100%',
    'XOXO',
    'OOPS',
    'COOL',
  ];

  @override
  Widget build(BuildContext context) => Material(
    color: UiTheme.of(context).colors.cream1,
    child: GridView.builder(
      controller: controller,
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 108,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: _labels.length,
      itemBuilder: (_, index) {
        final sticker = Transform.rotate(
          angle: index.isEven ? -.12 : .1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const [
                Color(0xff304084),
                Color(0xffc03652),
                Color(0xff167060),
                Color(0xff202027),
              ][index % 4],
              borderRadius: BorderRadius.circular(index.isEven ? 24 : 8),
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: FittedBox(
                child: Text(
                  _labels[index],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ),
          ),
        );
        return Center(
          child: GestureDetector(onTap: () => onPick(sticker), child: sticker),
        );
      },
    ),
  );
}

final class _PhotoTools extends StatelessWidget {
  const _PhotoTools({required this.editor});
  final ProImageEditorState editor;

  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    final labels = editor.configs.i18n;
    final tools = <(String, IconData, VoidCallback)>[
      if (editor.configs.mainEditor.tools.contains(SubEditorMode.cropRotate))
        (
          labels.cropRotateEditor.bottomNavigationBarText,
          Icons.crop_rotate_rounded,
          editor.openCropRotateEditor,
        ),
      (
        labels.tuneEditor.bottomNavigationBarText,
        Icons.tune_rounded,
        editor.openTuneEditor,
      ),
      (
        labels.filterEditor.bottomNavigationBarText,
        Icons.auto_awesome_outlined,
        editor.openFilterEditor,
      ),
      (
        labels.paintEditor.bottomNavigationBarText,
        Icons.gesture_rounded,
        editor.openPaintEditor,
      ),
      (
        labels.textEditor.bottomNavigationBarText,
        Icons.title_rounded,
        editor.openTextEditor,
      ),
      (
        labels.stickerEditor.bottomNavigationBarText,
        Icons.sticky_note_2_outlined,
        editor.openStickerEditor,
      ),
      (
        labels.emojiEditor.bottomNavigationBarText,
        Icons.sentiment_satisfied_alt,
        editor.openEmojiEditor,
      ),
      (
        labels.blurEditor.bottomNavigationBarText,
        Icons.blur_on_rounded,
        editor.openBlurEditor,
      ),
    ];
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < 520 || size.width >= 640;
    return ColoredBox(
      color: colors.cream1,
      child: SizedBox(
        height: compact ? 68 : 136,
        child: GridView.count(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          crossAxisCount: compact ? tools.length : 4,
          mainAxisExtent: 68,
          children: [
            for (final (label, icon, action) in tools)
              UiPressable(
                semanticLabel: label,
                onTap: action,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 24, color: colors.primary),
                    const SizedBox(height: 4),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: UiText.small(label, color: colors.ink0),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
