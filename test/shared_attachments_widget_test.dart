import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/profile/models/shared_attachments.dart';
import 'package:tsuishin/features/profile/widgets/shared_attachments_section.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

final class SharedAttachmentsWidgetFixture
    implements SharedAttachmentRepository, AttachmentRepository {
  SharedAttachmentsWidgetFixture(this.hasMusic);
  final bool hasMusic;

  @override
  Future<List<SharedAttachment>> sharedAttachments(
    String conversationId,
    SharedAttachmentCategory category, {
    required int offset,
    required int limit,
  }) async {
    if (category == SharedAttachmentCategory.music && !hasMusic) return [];
    return [
      SharedAttachment(
        category.name,
        DirectAttachment(
          objectPath: category.name,
          fileName: '${category.name}.example',
          contentType: 'application/octet-stream',
          sizeBytes: 1,
        ),
        DateTime.utc(2026),
      ),
    ];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _LoadingAttachmentsFixture extends SharedAttachmentsWidgetFixture
    implements SharedAttachmentCache {
  List<SharedAttachment>? photos;
  @override
  List<SharedAttachment>? cachedSharedAttachments(
    String conversationId,
    SharedAttachmentCategory category, {
    required int limit,
  }) => category == SharedAttachmentCategory.photos ? photos : null;

  _LoadingAttachmentsFixture() : super(false);
  final completion = Completer<List<SharedAttachment>>();

  @override
  Future<List<SharedAttachment>> sharedAttachments(
    String conversationId,
    SharedAttachmentCategory category, {
    required int offset,
    required int limit,
  }) => completion.future;
}

void main() {
  testWidgets('photo grid shows shimmer while loading', (tester) async {
    final fixture = _LoadingAttachmentsFixture();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: SingleChildScrollView(
            child: SharedAttachmentsSection(
              repository: fixture,
              attachments: fixture,
              conversationId: 'thread',
            ),
          ),
        ),
      ),
    );
    expect(find.byType(UiSkeleton), findsNWidgets(6));
    fixture.completion.complete([]);
    await tester.pumpAndSettle();
    expect(find.byType(UiSkeleton), findsNothing);
  });

  testWidgets('cached empty photo grid stays visible until refresh', (
    tester,
  ) async {
    final fixture = _LoadingAttachmentsFixture()..photos = [];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: SingleChildScrollView(
            child: SharedAttachmentsSection(
              repository: fixture,
              attachments: fixture,
              conversationId: 'thread',
            ),
          ),
        ),
      ),
    );
    expect(find.byType(UiSkeleton), findsNothing);
    expect(
      find.text(
        AppLocalizations.of(
          tester.element(find.byType(SharedAttachmentsSection)),
        )!.sharedEmpty,
      ),
      findsOneWidget,
    );
    fixture.completion.complete([]);
    await tester.pumpAndSettle();
    expect(find.byType(UiSkeleton), findsNothing);
  });

  for (final hasMusic in [false, true]) {
    testWidgets('profile shows music only for supported audio: $hasMusic', (
      tester,
    ) async {
      final fixture = SharedAttachmentsWidgetFixture(hasMusic);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => UiTheme(data: paperLight, child: child!),
          home: Scaffold(
            body: SingleChildScrollView(
              child: SharedAttachmentsSection(
                repository: fixture,
                attachments: fixture,
                conversationId: 'thread',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Shared attachments'), findsOneWidget);
      expect(find.text('Music'), hasMusic ? findsOneWidget : findsNothing);
      final selector = find.byType(UiSegmentedChoice);
      expect(tester.widget<UiSegmentedChoice>(selector).filled, isTrue);
      expect(
        tester.widget<UiSegmentedChoice>(selector).options.length,
        hasMusic ? 3 : 2,
      );
      expect(tester.widget<UiSegmentedChoice>(selector).value, 'photos');
      expect(
        tester.getSize(selector).width,
        tester.getSize(find.byType(GridView)).width,
      );
      await tester.tap(find.text('Files'));
      await tester.pumpAndSettle();
      expect(find.text('files.example'), findsOneWidget);
      expect(tester.widget<UiSegmentedChoice>(selector).value, 'files');
      if (hasMusic) {
        await tester.tap(find.text('Music'));
        await tester.pumpAndSettle();
        expect(find.text('music.example'), findsOneWidget);
      }
      await tester.tap(find.text('Photos'));
      await tester.pumpAndSettle();
      expect(find.byType(GridView), findsOneWidget);
    });
  }
}
