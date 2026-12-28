import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/features/presence/cubit/presence_cubit.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/core/storage/avatar_cache.dart';
import 'package:tsuishin/features/presence/data/presence_repository.dart';
import 'package:tsuishin/features/presence/widgets/presence_scope.dart';
import 'package:tsuishin/features/direct_messages/logic/message_draft.dart';
import 'package:tsuishin/features/profile/data/profile_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/app/app_theme_data.dart';
import 'package:tsuishin/features/settings/data/appearance_repository.dart';
import 'package:tsuishin/features/settings/cubit/appearance_cubit.dart';
import 'package:tsuishin/features/settings/models/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoApp, CupertinoThemeData, CupertinoPage;
import 'package:tsuishin/features/authentication/cubit/authentication_cubit.dart';
import 'package:tsuishin/features/authentication/data/authentication_repository.dart';
import 'package:tsuishin/features/login/view/login_page.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/view/inbox_page.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

class TsuishinApp extends StatelessWidget {
  const TsuishinApp({
    super.key,
    this.repository,
    this.directMessages,
    this.profiles,
    this.retryStartup,
    this.starting = false,
    this.appearance,
    this.presence,
    this.attachments,
    this.avatarCache,
  });

  final AuthenticationRepository? repository;
  final DirectMessageRepositoryFactory? directMessages;
  final ProfileRepositoryFactory? profiles;
  final VoidCallback? retryStartup;
  final bool starting;
  final AppearanceCubit? appearance;
  final PresenceRepositoryFactory? presence;
  final AttachmentRepository? attachments;
  final AvatarCacheFactory? avatarCache;

  @override
  Widget build(BuildContext context) {
    final supplied = appearance;
    if (supplied != null) {
      return BlocProvider<AppearanceCubit>.value(
        value: supplied,
        child: _ThemedApp(app: this),
      );
    }
    return BlocProvider(
      create: (_) => AppearanceCubit(const AppearanceRepository()),
      child: _ThemedApp(app: this),
    );
  }
}

class _ThemedApp extends StatelessWidget {
  const _ThemedApp({required this.app});
  final TsuishinApp app;

  @override
  Widget build(BuildContext context) {
    final preference = context.watch<AppearanceCubit>().state;
    final appearance = preference.theme;
    final useDark =
        appearance == AppTheme.system &&
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final accent = preference.accent.argb;
    final effective = useDark
        ? (accent == null
              ? paperDarkTheme
              : paperDarkTheme.withAccent(Color(accent)))
        : appThemeData(appearance, accent: preference.accent);
    final brightness = effective.colors.cream0.computeLuminance() < .5
        ? Brightness.dark
        : Brightness.light;
    final auth = app.repository;
    return CupertinoApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: CupertinoThemeData(
        primaryColor: effective.colors.primary,
        brightness: brightness,
      ),
      builder: (context, child) {
        final material = _materialTheme(effective, brightness);
        return Theme(
          data: material,
          child: DefaultTextStyle(
            style: material.textTheme.bodyMedium!,
            child: UiTheme(
              data: effective,
              child: MessageColors(
                indigo:
                    appearance == AppTheme.system ||
                    appearance == AppTheme.paper,
                outgoing: outgoingMessageColor(
                  appearance,
                  effective,
                  useDark: useDark,
                ),
                child: Actions(
                  actions: {
                    EditableTextTapOutsideIntent:
                        CallbackAction<EditableTextTapOutsideIntent>(
                          onInvoke: (intent) {
                            intent.focusNode.unfocus();
                            return null;
                          },
                        ),
                  },
                  child: child!,
                ),
              ),
            ),
          ),
        );
      },
      home: app.starting
          ? const _LoadingPage()
          : auth == null
          ? _StartupPage(retry: app.retryStartup)
          : BlocProvider(
              create: (_) => AuthenticationCubit(auth),
              child: _SessionPage(
                directMessages: app.directMessages,
                profiles: app.profiles,
                presence: app.presence,
                attachments: app.attachments,
                avatarCache: app.avatarCache,
              ),
            ),
    );
  }

  ThemeData _materialTheme(UiThemeData theme, Brightness brightness) {
    final colors = theme.colors;
    return ThemeData(
      fontFamilyFallback: const ['CrackingFaceFallback'],
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.primary,
        primary: colors.primaryFill,
        onPrimary: colors.onPrimary,
        brightness: brightness,
        surface: colors.cream0,
        onSurface: colors.ink0,
      ),
    );
  }
}

class _LoadingPage extends StatelessWidget {
  const _LoadingPage();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: UiLoadingIndicator(size: 28)));
}

class _StartupPage extends StatelessWidget {
  const _StartupPage({this.retry});

  final VoidCallback? retry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: UiText.h3(strings.setupTitle)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(UiTheme.of(context).spacing.sp6),
          children: [
            UiInlineMessage(
              title: retry == null
                  ? strings.setupInstructions
                  : strings.startupFailed,
              tone: UiFeedbackTone.danger,
            ),
            if (retry != null)
              UiAction.secondary(
                label: strings.retry,
                size: UiActionSize.large,
                onPressed: retry,
              ),
          ],
        ),
      ),
    );
  }
}

class _SessionPage extends StatelessWidget {
  const _SessionPage({
    required this.directMessages,
    this.profiles,
    this.presence,
    this.attachments,
    this.avatarCache,
  });

  final DirectMessageRepositoryFactory? directMessages;
  final ProfileRepositoryFactory? profiles;
  final PresenceRepositoryFactory? presence;
  final AttachmentRepository? attachments;
  final AvatarCacheFactory? avatarCache;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthenticationCubit>().state;
    if (!state.hasRestored) {
      return state.status == AuthenticationStatus.error
          ? _StartupPage(retry: context.read<AuthenticationCubit>().restore)
          : const _LoadingPage();
    }
    final navigator = Navigator(
      key: ValueKey(state.accountId),
      pages: [
        CupertinoPage<void>(
          child: state.accountId == null
              ? const LoginPage()
              : directMessages == null
              ? const _SignedInPage()
              : presence == null
              ? InboxPage(
                  createRepository: directMessages!,
                  profiles: profiles,
                  accountId: state.accountId!,
                  attachments: attachments,
                )
              : BlocProvider(
                  key: ValueKey('presence-${state.accountId}'),
                  create: (_) => PresenceCubit(
                    presence!(state.accountId!),
                    MessageDraft.prepare('session')!.id,
                  )..start(),
                  child: PresenceLifecycle(
                    child: InboxPage(
                      createRepository: directMessages!,
                      profiles: profiles,
                      accountId: state.accountId!,
                      attachments: attachments,
                    ),
                  ),
                ),
        ),
      ],
      onDidRemovePage: (_) {},
    );
    final accountId = state.accountId;
    final createCache = avatarCache;
    if (accountId == null || createCache == null) return navigator;
    return AvatarCacheScope(
      key: ValueKey(accountId),
      create: () => createCache(accountId),
      child: navigator,
    );
  }
}

class _SignedInPage extends StatelessWidget {
  const _SignedInPage();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final auth = context.watch<AuthenticationCubit>();
    return Scaffold(
      appBar: AppBar(title: UiText.h3(strings.appName)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(UiTheme.of(context).spacing.sp6),
          children: [
            UiText.body(strings.signedIn),
            if (auth.state.status == AuthenticationStatus.error)
              UiInlineMessage(
                title: strings.authFailed,
                tone: UiFeedbackTone.danger,
              ),
            UiAction.secondary(
              label: strings.signOut,
              isLoading: auth.state.status == AuthenticationStatus.loading,
              size: UiActionSize.large,
              onPressed: auth.state.status == AuthenticationStatus.loading
                  ? null
                  : auth.signOut,
            ),
          ],
        ),
      ),
    );
  }
}
