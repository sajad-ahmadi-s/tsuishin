import 'package:dart_mappable/dart_mappable.dart';
part 'delivery.mapper.dart';

@MappableClass()
final class ScheduledText with ScheduledTextMappable {
  const ScheduledText(this.id, this.body, this.at);
  final String id;
  final String body;
  final DateTime at;
}

abstract interface class Delivery {
  Future<List<ScheduledText>> scheduled(String chat);
  Future<void> schedule(String chat, String body, DateTime at);
  Future<void> cancel(String id);
  Future<String> language(String messageId, {String? target});
  Future<void> syncPush(String? token, List<String> muted);
}
