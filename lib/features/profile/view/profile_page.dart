import 'package:tsuishin/features/attachments/widgets/avatar_image_adjustment.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/core/storage/avatar_cache.dart';
import 'package:tsuishin/features/profile/cubit/profile_cubit.dart';
import 'package:tsuishin/features/profile/data/profile_repository.dart';
import 'package:tsuishin/features/profile/logic/inline_profile_photo.dart';
import 'package:tsuishin/features/profile/models/profile_details.dart';
import 'package:tsuishin/features/profile/widgets/profile_details_section.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:tsuishin/features/profile/widgets/profile_photo_editor.dart';
import 'package:ui_kit/ui_kit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.repository});
  final ProfileRepository repository;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ProfileCubit(repository)..load(),
    child: _ProfileView(repository: repository),
  );
}

class _ProfileView extends StatefulWidget {
  const _ProfileView({required this.repository});
  final ProfileRepository repository;
  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  final _name = TextEditingController();
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return BlocConsumer<ProfileCubit, ProfileState>(
      listenWhen: (previous, next) =>
          (previous.profile == null && next.profile != null) || next.saved,
      listener: (context, state) {
        if (state.saved) {
          Navigator.of(context).pop();
          return;
        }
        if (state.profile != null && _name.text.isEmpty) {
          _name.text = state.profile!.displayName;
        }
      },
      builder: (context, state) => Scaffold(
        appBar: ChatNavigationBar(
          title: UiText.h3(strings.profile),
          onBack: () => Navigator.of(context).maybePop(),
        ),
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.all(UiTheme.of(context).spacing.sp4),
            children: [
              if (state.profile == null &&
                  state.status == ProfileStatus.loading)
                const UiSkeleton(height: 100),
              if (state.status == ProfileStatus.error)
                UiInlineMessage(
                  title: strings.profileFailed,
                  tone: UiFeedbackTone.danger,
                  child: state.profile == null
                      ? UiAction.quiet(
                          label: strings.retry,
                          onPressed: context.read<ProfileCubit>().load,
                        )
                      : null,
                ),
              if (state.profile case final profile?) ...[
                ProfilePhotoEditor(
                  name: profile.displayName,
                  image: switch (inlineProfilePhoto(profile.avatarUrl)) {
                    final bytes? => MemoryImage(bytes),
                    null =>
                      profile.avatarUrl == null
                          ? null
                          : cachedAvatarImage(context, profile.avatarUrl!),
                  },
                  changeLabel: profile.avatarUrl == null
                      ? strings.addPhoto
                      : strings.changePhoto,
                  removeLabel: strings.removePhoto,
                  busy: state.photoStatus == ProfilePhotoStatus.loading,
                  onChange:
                      state.status == ProfileStatus.loading ||
                          state.photoStatus == ProfilePhotoStatus.loading ||
                          state.cleanupPath != null
                      ? null
                      : () => context.read<ProfileCubit>().changePhoto(
                          adjust: (bytes) => adjustAvatar(context, bytes),
                        ),
                  onRemove:
                      state.status == ProfileStatus.loading ||
                          state.cleanupPath != null
                      ? null
                      : context.read<ProfileCubit>().removePhoto,
                ),
                if (state.photoError case final error?)
                  UiInlineMessage(
                    tone: UiFeedbackTone.danger,
                    title: switch (error) {
                      ProfilePhotoError.invalid => strings.invalidPhoto,
                      ProfilePhotoError.cleanup => strings.photoCleanupFailed,
                      ProfilePhotoError.unavailable => strings.photoFailed,
                    },
                    child: error == ProfilePhotoError.cleanup
                        ? UiAction.quiet(
                            label: strings.retry,
                            onPressed:
                                state.photoStatus == ProfilePhotoStatus.loading
                                ? null
                                : context
                                      .read<ProfileCubit>()
                                      .retryPhotoCleanup,
                          )
                        : null,
                  ),
                SizedBox(height: UiTheme.of(context).spacing.sp4),
                UiTextEntry(
                  label: strings.displayName,
                  controller: _name,
                  enabled:
                      state.status != ProfileStatus.loading &&
                      state.photoStatus != ProfilePhotoStatus.loading,
                  error: state.invalidName ? strings.invalidDisplayName : null,
                ),
                SizedBox(height: UiTheme.of(context).spacing.sp4),
                UiAction.primary(
                  label: strings.saveProfile,
                  isLoading: state.status == ProfileStatus.loading,
                  onPressed: state.photoStatus == ProfilePhotoStatus.loading
                      ? null
                      : () => context.read<ProfileCubit>().save(_name.text),
                ),
                if (widget.repository is ProfileDetailsRepository)
                  ProfileDetailsSection(
                    repository: widget.repository as ProfileDetailsRepository,
                    accountId: profile.id,
                    editable: true,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
