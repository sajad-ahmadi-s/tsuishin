import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

final class Reaction {
  const Reaction({
    required this.label,
    required this.semanticLabel,
    this.onPressed,
    this.selected = false,
    this.icon,
  });

  final String label;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool selected;
  final UiIconKind? icon;
}

final class ReactionBar extends StatelessWidget {
  const ReactionBar({
    super.key,
    required this.reactions,
    this.readOnly = false,
  });

  final List<Reaction> reactions;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final spacing = UiTheme.of(context).spacing;
    return Wrap(
      spacing: spacing.sp2,
      runSpacing: spacing.sp2,
      children: [
        for (final reaction in reactions)
          Semantics(
            label: reaction.semanticLabel,
            selected: reaction.selected,
            excludeSemantics: true,
            button: !readOnly,
            enabled: readOnly ? null : reaction.onPressed != null,
            onTap: readOnly ? null : reaction.onPressed,
            child: IgnorePointer(
              ignoring: readOnly,
              child: ExcludeFocus(
                excluding: readOnly,
                child: reaction.selected
                    ? UiAction.primary(
                        label: reaction.label,
                        leadingIcon: reaction.icon,
                        size: UiActionSize.small,
                        onPressed: readOnly ? () {} : reaction.onPressed,
                      )
                    : UiAction.secondary(
                        label: reaction.label,
                        leadingIcon: reaction.icon,
                        size: UiActionSize.small,
                        onPressed: readOnly ? () {} : reaction.onPressed,
                      ),
              ),
            ),
          ),
      ],
    );
  }
}
