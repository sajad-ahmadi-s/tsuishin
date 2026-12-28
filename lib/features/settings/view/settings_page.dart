import '../../direct_messages/cubit/inbox_cubit.dart';

import 'package:tsuishin/app/app_theme_data.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/app/widgets/branding/paper_background.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageRoute;
import 'package:tsuishin/app/widgets/messaging/message_bubble.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/presence/cubit/presence_cubit.dart';
import 'package:tsuishin/features/presence/models/presence.dart';
import 'package:tsuishin/features/profile/data/profile_repository.dart';
import 'package:tsuishin/features/profile/view/profile_page.dart';
import 'package:tsuishin/features/settings/cubit/appearance_cubit.dart';
import 'package:tsuishin/features/settings/models/app_accent.dart';
import 'package:tsuishin/features/settings/models/app_theme.dart';
import 'package:tsuishin/features/settings/widgets/settings_profile_header.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:ui_kit/ui_kit.dart';

enum SettingsSection { theme, accent, presence }

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    this.profile,
    this.presence,
    this.embedded = false,
    this.onSignOut,
    this.section,
  });
  final SettingsSection? section;
  final bool embedded;
  final VoidCallback? onSignOut;
  final PresenceCubit? presence;
  final ProfileRepository? profile;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final cubit = context.watch<AppearanceCubit>();
    final state = cubit.state;
    if (embedded) {
      return _SettingsOverview(
        profile: profile,
        presence: presence,
        onSignOut: onSignOut,
      );
    }
    return Scaffold(
      appBar: ChatNavigationBar(
        title: UiText.h3(switch (section) {
          SettingsSection.theme => strings.theme,
          SettingsSection.accent => strings.accentColor,
          SettingsSection.presence => strings.presencePrivacy,
          null => strings.settings,
        }),
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(UiTheme.of(context).spacing.sp4),
          children: [
            if (section == SettingsSection.theme ||
                section == SettingsSection.accent)
              const _AppearancePreview(),
            if (profile != null)
              UiAction.secondary(
                label: strings.profile,
                onPressed: () => Navigator.of(context).push(
                  CupertinoPageRoute<void>(
                    builder: (_) => ProfilePage(repository: profile!),
                  ),
                ),
              ),
            SizedBox(height: UiTheme.of(context).spacing.sp4),
            if (section == null || section == SettingsSection.theme)
              UiSurface(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final theme in AppTheme.values) ...[
                      if (theme.index > 0) const UiHairline(inset: 52),
                      _AppearanceChoice(
                        label: theme == AppTheme.system
                            ? strings.systemTheme
                            : theme.label,
                        color: appThemeData(theme).colors.cream0,
                        system: theme == AppTheme.system,
                        selected: state.theme == theme,
                        onTap: state.status == AppearanceStatus.loading
                            ? null
                            : () => cubit.select(theme),
                      ),
                    ],
                  ],
                ),
              ),
            if (section == null) const SizedBox(height: 16),
            if (section == null || section == SettingsSection.accent)
              UiSurface(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final accent in AppAccent.values) ...[
                      if (accent.index > 0) const UiHairline(inset: 52),
                      _AppearanceChoice(
                        label: _accentLabel(accent, strings),
                        round: true,
                        color: accent.argb == null
                            ? (state.theme == AppTheme.system &&
                                          MediaQuery.platformBrightnessOf(
                                                context,
                                              ) ==
                                              Brightness.dark
                                      ? paperDarkTheme
                                      : appThemeData(state.theme))
                                  .colors
                                  .primary
                            : Color(accent.argb!),
                        selected: state.accent == accent,
                        onTap: state.status == AppearanceStatus.loading
                            ? null
                            : () => cubit.selectAccent(accent),
                      ),
                    ],
                  ],
                ),
              ),
            if (presence != null &&
                (section == null || section == SettingsSection.presence)) ...[
              SizedBox(height: UiTheme.of(context).spacing.sp4),
              BlocBuilder<PresenceCubit, PresenceState>(
                bloc: presence!,
                builder: (context, presenceState) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    UiSelect(
                      label: strings.presencePrivacy,
                      value: presenceState.visibility.name,
                      enabled: presenceState.status != PresenceStatus.loading,
                      options: [
                        UiSelectOption(
                          value: PresenceVisibility.hidden.name,
                          label: strings.presenceHidden,
                        ),
                        UiSelectOption(
                          value: PresenceVisibility.contacts.name,
                          label: strings.presenceContacts,
                        ),
                      ],
                      onChanged: (value) => presence!.setVisibility(
                        PresenceVisibility.values.byName(value),
                      ),
                    ),
                    UiText.small(strings.presencePrivacyDescription),
                    if (presenceState.status == PresenceStatus.error)
                      UiInlineMessage(
                        title: strings.presenceSettingsFailed,
                        tone: UiFeedbackTone.danger,
                        child: UiAction.quiet(
                          label: strings.retry,
                          onPressed: presence!.retry,
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if (onSignOut != null) ...[
              SizedBox(height: UiTheme.of(context).spacing.sp4),
              UiAction.secondary(
                label: strings.signOut,
                leadingIcon: UiIconKind.logout,
                onPressed: onSignOut,
              ),
            ],
            if (state.status == AppearanceStatus.error)
              UiInlineMessage(
                title: strings.appearanceSaveFailed,
                tone: UiFeedbackTone.danger,
                child: UiAction.quiet(
                  label: strings.retry,
                  onPressed: cubit.retry,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SettingsOverview extends StatelessWidget {
  const _SettingsOverview({this.profile, this.presence, this.onSignOut});

  final ProfileRepository? profile;
  final PresenceCubit? presence;
  final VoidCallback? onSignOut;

  void _open(BuildContext context, SettingsSection section) {
    Navigator.of(context).push<void>(
      CupertinoPageRoute(
        builder: (_) => SettingsPage(section: section, presence: presence),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = UiTheme.of(context).colors;
    final inbox = context.watch<InboxCubit?>();
    final appearance = context.watch<AppearanceCubit>().state;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            16 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            Text(
              strings.settings,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: colors.ink0,
              ),
            ),
            if (profile case final repository?) ...[
              const SizedBox(height: 16),
              SettingsProfileHeader(repository: repository),
            ],
            const SizedBox(height: 20),
            UiSurface(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _SettingsRow(
                    title: strings.theme,
                    value: appearance.theme == AppTheme.system
                        ? strings.systemTheme
                        : appearance.theme.label,

                    onPressed: () => _open(context, SettingsSection.theme),
                  ),
                  const UiHairline(inset: 16),
                  _SettingsRow(
                    title: strings.accentColor,
                    value: _accentLabel(appearance.accent, strings),

                    onPressed: () => _open(context, SettingsSection.accent),
                  ),
                  if (inbox != null && inbox.supportsPush) ...[
                    const UiHairline(inset: 16),
                    _SettingsRow(
                      title: strings.pushTitle,
                      value: inbox.state.pushBusy
                          ? '…'
                          : inbox.state.pushEnabled
                          ? strings.pushOn
                          : strings.pushOff,
                      onPressed: () => inbox.setPush(!inbox.state.pushEnabled),
                    ),
                    if (inbox.state.pushError)
                      UiInlineMessage(
                        title: strings.pushFailed,
                        tone: UiFeedbackTone.danger,
                      ),
                  ],
                  if (presence != null) ...[
                    const UiHairline(inset: 16),
                    _SettingsRow(
                      title: strings.presencePrivacy,

                      onPressed: () => _open(context, SettingsSection.presence),
                    ),
                  ],
                ],
              ),
            ),
            if (onSignOut != null) ...[
              const SizedBox(height: 20),
              _SettingsRow(
                standalone: true,
                title: strings.signOut,

                onPressed: onSignOut!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    this.standalone = false,
    required this.title,
    this.value,
    required this.onPressed,
  });

  final String title;
  final bool standalone;
  final String? value;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => UiPressable(
    onTap: onPressed,
    child: standalone
        ? UiSurface(
            variant: UiSurfaceVariant.row,
            child: UiText.body(
              title,
              color: UiTheme.of(context).colors.terracotta,
            ),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
            child: Row(
              spacing: 8,
              children: [
                Expanded(child: UiText.body(title)),
                if (value != null)
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: UiText.body(
                        value!,
                        color: UiTheme.of(context).colors.ink2,
                        textAlign: TextAlign.end,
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
  );
}

class _AppearancePreview extends StatelessWidget {
  const _AppearancePreview();
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            const Positioned.fill(child: PaperBackground()),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 36),
              child: Column(
                spacing: 12,
                children: [
                  MessageBubble(
                    body: Text(strings.previewQuestion),
                    timestamp: '9:41',
                    outgoing: false,
                  ),
                  MessageBubble(
                    body: Text(strings.previewAnswer),
                    timestamp: '9:42',
                    outgoing: true,
                    status: MessageStatus.read,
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

String _accentLabel(AppAccent accent, AppLocalizations strings) =>
    switch (accent) {
      AppAccent.themeDefault => strings.themeAccent,
      AppAccent.blue => strings.accentBlue,
      AppAccent.teal => strings.accentTeal,
      AppAccent.green => strings.accentGreen,
      AppAccent.amber => strings.accentAmber,
      AppAccent.coral => strings.accentCoral,
      AppAccent.rose => strings.accentRose,
      AppAccent.violet => strings.accentViolet,
    };

class _AppearanceChoice extends StatelessWidget {
  const _AppearanceChoice({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
    this.round = false,
    this.system = false,
  });
  final String label;
  final Color color;
  final bool selected, round, system;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: UiPressable(
        enabled: onTap != null,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            spacing: 12,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(round ? 12 : 5),
                  border: Border.all(color: colors.cream2),
                  gradient: system
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          stops: const [.5, .5],
                          colors: [
                            paperLight.colors.cream0,
                            paperDarkTheme.colors.cream0,
                          ],
                        )
                      : null,
                ),
                child: const SizedBox.square(dimension: 24),
              ),
              Expanded(child: UiText.body(label)),
              if (selected)
                UiIcon(kind: UiIconKind.check, color: colors.primary, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
