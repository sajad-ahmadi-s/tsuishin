import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:tsuishin/features/presence/cubit/presence_cubit.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/features/presence/widgets/last_seen_label.dart';
import 'package:tsuishin/features/presence/models/presence.dart';

final class DirectChatTitle extends StatelessWidget {
  const DirectChatTitle({
    super.key,
    required this.name,
    required this.presence,
    this.centered = false,
  });
  final String name;
  final PresenceCubit? presence;
  final bool centered;
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    if (presence == null) {
      return ChatTitle(
        name: name,
        centered: centered,
        status: strings.presenceUnavailable,
      );
    }
    return BlocBuilder<PresenceCubit, PresenceState>(
      bloc: presence,
      builder: (context, presenceState) {
        final snapshot = presenceState.snapshot;
        final last = snapshot.lastSeen?.toLocal();
        return ChatTitle(
          name: name,
          centered: centered,
          online: snapshot.kind == PresenceKind.online,
          status: switch (snapshot.kind) {
            PresenceKind.online => strings.presenceOnline,
            PresenceKind.hidden => strings.presenceHiddenStatus,
            PresenceKind.lastSeen when last != null => lastSeenLabel(
              strings,
              last,
              DateTime.now(),
            ),
            _ => strings.presenceUnavailable,
          },
        );
      },
    );
  }
}
