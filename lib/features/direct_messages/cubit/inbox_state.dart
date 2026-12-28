part of 'inbox_cubit.dart';

enum InboxStatus { initial, loading, success, error }

@MappableClass()
final class InboxState with InboxStateMappable {
  const InboxState({
    this.pushEnabled = false,
    this.pushBusy = false,
    this.pushError = false,
    this.folder = "",
    this.queueError = false,
    this.queued = const [],
    this.typingIds = const [],
    this.typingUnavailable = false,
    this.preferences = const {},
    this.showArchived = false,
    this.preferenceError = false,
    this.readError = false,
    this.cached = false,
    this.searching = false,
    this.query = '',
    this.status = InboxStatus.initial,
    this.conversations = const [],
    this.contacts = const [],
    this.loadingContacts = false,
    this.openingContact = false,
    this.contactError = false,
  });

  final bool pushEnabled;
  final bool pushBusy;
  final bool pushError;
  final String folder;
  final bool queueError;
  final List<OutgoingText> queued;
  List<String> get folders =>
      (preferences.values
          .map((p) => p.folder)
          .where((f) => f.isNotEmpty)
          .toSet()
          .toList()
        ..sort());
  String get activeFolder => folders.contains(folder) ? folder : "";
  final List<String> typingIds;
  final bool typingUnavailable;
  final Map<String, ChatPreferences> preferences;
  final bool showArchived;
  final bool preferenceError;
  final bool readError;
  ChatPreferences settings(String id) =>
      preferences[id] ?? const ChatPreferences();

  final bool cached;
  final bool searching;
  final String query;
  final InboxStatus status;
  final List<DirectConversation> conversations;
  final List<DirectContact> contacts;
  final bool loadingContacts;
  final bool openingContact;
  final bool contactError;

  DirectConversation? conversationFor(DirectContact contact) => conversations
      .where((item) => !item.isGroup && item.contact.id == contact.id)
      .firstOrNull;
}
