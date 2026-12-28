import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoDatePicker,
        CupertinoDatePickerMode,
        CupertinoButton,
        showCupertinoModalPopup;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/profile/cubit/profile_details_cubit.dart';
import 'package:tsuishin/features/profile/models/profile_details.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

class ProfileDetailsSection extends StatelessWidget {
  const ProfileDetailsSection({
    super.key,
    required this.repository,
    required this.accountId,
    this.editable = false,
  });

  final ProfileDetailsRepository repository;
  final String accountId;
  final bool editable;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ProfileDetailsCubit(repository, accountId)..load(),
    child: _ProfileDetailsContent(editable: editable),
  );
}

class _ProfileDetailsContent extends StatelessWidget {
  const _ProfileDetailsContent({required this.editable});
  final bool editable;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final spacing = UiTheme.of(context).spacing;
    final cubit = context.watch<ProfileDetailsCubit>();
    final state = cubit.state;
    final details = state.details;
    final busy = state.status == ProfileDetailsStatus.loading;
    if (details == null) {
      if (state.status == ProfileDetailsStatus.error) {
        return UiInlineMessage(
          title: strings.profileDetailsFailed,
          tone: UiFeedbackTone.danger,
          child: UiAction.quiet(label: strings.retry, onPressed: cubit.load),
        );
      }
      return const UiSkeletonGroup(
        child: Column(
          children: [
            UiSkeleton(height: 44),
            SizedBox(height: 8),
            UiSkeleton(height: 44),
          ],
        ),
      );
    }
    if (!editable &&
        details.email == null &&
        details.birthDate == null &&
        (details.bio == null || details.bio!.isEmpty)) {
      return const SizedBox.shrink();
    }
    final date = details.birthDate;
    final dateLabel = date == null
        ? strings.profileChooseBirthday
        : MaterialLocalizations.of(context).formatMediumDate(date);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: spacing.sp6),
        UiText.h3(strings.profileDetails),
        SizedBox(height: spacing.sp2),
        if (details.email case final email?)
          SizedBox(
            width: double.infinity,
            child: UiListItem(
              decorated: false,
              title: email,
              subtitle: strings.profileEmail,
              icon: UiIconKind.mail,
              iconColor: UiTheme.of(context).colors.ink2,
            ),
          ),
        if (editable)
          UiToggle(
            activeColor: UiTheme.of(context).colors.ink2,
            value: details.shareEmail,
            label: strings.profileShareEmail,
            enabled: !busy,
            onChanged: (value) =>
                cubit.update(details.copyWith(shareEmail: value)),
          ),
        if (editable) ...[
          const SizedBox(height: 8),
          UiAction.secondary(
            label: dateLabel,
            foregroundColor: UiTheme.of(context).colors.ink0,
            leadingIcon: UiIconKind.calendar,
            onPressed: busy
                ? null
                : () async {
                    final picked = await _pickBirthday(context, date);
                    if (picked != null && !cubit.isClosed) {
                      cubit.update(details.copyWith(birthDate: picked));
                    }
                  },
          ),
          if (date != null)
            UiAction.quiet(
              label: strings.profileClearBirthday,
              foregroundColor: UiTheme.of(context).colors.ink1,
              onPressed: busy
                  ? null
                  : () => cubit.update(details.copyWith(clearBirthDate: true)),
            ),
          UiToggle(
            activeColor: UiTheme.of(context).colors.ink2,
            value: details.shareBirthDate,
            label: strings.profileShareBirthday,
            enabled: !busy,
            onChanged: (value) =>
                cubit.update(details.copyWith(shareBirthDate: value)),
          ),
          const SizedBox(height: 8),
          UiTextEntry(
            label: strings.profileBio,
            initialValue: details.bio ?? '',
            enabled: !busy,
            maxLines: 3,
            onChanged: (value) => cubit.update(details.copyWith(bio: value)),
          ),
          UiToggle(
            activeColor: UiTheme.of(context).colors.ink2,
            value: details.shareBio,
            label: strings.profileShareBio,
            enabled: !busy,
            onChanged: (value) =>
                cubit.update(details.copyWith(shareBio: value)),
          ),
          if (state.status == ProfileDetailsStatus.invalid)
            UiInlineMessage(
              title: strings.profileDetailsInvalid,
              tone: UiFeedbackTone.danger,
            ),
          if (state.status == ProfileDetailsStatus.error)
            UiInlineMessage(
              title: strings.profileDetailsFailed,
              tone: UiFeedbackTone.danger,
            ),
          if (state.status == ProfileDetailsStatus.saved)
            UiInlineMessage(
              title: strings.profileDetailsSaved,
              tone: UiFeedbackTone.success,
            ),
          const SizedBox(height: 12),
          UiAction.secondary(
            label: strings.profileSaveDetails,
            foregroundColor: UiTheme.of(context).colors.ink0,
            isLoading: busy,
            onPressed: cubit.save,
          ),
        ] else ...[
          if (details.email != null && (date != null || details.bio != null))
            const UiHairline(inset: 64),
          if (date != null)
            UiListItem(
              decorated: false,
              title: dateLabel,
              subtitle: strings.profileBirthday,
              icon: UiIconKind.calendar,
              iconColor: UiTheme.of(context).colors.ink2,
            ),
          if (date != null && details.bio != null) const UiHairline(inset: 64),
          if (details.bio case final bio?)
            UiListItem(
              decorated: false,
              title: bio,
              subtitle: strings.profileBio,
              icon: UiIconKind.book,
              iconColor: UiTheme.of(context).colors.ink2,
            ),
        ],
      ],
    );
  }
}

Future<DateTime?> _pickBirthday(BuildContext context, DateTime? current) {
  final today = DateUtils.dateOnly(DateTime.now());
  final start = DateTime(1900);
  final initial =
      current != null && !current.isBefore(start) && !current.isAfter(today)
      ? current
      : DateTime(2000);
  var selected = initial;
  final labels = MaterialLocalizations.of(context);
  final title = AppLocalizations.of(context)!.profileBirthday;
  return showCupertinoModalPopup<DateTime>(
    context: context,
    builder: (sheet) => ColoredBox(
      color: UiTheme.of(sheet).colors.cream1,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CupertinoButton(
                  onPressed: () => Navigator.pop(sheet),
                  child: Text(labels.cancelButtonLabel),
                ),
                Flexible(child: UiText.h3(title)),
                CupertinoButton(
                  onPressed: () => Navigator.pop(sheet, selected),
                  child: Text(labels.okButtonLabel),
                ),
              ],
            ),
            Flexible(
              child: SizedBox(
                height: 216,
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  minimumDate: start,
                  maximumDate: today,
                  initialDateTime: initial,
                  onDateTimeChanged: (value) => selected = value,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
