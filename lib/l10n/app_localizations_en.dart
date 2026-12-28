// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get editPhoto => 'Edit';

  @override
  String get framePhoto => 'Frame';

  @override
  String get imageEditFailed =>
      'Could not edit this image. Try a different photo.';

  @override
  String get resetImage => 'Reset';

  @override
  String get chatFolders => 'Chat folders';

  @override
  String get folderName => 'Folder name';

  @override
  String get folderInstructions =>
      'Enter a folder name or choose an existing folder, then select the chats to include.';

  @override
  String get existingFolders => 'Existing folders';

  @override
  String get noChatFolder => 'No folder';

  @override
  String chatFolderCurrent(String folder) {
    return 'Current folder: $folder';
  }

  @override
  String get allChats => 'All chats';

  @override
  String get outbox => 'Outbox';

  @override
  String get queuedRetry => 'Waiting to send. Retrying automatically.';

  @override
  String get cancelDelivery => 'Cancel delivery';

  @override
  String get scheduleText => 'Schedule message';

  @override
  String get scheduledTexts => 'Scheduled messages';

  @override
  String get noScheduled => 'No scheduled messages';

  @override
  String get scheduleHint => 'Hold Send to schedule a text message.';

  @override
  String get toolFailed => 'Couldn’t complete the request. Please try again.';

  @override
  String get translateText => 'Translate';

  @override
  String get transcribeVoice => 'Transcribe';

  @override
  String get languageConsent =>
      'Send only this message or voice clip to OpenAI for processing?';

  @override
  String get targetLanguage => 'Translate into';

  @override
  String get pushTitle => 'Push notifications';

  @override
  String get pushOn => 'On';

  @override
  String get pushOff => 'Off';

  @override
  String get pushFailed =>
      'Couldn’t update notifications. Check permissions and connectivity.';

  @override
  String get archiveChat => 'Archive';

  @override
  String get restoreChat => 'Unarchive';

  @override
  String get archivedChats => 'Archived chats';

  @override
  String get pinChat => 'Pin';

  @override
  String get muteChat => 'Mute';

  @override
  String get unmuteChat => 'Unmute';

  @override
  String get mutedChat => 'Muted';

  @override
  String get pinnedChat => 'Pinned';

  @override
  String get markUnread => 'Mark unread';

  @override
  String get markRead => 'Mark read';

  @override
  String get draftLabel => 'Draft';

  @override
  String get unreadDivider => 'Unread messages';

  @override
  String get chatSaveError => 'Couldn’t save or load local chat changes.';

  @override
  String get chatReadError => 'Couldn’t mark the chat as read.';

  @override
  String get savedMessages => 'Saved Messages';

  @override
  String get personalNotes => 'Private notes and forwards';

  @override
  String get typingStatus => 'Typing…';

  @override
  String get editMessage => 'Edit message';

  @override
  String get editFailed => 'Couldn’t update the message. Try again.';

  @override
  String get editedLabel => 'Edited';

  @override
  String get globalSearch => 'Search all chats';

  @override
  String get allResults => 'All';

  @override
  String get mediaResults => 'Media';

  @override
  String get linkResults => 'Links';

  @override
  String get senderFilter => 'Sender';

  @override
  String get dateFilter => 'Date';

  @override
  String get voiceSeek => 'Seek voice message';

  @override
  String get voiceSpeed => 'Playback speed';

  @override
  String get appName => 'Tsuishin';

  @override
  String get setupTitle => 'Set up Tsuishin';

  @override
  String get setupInstructions =>
      'Copy config/dev.example.json to config/dev.json, enter your Supabase project URL and publishable key, then run flutter run --dart-define-from-file=config/dev.json.';

  @override
  String get startupFailed => 'Tsuishin could not start. Try again.';

  @override
  String get authFailed => 'The authentication request failed. Try again.';

  @override
  String get pinMessage => 'Pin message';

  @override
  String get unpin => 'Unpin';

  @override
  String get unpinMessage => 'Unpin message';

  @override
  String get pinnedMessages => 'Pinned messages';

  @override
  String get pinnedMessage => 'Pinned message';

  @override
  String get pinFailed => 'Could not update the pinned message.';

  @override
  String get dismissVoiceError => 'Dismiss';

  @override
  String get voiceMessage => 'Voice message';

  @override
  String get recordVoice => 'Record voice message';

  @override
  String get recordingVoice => 'Recording';

  @override
  String get voicePermissionDenied =>
      'Microphone access is needed to record a voice message.';

  @override
  String get voiceRecordingFailed => 'Could not record the voice message.';

  @override
  String get voicePlaybackFailed => 'Could not play the voice message.';

  @override
  String get playVoice => 'Play voice message';

  @override
  String get pauseVoice => 'Pause voice message';

  @override
  String get retry => 'Retry';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signIn => 'Sign in';

  @override
  String get showKeyboard => 'Show keyboard';

  @override
  String get register => 'Register';

  @override
  String get loginMode => 'Login';

  @override
  String get createAccount => 'Create account';

  @override
  String get confirmEmail =>
      'Check your email to confirm your account, then sign in.';

  @override
  String get registerFailed =>
      'Could not create an account. Check your details and try again.';

  @override
  String get invalidRegistration =>
      'Enter a name of up to 80 characters, a valid email address and a password of at least 8 characters.';

  @override
  String get signOut => 'Sign out';

  @override
  String get signedIn => 'You\'re signed in.';

  @override
  String get inboxTitle => 'Messages';

  @override
  String get newMessage => 'New message';

  @override
  String get emptyInbox => 'No conversations yet.';

  @override
  String get emptyThread => 'Start the conversation.';

  @override
  String get emptyContacts => 'No contacts found.';

  @override
  String get findContact => 'Find a contact';

  @override
  String get directUnavailable => 'Messages could not be loaded.';

  @override
  String get contactUnavailable => 'The contact request failed.';

  @override
  String get previewQuestion => 'Tea after work?';

  @override
  String get previewAnswer => 'See you at six!';

  @override
  String get demoConfirmation =>
      'Demo signup complete. No email was sent. Sign in with the demo credentials.';

  @override
  String get messageField => 'Message';

  @override
  String get sendMessage => 'Send';

  @override
  String get sendFailed => 'Message could not be sent.';

  @override
  String get invalidDraft => 'Enter a message of up to 4,000 characters.';

  @override
  String get sendingMessage => 'Sending';

  @override
  String get failedMessage => 'Failed';

  @override
  String get sentMessage => 'Sent';

  @override
  String get jumpToLatest => 'Jump to latest';

  @override
  String unreadMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread messages',
      one: '1 unread message',
    );
    return '$_temp0';
  }

  @override
  String get settings => 'Settings';

  @override
  String get contacts => 'Contacts';

  @override
  String get chats => 'Chats';

  @override
  String get myProfile => 'My Profile';

  @override
  String get theme => 'Theme';

  @override
  String get systemTheme => 'System';

  @override
  String get cachedReading =>
      'Showing saved messages. They may be out of date.';

  @override
  String get cacheUnavailable =>
      'Offline storage is unavailable. Live messages are still available.';

  @override
  String get loginTagline => 'A little more to say.';

  @override
  String get readMessage => 'Read';

  @override
  String get profile => 'Profile';

  @override
  String get displayName => 'Display name';

  @override
  String get saveProfile => 'Save';

  @override
  String get profileFailed =>
      'Your profile could not be updated. Please try again.';

  @override
  String get invalidDisplayName => 'Enter a name between 1 and 80 characters.';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get invalidPhoto =>
      'Choose a JPEG, PNG or WebP image smaller than 5 MB.';

  @override
  String get photoFailed => 'The photo could not be updated. Please try again.';

  @override
  String get photoCleanupFailed =>
      'An unused photo could not be deleted. Retry to finish cleanup.';

  @override
  String get reply => 'Reply';

  @override
  String get cancelReply => 'Cancel reply';

  @override
  String get you => 'You';

  @override
  String get replyUnavailable => 'The original message is unavailable.';

  @override
  String get react => 'React';

  @override
  String get quickReaction => 'React with a heart';

  @override
  String reactWith(String emoji) {
    return 'React with $emoji';
  }

  @override
  String reactionCount(String emoji, int count) {
    return '$emoji, $count reactions';
  }

  @override
  String get reactionFailed => 'The reaction could not be updated.';

  @override
  String get deleteMessage => 'Delete message';

  @override
  String get deleteMessageConfirmation =>
      'Delete this message for everyone? This cannot be undone.';

  @override
  String get messageDeleted => 'Message deleted';

  @override
  String get messageDeletionFailed => 'Could not delete message.';

  @override
  String get searchMessages => 'Search messages';

  @override
  String messageSearchScope(String name) {
    return 'Text messages in your conversation with $name.';
  }

  @override
  String get messageSearchCached =>
      'Showing cached history only. Full history is unavailable. Search again when connected.';

  @override
  String get messageSearchEmpty => 'No matching messages';

  @override
  String get messageSearchFailed => 'Could not search messages.';

  @override
  String get messageSearchTooLong => 'Use a search of 128 characters or fewer.';

  @override
  String get moreSearchResults => 'Older search results';

  @override
  String get appearanceSaveFailed =>
      'Your appearance preference could not be saved or restored. Try again.';

  @override
  String get accentColor => 'Accent color';

  @override
  String get themeAccent => 'Theme default';

  @override
  String get accentBlue => 'Blue';

  @override
  String get accentTeal => 'Teal';

  @override
  String get accentGreen => 'Green';

  @override
  String get accentAmber => 'Amber';

  @override
  String get accentCoral => 'Coral';

  @override
  String get accentRose => 'Rose';

  @override
  String get accentViolet => 'Violet';

  @override
  String get searchEmojis => 'Search emoji';

  @override
  String get moreEmojis => 'More emoji';

  @override
  String get copyMessage => 'Copy Text';

  @override
  String get forwardMessage => 'Forward';

  @override
  String get selectMessage => 'Select';

  @override
  String get deleteMessageAction => 'Delete';

  @override
  String get forwardFailed => 'Some messages could not be forwarded.';

  @override
  String get messagesForwarded => 'Messages forwarded.';

  @override
  String get copyFailed => 'Could not copy messages.';

  @override
  String selectedMessages(int count) {
    return '$count selected';
  }

  @override
  String forwardedFrom(String name) {
    return 'Forwarded from $name';
  }

  @override
  String get deleteSelectedMessagesConfirmation =>
      'Delete the selected messages for everyone? This cannot be undone.';

  @override
  String get presenceUnavailable => 'Status unavailable';

  @override
  String get presencePrivacy => 'Online status and last seen';

  @override
  String get presenceHidden => 'Nobody';

  @override
  String get presenceContacts => 'People I message';

  @override
  String get presencePrivacyDescription =>
      'People in your conversations can see when you are online and when you were last active.';

  @override
  String get presenceSettingsFailed =>
      'Could not confirm your presence setting. Check your connection and retry.';

  @override
  String get presenceOnline => 'Online';

  @override
  String get presenceHiddenStatus => 'Last seen hidden';

  @override
  String get presenceLastSeenNow => 'Last seen just now';

  @override
  String presenceLastSeenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last seen $count minutes ago',
      one: 'Last seen 1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String presenceLastSeenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last seen $count hours ago',
      one: 'Last seen 1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String presenceLastSeenDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last seen $count days ago',
      one: 'Last seen 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String presenceLastSeenWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last seen $count weeks ago',
      one: 'Last seen 1 week ago',
    );
    return '$_temp0';
  }

  @override
  String presenceLastSeenMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last seen $count months ago',
      one: 'Last seen 1 month ago',
    );
    return '$_temp0';
  }

  @override
  String presenceLastSeenYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last seen $count years ago',
      one: 'Last seen 1 year ago',
    );
    return '$_temp0';
  }

  @override
  String get messageDateToday => 'Today';

  @override
  String get messageDateYesterday => 'Yesterday';

  @override
  String get attachmentCaption => 'Add a caption';

  @override
  String get selectFromGallery => 'Select from Gallery';

  @override
  String get selectFromFiles => 'Browse files';

  @override
  String get recentlySentFiles => 'Recent files';

  @override
  String get attachTitle => 'Attach';

  @override
  String get recentContacts => 'Recent contacts';

  @override
  String continuePhotos(int count) {
    return 'Continue ($count)';
  }

  @override
  String get emojiRecent => 'Recent';

  @override
  String get emojiFaces => 'Smileys and people';

  @override
  String get emojiAnimals => 'Animals and nature';

  @override
  String get emojiFood => 'Food and drinks';

  @override
  String get emojiActivities => 'Activities';

  @override
  String get emojiTravel => 'Travel';

  @override
  String get emojiObjects => 'Objects';

  @override
  String get emojiSymbols => 'Symbols and flags';

  @override
  String get emojiDelete => 'Delete previous character';

  @override
  String get attachRecents => 'Recents';

  @override
  String get attachClose => 'Close sheet';

  @override
  String get attachGalleryUnavailable =>
      'Recent photos are unavailable. You can still choose a photo.';

  @override
  String get attachmentSelectionLimit => 'You can select up to 10 photos.';

  @override
  String sendPhotos(int count) {
    return 'Send $count';
  }

  @override
  String get attachPhoto => 'Photo';

  @override
  String get attachGallery => 'Gallery';

  @override
  String get attachVideo => 'Video';

  @override
  String get attachCamera => 'Camera';

  @override
  String get attachFile => 'File';

  @override
  String get attachmentTooLarge => 'Choose a file up to 20 MB.';

  @override
  String get attachmentEmpty => 'This file is empty.';

  @override
  String get attachmentInvalidName => 'This filename is not supported.';

  @override
  String get attachmentPickerFailed => 'Could not open the picker.';

  @override
  String get attachmentUploadFailed => 'Could not send the attachment.';

  @override
  String get attachmentCleanupFailed =>
      'Could not cancel the upload. Try again.';

  @override
  String get attachmentRemovalFailed =>
      'Could not remove an attachment. Try again.';

  @override
  String get attachmentPreview => 'Attachment preview';

  @override
  String get attachmentCancel => 'Cancel upload';

  @override
  String get attachmentDownload => 'Download attachment';

  @override
  String get attachmentDownloadFailed => 'Could not download the attachment.';

  @override
  String get attachmentSave => 'Save attachment';

  @override
  String get attachmentSaveFailed => 'Could not save the attachment.';

  @override
  String get attachmentCancelDownload => 'Cancel download';

  @override
  String get groupPhotoLabel => 'Group photo';

  @override
  String get sharedPhotoHeading => 'Shared photos';

  @override
  String get seeAll => 'See all';

  @override
  String get sharedAttachments => 'Shared attachments';

  @override
  String get sharedPhotos => 'Photos';

  @override
  String get sharedFiles => 'Files';

  @override
  String get sharedMusic => 'Music';

  @override
  String get sharedEmpty => 'Nothing shared here yet.';

  @override
  String get sharedFailed => 'Could not load shared attachments.';

  @override
  String get sharedLoadMore => 'Load more';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileBirthday => 'Birthday';

  @override
  String get profileBio => 'Bio';

  @override
  String get profileDetails => 'Personal details';

  @override
  String get profileShareEmail => 'Share email with signed-in users';

  @override
  String get profileShareBirthday => 'Share birthday with signed-in users';

  @override
  String get profileShareBio => 'Share bio with signed-in users';

  @override
  String get profileSaveDetails => 'Save details';

  @override
  String get profileDetailsSaved => 'Details saved.';

  @override
  String get profileDetailsFailed => 'Could not load or save profile details.';

  @override
  String get profileDetailsInvalid =>
      'Enter a valid birthday and a bio of up to 160 characters.';

  @override
  String get profileChooseBirthday => 'Choose birthday';

  @override
  String get profileClearBirthday => 'Remove birthday';

  @override
  String get newGroup => 'New group';

  @override
  String get groupDetails => 'Group details';

  @override
  String get groupName => 'Group name';

  @override
  String groupMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get groupMembers => 'Members';

  @override
  String get groupOwner => 'Owner';

  @override
  String get groupAdmin => 'Admin';

  @override
  String get groupRemoveMember => 'Remove member';

  @override
  String get groupPromote => 'Make admin';

  @override
  String get groupDemote => 'Remove admin role';

  @override
  String get groupTransfer => 'Transfer ownership';

  @override
  String get groupLeave => 'Leave group';

  @override
  String get groupOwnerLeave => 'Transfer ownership before leaving the group.';

  @override
  String get groupAddMembers => 'Add members';

  @override
  String get groupEdit => 'Edit group';

  @override
  String get groupSave => 'Save group';

  @override
  String get groupFailed => 'Could not update the group.';

  @override
  String get groupAccessDenied => 'You no longer have access to this group.';

  @override
  String get groupEditDenied =>
      'You no longer have permission to edit this group.';

  @override
  String get groupEditInvalid =>
      'Enter a group name of 1–80 characters and use a valid photo up to 5 MB.';

  @override
  String get groupInvalid =>
      'Enter a group name and select at least one member. Photos must be valid and under 5 MB.';

  @override
  String get groupAddPhoto => 'Add group photo';

  @override
  String get groupUploadFailed =>
      'Group created. Save again to retry the photo upload, or remove the photo to continue.';

  @override
  String get groupPhoto => 'Change group photo';

  @override
  String get groupRemovePhoto => 'Remove group photo';

  @override
  String get groupConversation => 'Group conversation';

  @override
  String get groupSearch => 'Search conversations';

  @override
  String get searchContacts => 'Search contacts';

  @override
  String searchMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages found',
      one: '1 message found',
    );
    return '$_temp0';
  }

  @override
  String get searchChats => 'Search';

  @override
  String get sortContacts => 'Sort contacts';

  @override
  String get sortByName => 'Name';

  @override
  String get sortByRecent => 'Recent chats';
}
