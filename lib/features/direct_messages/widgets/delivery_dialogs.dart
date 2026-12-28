import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

import '../cubit/direct_thread_cubit.dart';

Future<void> pickDelivery(
  BuildContext context,
  TextEditingController controller,
) async {
  final cubit = context.read<DirectThreadCubit>();
  final body = controller.text;
  final now = DateTime.now();
  final day = await showDatePicker(
    context: context,
    firstDate: now,
    lastDate: now.add(const Duration(days: 365)),
  );
  if (day == null || !context.mounted) return;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 5))),
  );
  if (time == null || !context.mounted) return;
  final date = DateTime(day.year, day.month, day.day, time.hour, time.minute);
  final ok = await cubit.schedule(body, date);
  if (!context.mounted) return;
  if (ok && controller.text == body) controller.clear();
  final s = AppLocalizations.of(context)!;
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(ok ? s.scheduledTexts : s.toolFailed)));
}

Future<void> scheduledDialog(BuildContext context) {
  final cubit = context.read<DirectThreadCubit>()..loadScheduled();
  final s = AppLocalizations.of(context)!;
  final local = MaterialLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: UiTheme.of(context).colors.cream1,
    showDragHandle: true,
    builder: (_) => BlocBuilder<DirectThreadCubit, DirectThreadState>(
      bloc: cubit,
      builder: (_, state) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            UiText.h3(s.scheduledTexts),
            UiText.small(s.scheduleHint),
            if (state.toolStatus == ToolStatus.loading)
              const LinearProgressIndicator()
            else if (state.toolStatus == ToolStatus.error)
              UiInlineMessage(
                title: s.toolFailed,
                child: UiAction.quiet(
                  label: s.retry,
                  onPressed: () => cubit.loadScheduled(),
                ),
              )
            else if (state.scheduled.isEmpty)
              UiText.body(s.noScheduled),
            for (final item in state.scheduled)
              ListTile(
                title: UiText.body(item.body),
                subtitle: UiText.small(
                  '${local.formatMediumDate(item.at.toLocal())} · ${local.formatTimeOfDay(TimeOfDay.fromDateTime(item.at.toLocal()))}',
                ),
                trailing: UiIconButton.plain(
                  icon: UiIconKind.x,
                  tooltip: s.cancelDelivery,
                  onPressed: state.toolStatus == ToolStatus.loading
                      ? null
                      : () => cubit.loadScheduled(cancelId: item.id),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

Future<void> languageDialog(BuildContext context, String id, bool voice) async {
  final cubit = context.read<DirectThreadCubit>();
  final s = AppLocalizations.of(context)!;
  final title = voice ? s.transcribeVoice : s.translateText;
  final color = UiTheme.of(context).colors.cream1;
  var target = 'English';
  final consent = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      backgroundColor: color,
      surfaceTintColor: Colors.transparent,
      title: UiText.h3(title),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          UiText.body(s.languageConsent),
          if (!voice)
            UiTextEntry(
              label: s.targetLanguage,
              initialValue: target,
              onChanged: (value) => target = value.trim(),
            ),
        ],
      ),
      actions: [
        UiAction.quiet(
          label: MaterialLocalizations.of(context).cancelButtonLabel,
          onPressed: () => Navigator.pop(dialog),
        ),
        UiAction.primary(
          label: title,
          onPressed: () => Navigator.pop(dialog, true),
        ),
      ],
    ),
  );
  if (consent != true || !context.mounted || cubit.isClosed) return;
  cubit.language(id, target: voice ? null : target);
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialog) => BlocBuilder<DirectThreadCubit, DirectThreadState>(
      bloc: cubit,
      builder: (_, state) => PopScope(
        canPop: state.toolStatus != ToolStatus.loading,
        child: AlertDialog(
          scrollable: true,
          backgroundColor: color,
          surfaceTintColor: Colors.transparent,
          title: UiText.h3(title),
          content: state.toolStatus == ToolStatus.loading
              ? const LinearProgressIndicator()
              : SelectableText(state.languageResult ?? s.toolFailed),
          actions: [
            if (state.toolStatus != ToolStatus.loading)
              UiAction.quiet(
                label: MaterialLocalizations.of(context).closeButtonLabel,
                onPressed: () => Navigator.pop(dialog),
              ),
          ],
        ),
      ),
    ),
  );
}
