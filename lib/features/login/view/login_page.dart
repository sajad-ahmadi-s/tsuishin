import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:tsuishin/app/widgets/branding/paper_background.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/authentication/cubit/authentication_cubit.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/app/widgets/branding/postscript_logo.dart';
import 'package:tsuishin/app/widgets/branding/tsuishin_wordmark.dart';
import 'package:ui_kit/ui_kit.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) => const LoginView();
}

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final state = context.watch<AuthenticationCubit>().state;
    final busy = state.status == AuthenticationStatus.loading;
    final spacing = UiTheme.of(context).spacing;
    final cubit = context.read<AuthenticationCubit>();
    final register = state.registering;
    final form = SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(spacing.sp2),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: EdgeInsets.all(spacing.sp4),
              child: AutofillGroup(
                onDisposeAction: AutofillContextAction.cancel,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: spacing.sp4,
                  children: [
                    const Center(child: PostscriptLogo(size: 132)),
                    Center(
                      child: SizedBox(
                        width: 142,
                        child: TsuishinWordmark(semanticLabel: strings.appName),
                      ),
                    ),
                    UiText.body(
                      strings.loginTagline,
                      textAlign: TextAlign.center,
                    ),
                    UiSegmentedChoice(
                      filled: true,
                      options: [
                        UiSegmentedChoiceOption(
                          value: 'login',
                          label: strings.loginMode,
                        ),
                        UiSegmentedChoiceOption(
                          value: 'register',
                          label: strings.register,
                        ),
                      ],
                      value: register ? 'register' : 'login',
                      enabled: !busy,
                      onChanged: (value) {
                        if ((value == 'register') == register) return;
                        _password.clear();
                        cubit.selectMode(value == 'register');
                      },
                    ),
                    if (register)
                      UiTextEntry(
                        label: strings.displayName,
                        controller: _name,
                        autofillHints: const [AutofillHints.name],
                        enabled: !busy,
                      ),
                    UiTextEntry(
                      key: const ValueKey('email'),
                      label: strings.email,
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: register
                          ? const [AutofillHints.email]
                          : const [AutofillHints.username],
                      enabled: !busy,
                    ),
                    UiPasswordEntry(
                      key: ValueKey(register),
                      autofillHints: register
                          ? const [AutofillHints.newPassword]
                          : const [AutofillHints.password],
                      label: strings.password,
                      controller: _password,
                      enabled: !busy,
                      showPasswordLabel: strings.showPassword,
                      hidePasswordLabel: strings.hidePassword,
                    ),
                    if (state.confirmationPending)
                      Semantics(
                        liveRegion: true,
                        child: UiInlineMessage(
                          title:
                              !kReleaseMode &&
                                  const bool.fromEnvironment('TSUISHIN_DEMO')
                              ? strings.demoConfirmation
                              : strings.confirmEmail,
                        ),
                      ),
                    if (state.status == AuthenticationStatus.error)
                      Semantics(
                        liveRegion: true,
                        child: UiInlineMessage(
                          title: state.invalidRegistration
                              ? strings.invalidRegistration
                              : register
                              ? strings.registerFailed
                              : strings.authFailed,
                          tone: UiFeedbackTone.danger,
                        ),
                      ),
                    UiAction.primary(
                      label: register ? strings.createAccount : strings.signIn,
                      isLoading: busy,
                      size: UiActionSize.large,
                      onPressed: busy
                          ? null
                          : register
                          ? () => cubit.register(
                              _name.text,
                              _email.text,
                              _password.text,
                            )
                          : () => cubit.signIn(_email.text, _password.text),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return BlocListener<AuthenticationCubit, AuthenticationState>(
      listenWhen: (old, next) =>
          !old.confirmationPending && next.confirmationPending,
      listener: (_, _) => _password.clear(),
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [const PaperBackground(), form],
        ),
      ),
    );
  }
}
