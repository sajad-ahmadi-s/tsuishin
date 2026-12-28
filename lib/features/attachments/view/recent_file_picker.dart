import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/attachments/logic/attachment_size.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';
import 'package:tsuishin/features/profile/models/shared_attachments.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

/// The file tab keeps the selection and caption in the attachment sheet.
final class RecentFilePicker extends StatefulWidget {
  const RecentFilePicker({
    super.key,
    this.cached,
    required this.loadRecent,
    required this.selected,
    required this.busy,
    this.scrollController,

    required this.onPick,
    required this.onRecent,
    required this.onRemove,
    required this.onSend,
  });

  final List<SharedAttachment>? cached;
  final Future<List<SharedAttachment>> Function() loadRecent;
  final List<PickedAttachment> selected;
  final bool busy;
  final ScrollController? scrollController;

  final VoidCallback onPick;
  final ValueChanged<SharedAttachment> onRecent;
  final ValueChanged<int> onRemove;
  final ValueChanged<String> onSend;

  @override
  State<RecentFilePicker> createState() => _RecentFilePickerState();
}

final class _RecentFilePickerState extends State<RecentFilePicker> {
  late final Future<List<SharedAttachment>> _recent = widget.loadRecent();
  final _caption = TextEditingController();

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            controller: widget.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              if (widget.selected.isNotEmpty) ...[
                for (var i = 0; i < widget.selected.length; i++) ...[
                  if (i > 0) const UiHairline(inset: 32),
                  _FileRow(
                    name: widget.selected[i].name,
                    size: widget.selected[i].bytes.length,
                    trailing: UiIconButton.plain(
                      icon: UiIconKind.x,
                      tooltip: strings.attachClose,
                      onPressed: () => widget.onRemove(i),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
              ],
              UiSurface(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: UiPressable(
                  onTap: widget.busy ? null : widget.onPick,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    child: Row(
                      spacing: 14,
                      children: [
                        UiIcon(
                          kind: UiIconKind.folder,
                          size: 26,
                          color: UiTheme.of(context).colors.primary,
                        ),
                        Expanded(
                          child: Text(
                            strings.selectFromFiles,
                            style: TextStyle(
                              fontSize: 16,
                              color: UiTheme.of(context).colors.ink0,
                            ),
                          ),
                        ),
                        UiIcon(
                          kind: UiIconKind.right,
                          color: UiTheme.of(context).colors.ink3,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FutureBuilder<List<SharedAttachment>>(
                initialData: widget.cached,
                future: _recent,
                builder: (context, snapshot) {
                  if (snapshot.hasError && (widget.cached?.isEmpty ?? true)) {
                    return UiText.small(strings.sharedFailed);
                  }
                  final files = snapshot.data ?? widget.cached;
                  if (files == null) {
                    return const SizedBox(
                      height: 64,
                      child: UiSkeleton(height: 48),
                    );
                  }
                  if (files.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (snapshot.hasError) UiText.small(strings.sharedFailed),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8, left: 4),
                        child: UiText.body(strings.recentlySentFiles),
                      ),
                      UiSurface(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Column(
                          children: [
                            for (final (index, file) in files.indexed) ...[
                              if (index > 0) const UiHairline(inset: 48),
                              UiPressable(
                                onTap: widget.busy
                                    ? null
                                    : () => widget.onRecent(file),
                                child: _FileRow(
                                  name: file.attachment.fileName,
                                  size: file.attachment.sizeBytes,
                                  date: MaterialLocalizations.of(context)
                                      .formatMediumDate(file.sentAt.toLocal()),
                                  audio: file.attachment.contentType.startsWith(
                                    'audio/',
                                  ),
                                  trailing: UiIcon(
                                    kind: UiIconKind.right,
                                    color: UiTheme.of(context).colors.ink3,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        if (widget.selected.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Material(
                    type: MaterialType.transparency,
                    child: UiTextEntry(
                      controller: _caption,
                      placeholder: strings.attachmentCaption,
                      minLines: 1,
                      maxLines: 4,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                UiIconButton(
                  icon: UiIconKind.send,
                  tooltip: strings.sendMessage,
                  active: true,
                  size: 48,
                  onPressed: widget.busy
                      ? null
                      : () => widget.onSend(_caption.text.trim()),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

final class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.name,
    required this.size,
    this.audio = false,
    this.date,
    this.trailing,
  });
  final String name;
  final int size;
  final bool audio;
  final String? date;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: audio
                ? UiTheme.of(context).colors.aiTint
                : UiTheme.of(context).colors.terracottaTint,
            borderRadius: BorderRadius.circular(8),
          ),
          child: UiIcon(
            size: 25,
            kind: audio ? UiIconKind.activity : UiIconKind.doc,
            color: audio
                ? UiTheme.of(context).colors.primary
                : UiTheme.of(context).colors.terracotta,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UiText.body(name, maxLines: 1, overflow: TextOverflow.ellipsis),
              UiText.caption(
                [?date, attachmentSizeLabel(size)].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    ),
  );
}
