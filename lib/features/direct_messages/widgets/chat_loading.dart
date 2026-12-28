import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

class ChatLoading extends StatelessWidget {
  const ChatLoading({super.key, this.thread = false, this.compact = false});

  final bool thread;
  final bool compact;

  @override
  Widget build(BuildContext context) => UiSkeletonGroup(
    child: Padding(
      padding: thread ? const EdgeInsets.all(16) : EdgeInsets.zero,
      child: Column(
        spacing: thread ? 12 : 0,
        children: List.generate(
          5,
          (index) => thread
              ? Align(
                  alignment: index.isEven
                      ? AlignmentDirectional.centerStart
                      : AlignmentDirectional.centerEnd,
                  child: const UiSkeleton(width: 220, height: 64, radius: 18),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    spacing: 12,
                    children: [
                      if (compact)
                        const UiSkeleton(width: 44, height: 44, radius: 22)
                      else
                        const UiSkeleton(width: 52, height: 52, radius: 26),
                      const Expanded(child: UiSkeleton(height: 44)),
                    ],
                  ),
                ),
        ),
      ),
    ),
  );
}
