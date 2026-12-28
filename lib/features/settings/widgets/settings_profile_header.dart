import 'package:tsuishin/features/attachments/widgets/avatar_image_adjustment.dart';
import 'package:tsuishin/features/profile/widgets/preview_avatar.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageRoute;
import 'package:tsuishin/core/storage/avatar_cache.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/profile/cubit/profile_cubit.dart';
import 'package:tsuishin/features/profile/data/profile_repository.dart';
import 'package:tsuishin/features/profile/logic/inline_profile_photo.dart';
import 'package:tsuishin/features/profile/view/profile_page.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

class SettingsProfileHeader extends StatelessWidget {
  const SettingsProfileHeader({super.key, required this.repository});
  final ProfileRepository repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ProfileCubit(repository)..load(),
    child: _SettingsProfileContent(repository: repository),
  );
}

class _SettingsProfileContent extends StatelessWidget {
  const _SettingsProfileContent({required this.repository});
  final ProfileRepository repository;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = UiTheme.of(context).colors;
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        if (profile == null) {
          return state.status == ProfileStatus.error
              ? UiInlineMessage(
                  title: strings.profileFailed,
                  tone: UiFeedbackTone.danger,
                  child: UiAction.quiet(
                    label: strings.retry,
                    onPressed: context.read<ProfileCubit>().load,
                  ),
                )
              : const UiSkeleton(height: 120);
        }
        final bytes = inlineProfilePhoto(profile.avatarUrl);
        final ImageProvider<Object>? image = bytes != null
            ? MemoryImage(bytes)
            : profile.avatarUrl == null
            ? null
            : cachedAvatarImage(context, profile.avatarUrl!);
        final busy = state.photoStatus == ProfilePhotoStatus.loading;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UiSurface(
              variant: UiSurfaceVariant.row,
              child: Row(
                children: [
                  Stack(
                    children: [
                      PreviewAvatar(
                        name: profile.displayName,
                        image: image,
                        size: 76,
                      ),
                      PositionedDirectional(
                        bottom: 0,
                        end: 0,
                        child: UiIconButton(
                          icon: UiIconKind.camera,
                          tooltip: strings.changePhoto,
                          isLoading: busy,
                          size: 38,
                          onPressed: busy || state.cleanupPath != null
                              ? null
                              : () => context.read<ProfileCubit>().changePhoto(
                                  adjust: (bytes) =>
                                      adjustAvatar(context, bytes),
                                ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: UiPressable(
                      onTap: () async {
                        final cubit = context.read<ProfileCubit>();
                        await Navigator.of(context).push<void>(
                          CupertinoPageRoute(
                            builder: (_) => ProfilePage(repository: repository),
                          ),
                        );
                        if (!cubit.isClosed) await cubit.load();
                      },
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                UiText.h3(profile.displayName),
                                UiText.body(
                                  strings.myProfile,
                                  color: colors.ink2,
                                ),
                              ],
                            ),
                          ),
                          UiIcon(kind: UiIconKind.right, color: colors.ink3),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (state.photoError case final error?)
              UiInlineMessage(
                title: switch (error) {
                  ProfilePhotoError.invalid => strings.invalidPhoto,
                  ProfilePhotoError.cleanup => strings.photoCleanupFailed,
                  ProfilePhotoError.unavailable => strings.photoFailed,
                },
                tone: UiFeedbackTone.danger,
                child: error == ProfilePhotoError.cleanup
                    ? UiAction.quiet(
                        label: strings.retry,
                        onPressed: busy
                            ? null
                            : context.read<ProfileCubit>().retryPhotoCleanup,
                      )
                    : null,
              ),
          ],
        );
      },
    );
  }
}
