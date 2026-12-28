import 'package:dart_mappable/dart_mappable.dart';

import 'direct_message.dart';

part 'message_search_page.mapper.dart';

@MappableEnum()
enum MessageSearchSource { remote, cache }

@MappableClass()
final class MessageSearchPage with MessageSearchPageMappable {
  const MessageSearchPage(this.messages, this.hasMore, this.source);
  final List<DirectMessage> messages;
  final bool hasMore;
  final MessageSearchSource source;
}
