import 'package:ui_kit/ui_kit.dart';

import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show ObstructingPreferredSizeWidget;

/// A stable, translucent iOS-style bar for top-level pages.
final class RootNavigationBar extends StatelessWidget
    implements ObstructingPreferredSizeWidget {
  const RootNavigationBar({
    super.key,
    required this.title,
    this.trailing,
    this.brand,
  });

  final Widget title;
  final String? brand;
  final Widget? trailing;

  @override
  bool shouldFullyObstruct(BuildContext context) => false;

  @override
  Size get preferredSize => Size.fromHeight(brand == null ? 60 : 88);

  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    if (brand case final name?) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: colors.cream0,
          border: Border(bottom: BorderSide(color: colors.cream2, width: 0)),
        ),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: preferredSize.height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          flex: 3,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              name,
                              style: TextStyle(
                                fontSize: 31,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -.9,
                                color: colors.ink0,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Flexible(
                          flex: 2,
                          child: FittedBox(fit: BoxFit.scaleDown, child: title),
                        ),
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
      );
    }
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: ColoredBox(
          color: colors.cream0.withValues(alpha: .82),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: preferredSize.height,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 16, end: 16),
                child: Row(
                  children: [
                    Expanded(child: title),
                    ?trailing,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
