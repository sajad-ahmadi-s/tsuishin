import 'package:ui_kit/gallery.dart';

import 'package:flutter/widgets.dart';
import 'package:tsuishin/app/widgets/messaging/contact_row.dart';
import 'package:tsuishin/app/widgets/messaging/conversation_header.dart';
import 'package:tsuishin/app/widgets/messaging/message_bubble.dart';
import 'package:tsuishin/features/attachments/widgets/attachment_preview.dart';
import 'package:tsuishin/features/direct_messages/widgets/conversation_row.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_composer.dart';
import 'package:tsuishin/features/direct_messages/widgets/reaction_bar.dart';
import 'package:tsuishin/features/direct_messages/widgets/reply_quote.dart';
import 'package:tsuishin/features/direct_messages/widgets/timeline_divider.dart';
import 'package:tsuishin/features/voice_messages/widgets/voice_message.dart';
import 'package:ui_kit/ui_kit.dart';

final class MessagingSection extends StatefulWidget {
  const MessagingSection({super.key});

  @override
  State<MessagingSection> createState() => _MessagingSectionState();
}

final class _MessagingSectionState extends State<MessagingSection> {
  final _draft = TextEditingController();
  final _latest = GlobalKey();
  bool _contactSelected = false;
  bool _sendFailed = false;
  bool _hasSimulatedFailure = false;
  bool _reacted = false;
  bool _transferActive = true;
  bool _playing = false;
  bool _recording = false;
  String? _sentMessage;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  void _send() {
    if (!_hasSimulatedFailure) {
      setState(() {
        _hasSimulatedFailure = true;
        _sendFailed = true;
      });
      return;
    }

    setState(() {
      _sentMessage = _draft.text.trim();
      _draft.clear();
      _sendFailed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final spacing = UiTheme.of(context).spacing;
    final sentMessage = _sentMessage;
    return ReferenceSection(
      number: '02',
      title: 'Messaging',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.sp4,
        children: [
          ConversationRow(
            name: 'Aya Tanaka',
            preview: 'Can you send me the latest draft?',
            timestamp: '12:42 PM',
            unreadCount: '2',
            semanticLabel: 'Aya Tanaka, 2 unread messages',
            onPressed: () => Scrollable.ensureVisible(_latest.currentContext!),
          ),
          ContactRow(
            name: 'Mina Rahimi',
            subtitle: '@mina',
            selected: _contactSelected,
            onPressed: () =>
                setState(() => _contactSelected = !_contactSelected),
          ),
          const ConversationHeader(
            name: 'Aya Tanaka',
            subtitle: 'Direct message',
          ),
          const TimelineDivider(label: 'Today'),
          const MessageBubble(
            body: Text('Can you send me the latest draft?'),
            timestamp: '12:42 PM',
            outgoing: false,
          ),
          const TimelineDivider(label: '2 unread messages', unread: true),
          const MessageBubble(
            body: Text('Yes, I’ll share it here.'),
            quote: ReplyQuote(
              author: 'Aya Tanaka',
              preview: 'Can you send me the latest draft?',
            ),
            timestamp: '12:43 PM',
            outgoing: true,
            status: MessageStatus.sent,
            statusLabel: 'Sent',
          ),
          const MessageBubble(
            body: Text('Here’s the first revision.'),
            timestamp: '12:44 PM',
            outgoing: true,
            status: MessageStatus.pending,
            statusLabel: 'Sending',
          ),
          ReactionBar(
            reactions: [
              Reaction(
                label: _reacted ? '2' : '1',
                icon: UiIconKind.heart,
                semanticLabel: _reacted ? '2 likes' : '1 like',
                selected: _reacted,
                onPressed: () => setState(() => _reacted = !_reacted),
              ),
            ],
          ),
          AttachmentPreview(
            name: 'Draft.pdf',
            details: _transferActive ? 'Uploading · 65%' : 'Upload paused',
            progress: 0.65,
            control: UiAction.quiet(
              label: _transferActive ? 'Pause' : 'Resume',
              onPressed: () =>
                  setState(() => _transferActive = !_transferActive),
            ),
          ),
          VoiceMessage(
            mode: _playing ? VoiceMode.playing : VoiceMode.play,
            actionLabel: _playing ? 'Pause' : 'Play',
            durationLabel: '0:14',
            progress: 0.35,
            onPressed: () => setState(() => _playing = !_playing),
          ),
          VoiceMessage(
            mode: _recording ? VoiceMode.recording : VoiceMode.record,
            actionLabel: _recording ? 'Stop recording' : 'Record voice note',
            durationLabel: _recording ? 'Recording · 0:03' : '0:00',
            onPressed: () => setState(() => _recording = !_recording),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: UiIconButton(
              tooltip: 'Jump to latest',
              icon: UiIconKind.down,
              size: 44,
              onPressed: () =>
                  Scrollable.ensureVisible(_latest.currentContext!),
            ),
          ),
          if (sentMessage != null)
            MessageBubble(
              body: Text(sentMessage),
              timestamp: 'Now',
              outgoing: true,
              status: MessageStatus.sent,
              statusLabel: 'Sent',
            ),
          if (_sendFailed)
            const MessageBubble(
              body: Text('Message could not be sent.'),
              timestamp: 'Now',
              outgoing: true,
              status: MessageStatus.failed,
              statusLabel: 'Failed',
            ),
          ValueListenableBuilder<TextEditingValue>(
            key: _latest,
            valueListenable: _draft,
            builder: (context, value, child) => MessageComposer(
              controller: _draft,
              messageLabel: 'Message',
              sendLabel: 'Send',
              onSend: value.text.trim().isEmpty || _sendFailed ? null : _send,
              failureLabel: _sendFailed ? 'Message could not be sent.' : null,
              retryLabel: 'Retry',
              onRetry: _sendFailed && value.text.trim().isNotEmpty
                  ? _send
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
