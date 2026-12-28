import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/direct_messages/cubit/direct_thread_cubit.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/features/direct_messages/widgets/reaction_bar.dart';

class MessageReactionRow extends StatelessWidget {
  const MessageReactionRow({
    super.key,
    required this.message,
    this.readOnly = false,
  });
  final DirectMessage message;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    if (message.reactions.isEmpty) return const SizedBox.shrink();
    final strings = AppLocalizations.of(context)!;
    final busy =
        !readOnly &&
        context.select(
          (DirectThreadCubit cubit) =>
              cubit.state.reactingMessageIds.contains(message.id),
        );
    final locale = MaterialLocalizations.of(context);
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: ReactionBar(
        key: ValueKey(
          message.reactions
              .map(
                (reaction) =>
                    '${reaction.emoji}:${reaction.count}:${reaction.selected}',
              )
              .join('|'),
        ),
        readOnly: readOnly,
        reactions: [
          for (final reaction in message.reactions)
            Reaction(
              label:
                  '${reaction.emoji} ${locale.formatDecimal(reaction.count)}',
              semanticLabel: strings.reactionCount(
                reaction.emoji,
                reaction.count,
              ),
              selected: reaction.selected,
              onPressed: busy || readOnly
                  ? null
                  : () => context.read<DirectThreadCubit>().react(
                      message.id,
                      reaction.emoji,
                    ),
            ),
        ],
      ),
    );
  }
}
