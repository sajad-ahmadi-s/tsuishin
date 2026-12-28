import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @editPhoto.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editPhoto;

  /// No description provided for @framePhoto.
  ///
  /// In en, this message translates to:
  /// **'Frame'**
  String get framePhoto;

  /// No description provided for @imageEditFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not edit this image. Try a different photo.'**
  String get imageEditFailed;

  /// No description provided for @resetImage.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetImage;

  /// No description provided for @chatFolders.
  ///
  /// In en, this message translates to:
  /// **'Chat folders'**
  String get chatFolders;

  /// No description provided for @folderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folderName;

  /// No description provided for @folderInstructions.
  ///
  /// In en, this message translates to:
  /// **'Enter a folder name or choose an existing folder, then select the chats to include.'**
  String get folderInstructions;

  /// No description provided for @existingFolders.
  ///
  /// In en, this message translates to:
  /// **'Existing folders'**
  String get existingFolders;

  /// No description provided for @noChatFolder.
  ///
  /// In en, this message translates to:
  /// **'No folder'**
  String get noChatFolder;

  /// No description provided for @chatFolderCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current folder: {folder}'**
  String chatFolderCurrent(String folder);

  /// No description provided for @allChats.
  ///
  /// In en, this message translates to:
  /// **'All chats'**
  String get allChats;

  /// No description provided for @outbox.
  ///
  /// In en, this message translates to:
  /// **'Outbox'**
  String get outbox;

  /// No description provided for @queuedRetry.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send. Retrying automatically.'**
  String get queuedRetry;

  /// No description provided for @cancelDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cancel delivery'**
  String get cancelDelivery;

  /// No description provided for @scheduleText.
  ///
  /// In en, this message translates to:
  /// **'Schedule message'**
  String get scheduleText;

  /// No description provided for @scheduledTexts.
  ///
  /// In en, this message translates to:
  /// **'Scheduled messages'**
  String get scheduledTexts;

  /// No description provided for @noScheduled.
  ///
  /// In en, this message translates to:
  /// **'No scheduled messages'**
  String get noScheduled;

  /// No description provided for @scheduleHint.
  ///
  /// In en, this message translates to:
  /// **'Hold Send to schedule a text message.'**
  String get scheduleHint;

  /// No description provided for @toolFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t complete the request. Please try again.'**
  String get toolFailed;

  /// No description provided for @translateText.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translateText;

  /// No description provided for @transcribeVoice.
  ///
  /// In en, this message translates to:
  /// **'Transcribe'**
  String get transcribeVoice;

  /// No description provided for @languageConsent.
  ///
  /// In en, this message translates to:
  /// **'Send only this message or voice clip to OpenAI for processing?'**
  String get languageConsent;

  /// No description provided for @targetLanguage.
  ///
  /// In en, this message translates to:
  /// **'Translate into'**
  String get targetLanguage;

  /// No description provided for @pushTitle.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get pushTitle;

  /// No description provided for @pushOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get pushOn;

  /// No description provided for @pushOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get pushOff;

  /// No description provided for @pushFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update notifications. Check permissions and connectivity.'**
  String get pushFailed;

  /// No description provided for @archiveChat.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archiveChat;

  /// No description provided for @restoreChat.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get restoreChat;

  /// No description provided for @archivedChats.
  ///
  /// In en, this message translates to:
  /// **'Archived chats'**
  String get archivedChats;

  /// No description provided for @pinChat.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pinChat;

  /// No description provided for @muteChat.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get muteChat;

  /// No description provided for @unmuteChat.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmuteChat;

  /// No description provided for @mutedChat.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get mutedChat;

  /// No description provided for @pinnedChat.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinnedChat;

  /// No description provided for @markUnread.
  ///
  /// In en, this message translates to:
  /// **'Mark unread'**
  String get markUnread;

  /// No description provided for @markRead.
  ///
  /// In en, this message translates to:
  /// **'Mark read'**
  String get markRead;

  /// No description provided for @draftLabel.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draftLabel;

  /// No description provided for @unreadDivider.
  ///
  /// In en, this message translates to:
  /// **'Unread messages'**
  String get unreadDivider;

  /// No description provided for @chatSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save or load local chat changes.'**
  String get chatSaveError;

  /// No description provided for @chatReadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t mark the chat as read.'**
  String get chatReadError;

  /// No description provided for @savedMessages.
  ///
  /// In en, this message translates to:
  /// **'Saved Messages'**
  String get savedMessages;

  /// No description provided for @personalNotes.
  ///
  /// In en, this message translates to:
  /// **'Private notes and forwards'**
  String get personalNotes;

  /// No description provided for @typingStatus.
  ///
  /// In en, this message translates to:
  /// **'Typing…'**
  String get typingStatus;

  /// No description provided for @editMessage.
  ///
  /// In en, this message translates to:
  /// **'Edit message'**
  String get editMessage;

  /// No description provided for @editFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update the message. Try again.'**
  String get editFailed;

  /// No description provided for @editedLabel.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get editedLabel;

  /// No description provided for @globalSearch.
  ///
  /// In en, this message translates to:
  /// **'Search all chats'**
  String get globalSearch;

  /// No description provided for @allResults.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allResults;

  /// No description provided for @mediaResults.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get mediaResults;

  /// No description provided for @linkResults.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get linkResults;

  /// No description provided for @senderFilter.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get senderFilter;

  /// No description provided for @dateFilter.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateFilter;

  /// No description provided for @voiceSeek.
  ///
  /// In en, this message translates to:
  /// **'Seek voice message'**
  String get voiceSeek;

  /// No description provided for @voiceSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get voiceSpeed;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Tsuishin'**
  String get appName;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up Tsuishin'**
  String get setupTitle;

  /// No description provided for @setupInstructions.
  ///
  /// In en, this message translates to:
  /// **'Copy config/dev.example.json to config/dev.json, enter your Supabase project URL and publishable key, then run flutter run --dart-define-from-file=config/dev.json.'**
  String get setupInstructions;

  /// No description provided for @startupFailed.
  ///
  /// In en, this message translates to:
  /// **'Tsuishin could not start. Try again.'**
  String get startupFailed;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'The authentication request failed. Try again.'**
  String get authFailed;

  /// No description provided for @pinMessage.
  ///
  /// In en, this message translates to:
  /// **'Pin message'**
  String get pinMessage;

  /// No description provided for @unpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// No description provided for @unpinMessage.
  ///
  /// In en, this message translates to:
  /// **'Unpin message'**
  String get unpinMessage;

  /// No description provided for @pinnedMessages.
  ///
  /// In en, this message translates to:
  /// **'Pinned messages'**
  String get pinnedMessages;

  /// No description provided for @pinnedMessage.
  ///
  /// In en, this message translates to:
  /// **'Pinned message'**
  String get pinnedMessage;

  /// No description provided for @pinFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the pinned message.'**
  String get pinFailed;

  /// No description provided for @dismissVoiceError.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismissVoiceError;

  /// No description provided for @voiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get voiceMessage;

  /// No description provided for @recordVoice.
  ///
  /// In en, this message translates to:
  /// **'Record voice message'**
  String get recordVoice;

  /// No description provided for @recordingVoice.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get recordingVoice;

  /// No description provided for @voicePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone access is needed to record a voice message.'**
  String get voicePermissionDenied;

  /// No description provided for @voiceRecordingFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not record the voice message.'**
  String get voiceRecordingFailed;

  /// No description provided for @voicePlaybackFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not play the voice message.'**
  String get voicePlaybackFailed;

  /// No description provided for @playVoice.
  ///
  /// In en, this message translates to:
  /// **'Play voice message'**
  String get playVoice;

  /// No description provided for @pauseVoice.
  ///
  /// In en, this message translates to:
  /// **'Pause voice message'**
  String get pauseVoice;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @showKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Show keyboard'**
  String get showKeyboard;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @loginMode.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginMode;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @confirmEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email to confirm your account, then sign in.'**
  String get confirmEmail;

  /// No description provided for @registerFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create an account. Check your details and try again.'**
  String get registerFailed;

  /// No description provided for @invalidRegistration.
  ///
  /// In en, this message translates to:
  /// **'Enter a name of up to 80 characters, a valid email address and a password of at least 8 characters.'**
  String get invalidRegistration;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signedIn.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed in.'**
  String get signedIn;

  /// No description provided for @inboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get inboxTitle;

  /// No description provided for @newMessage.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get newMessage;

  /// No description provided for @emptyInbox.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet.'**
  String get emptyInbox;

  /// No description provided for @emptyThread.
  ///
  /// In en, this message translates to:
  /// **'Start the conversation.'**
  String get emptyThread;

  /// No description provided for @emptyContacts.
  ///
  /// In en, this message translates to:
  /// **'No contacts found.'**
  String get emptyContacts;

  /// No description provided for @findContact.
  ///
  /// In en, this message translates to:
  /// **'Find a contact'**
  String get findContact;

  /// No description provided for @directUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Messages could not be loaded.'**
  String get directUnavailable;

  /// No description provided for @contactUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The contact request failed.'**
  String get contactUnavailable;

  /// No description provided for @previewQuestion.
  ///
  /// In en, this message translates to:
  /// **'Tea after work?'**
  String get previewQuestion;

  /// No description provided for @previewAnswer.
  ///
  /// In en, this message translates to:
  /// **'See you at six!'**
  String get previewAnswer;

  /// No description provided for @demoConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Demo signup complete. No email was sent. Sign in with the demo credentials.'**
  String get demoConfirmation;

  /// No description provided for @messageField.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageField;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendMessage;

  /// No description provided for @sendFailed.
  ///
  /// In en, this message translates to:
  /// **'Message could not be sent.'**
  String get sendFailed;

  /// No description provided for @invalidDraft.
  ///
  /// In en, this message translates to:
  /// **'Enter a message of up to 4,000 characters.'**
  String get invalidDraft;

  /// No description provided for @sendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get sendingMessage;

  /// No description provided for @failedMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failedMessage;

  /// No description provided for @sentMessage.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sentMessage;

  /// No description provided for @jumpToLatest.
  ///
  /// In en, this message translates to:
  /// **'Jump to latest'**
  String get jumpToLatest;

  /// No description provided for @unreadMessages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 unread message} other{{count} unread messages}}'**
  String unreadMessages(int count);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @contacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get contacts;

  /// No description provided for @chats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get chats;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemTheme;

  /// No description provided for @cachedReading.
  ///
  /// In en, this message translates to:
  /// **'Showing saved messages. They may be out of date.'**
  String get cachedReading;

  /// No description provided for @cacheUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Offline storage is unavailable. Live messages are still available.'**
  String get cacheUnavailable;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'A little more to say.'**
  String get loginTagline;

  /// No description provided for @readMessage.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get readMessage;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveProfile;

  /// No description provided for @profileFailed.
  ///
  /// In en, this message translates to:
  /// **'Your profile could not be updated. Please try again.'**
  String get profileFailed;

  /// No description provided for @invalidDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name between 1 and 80 characters.'**
  String get invalidDisplayName;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @invalidPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a JPEG, PNG or WebP image smaller than 5 MB.'**
  String get invalidPhoto;

  /// No description provided for @photoFailed.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be updated. Please try again.'**
  String get photoFailed;

  /// No description provided for @photoCleanupFailed.
  ///
  /// In en, this message translates to:
  /// **'An unused photo could not be deleted. Retry to finish cleanup.'**
  String get photoCleanupFailed;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @cancelReply.
  ///
  /// In en, this message translates to:
  /// **'Cancel reply'**
  String get cancelReply;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @replyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The original message is unavailable.'**
  String get replyUnavailable;

  /// No description provided for @react.
  ///
  /// In en, this message translates to:
  /// **'React'**
  String get react;

  /// No description provided for @quickReaction.
  ///
  /// In en, this message translates to:
  /// **'React with a heart'**
  String get quickReaction;

  /// No description provided for @reactWith.
  ///
  /// In en, this message translates to:
  /// **'React with {emoji}'**
  String reactWith(String emoji);

  /// No description provided for @reactionCount.
  ///
  /// In en, this message translates to:
  /// **'{emoji}, {count} reactions'**
  String reactionCount(String emoji, int count);

  /// No description provided for @reactionFailed.
  ///
  /// In en, this message translates to:
  /// **'The reaction could not be updated.'**
  String get reactionFailed;

  /// No description provided for @deleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete message'**
  String get deleteMessage;

  /// No description provided for @deleteMessageConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete this message for everyone? This cannot be undone.'**
  String get deleteMessageConfirmation;

  /// No description provided for @messageDeleted.
  ///
  /// In en, this message translates to:
  /// **'Message deleted'**
  String get messageDeleted;

  /// No description provided for @messageDeletionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete message.'**
  String get messageDeletionFailed;

  /// No description provided for @searchMessages.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get searchMessages;

  /// No description provided for @messageSearchScope.
  ///
  /// In en, this message translates to:
  /// **'Text messages in your conversation with {name}.'**
  String messageSearchScope(String name);

  /// No description provided for @messageSearchCached.
  ///
  /// In en, this message translates to:
  /// **'Showing cached history only. Full history is unavailable. Search again when connected.'**
  String get messageSearchCached;

  /// No description provided for @messageSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching messages'**
  String get messageSearchEmpty;

  /// No description provided for @messageSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not search messages.'**
  String get messageSearchFailed;

  /// No description provided for @messageSearchTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use a search of 128 characters or fewer.'**
  String get messageSearchTooLong;

  /// No description provided for @moreSearchResults.
  ///
  /// In en, this message translates to:
  /// **'Older search results'**
  String get moreSearchResults;

  /// No description provided for @appearanceSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Your appearance preference could not be saved or restored. Try again.'**
  String get appearanceSaveFailed;

  /// No description provided for @accentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get accentColor;

  /// No description provided for @themeAccent.
  ///
  /// In en, this message translates to:
  /// **'Theme default'**
  String get themeAccent;

  /// No description provided for @accentBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get accentBlue;

  /// No description provided for @accentTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get accentTeal;

  /// No description provided for @accentGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get accentGreen;

  /// No description provided for @accentAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get accentAmber;

  /// No description provided for @accentCoral.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get accentCoral;

  /// No description provided for @accentRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get accentRose;

  /// No description provided for @accentViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get accentViolet;

  /// No description provided for @searchEmojis.
  ///
  /// In en, this message translates to:
  /// **'Search emoji'**
  String get searchEmojis;

  /// No description provided for @moreEmojis.
  ///
  /// In en, this message translates to:
  /// **'More emoji'**
  String get moreEmojis;

  /// No description provided for @copyMessage.
  ///
  /// In en, this message translates to:
  /// **'Copy Text'**
  String get copyMessage;

  /// No description provided for @forwardMessage.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get forwardMessage;

  /// No description provided for @selectMessage.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectMessage;

  /// No description provided for @deleteMessageAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteMessageAction;

  /// No description provided for @forwardFailed.
  ///
  /// In en, this message translates to:
  /// **'Some messages could not be forwarded.'**
  String get forwardFailed;

  /// No description provided for @messagesForwarded.
  ///
  /// In en, this message translates to:
  /// **'Messages forwarded.'**
  String get messagesForwarded;

  /// No description provided for @copyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not copy messages.'**
  String get copyFailed;

  /// No description provided for @selectedMessages.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedMessages(int count);

  /// No description provided for @forwardedFrom.
  ///
  /// In en, this message translates to:
  /// **'Forwarded from {name}'**
  String forwardedFrom(String name);

  /// No description provided for @deleteSelectedMessagesConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete the selected messages for everyone? This cannot be undone.'**
  String get deleteSelectedMessagesConfirmation;

  /// No description provided for @presenceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Status unavailable'**
  String get presenceUnavailable;

  /// No description provided for @presencePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Online status and last seen'**
  String get presencePrivacy;

  /// No description provided for @presenceHidden.
  ///
  /// In en, this message translates to:
  /// **'Nobody'**
  String get presenceHidden;

  /// No description provided for @presenceContacts.
  ///
  /// In en, this message translates to:
  /// **'People I message'**
  String get presenceContacts;

  /// No description provided for @presencePrivacyDescription.
  ///
  /// In en, this message translates to:
  /// **'People in your conversations can see when you are online and when you were last active.'**
  String get presencePrivacyDescription;

  /// No description provided for @presenceSettingsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm your presence setting. Check your connection and retry.'**
  String get presenceSettingsFailed;

  /// No description provided for @presenceOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get presenceOnline;

  /// No description provided for @presenceHiddenStatus.
  ///
  /// In en, this message translates to:
  /// **'Last seen hidden'**
  String get presenceHiddenStatus;

  /// No description provided for @presenceLastSeenNow.
  ///
  /// In en, this message translates to:
  /// **'Last seen just now'**
  String get presenceLastSeenNow;

  /// No description provided for @presenceLastSeenMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Last seen 1 minute ago} other{Last seen {count} minutes ago}}'**
  String presenceLastSeenMinutes(int count);

  /// No description provided for @presenceLastSeenHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Last seen 1 hour ago} other{Last seen {count} hours ago}}'**
  String presenceLastSeenHours(int count);

  /// No description provided for @presenceLastSeenDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Last seen 1 day ago} other{Last seen {count} days ago}}'**
  String presenceLastSeenDays(int count);

  /// No description provided for @presenceLastSeenWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Last seen 1 week ago} other{Last seen {count} weeks ago}}'**
  String presenceLastSeenWeeks(int count);

  /// No description provided for @presenceLastSeenMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Last seen 1 month ago} other{Last seen {count} months ago}}'**
  String presenceLastSeenMonths(int count);

  /// No description provided for @presenceLastSeenYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Last seen 1 year ago} other{Last seen {count} years ago}}'**
  String presenceLastSeenYears(int count);

  /// No description provided for @messageDateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get messageDateToday;

  /// No description provided for @messageDateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get messageDateYesterday;

  /// No description provided for @attachmentCaption.
  ///
  /// In en, this message translates to:
  /// **'Add a caption'**
  String get attachmentCaption;

  /// No description provided for @selectFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Select from Gallery'**
  String get selectFromGallery;

  /// No description provided for @selectFromFiles.
  ///
  /// In en, this message translates to:
  /// **'Browse files'**
  String get selectFromFiles;

  /// No description provided for @recentlySentFiles.
  ///
  /// In en, this message translates to:
  /// **'Recent files'**
  String get recentlySentFiles;

  /// No description provided for @attachTitle.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get attachTitle;

  /// No description provided for @recentContacts.
  ///
  /// In en, this message translates to:
  /// **'Recent contacts'**
  String get recentContacts;

  /// No description provided for @continuePhotos.
  ///
  /// In en, this message translates to:
  /// **'Continue ({count})'**
  String continuePhotos(int count);

  /// No description provided for @emojiRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get emojiRecent;

  /// No description provided for @emojiFaces.
  ///
  /// In en, this message translates to:
  /// **'Smileys and people'**
  String get emojiFaces;

  /// No description provided for @emojiAnimals.
  ///
  /// In en, this message translates to:
  /// **'Animals and nature'**
  String get emojiAnimals;

  /// No description provided for @emojiFood.
  ///
  /// In en, this message translates to:
  /// **'Food and drinks'**
  String get emojiFood;

  /// No description provided for @emojiActivities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get emojiActivities;

  /// No description provided for @emojiTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get emojiTravel;

  /// No description provided for @emojiObjects.
  ///
  /// In en, this message translates to:
  /// **'Objects'**
  String get emojiObjects;

  /// No description provided for @emojiSymbols.
  ///
  /// In en, this message translates to:
  /// **'Symbols and flags'**
  String get emojiSymbols;

  /// No description provided for @emojiDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete previous character'**
  String get emojiDelete;

  /// No description provided for @attachRecents.
  ///
  /// In en, this message translates to:
  /// **'Recents'**
  String get attachRecents;

  /// No description provided for @attachClose.
  ///
  /// In en, this message translates to:
  /// **'Close sheet'**
  String get attachClose;

  /// No description provided for @attachGalleryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Recent photos are unavailable. You can still choose a photo.'**
  String get attachGalleryUnavailable;

  /// No description provided for @attachmentSelectionLimit.
  ///
  /// In en, this message translates to:
  /// **'You can select up to 10 photos.'**
  String get attachmentSelectionLimit;

  /// No description provided for @sendPhotos.
  ///
  /// In en, this message translates to:
  /// **'Send {count}'**
  String sendPhotos(int count);

  /// No description provided for @attachPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get attachPhoto;

  /// No description provided for @attachGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get attachGallery;

  /// No description provided for @attachVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get attachVideo;

  /// No description provided for @attachCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get attachCamera;

  /// No description provided for @attachFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get attachFile;

  /// No description provided for @attachmentTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Choose a file up to 20 MB.'**
  String get attachmentTooLarge;

  /// No description provided for @attachmentEmpty.
  ///
  /// In en, this message translates to:
  /// **'This file is empty.'**
  String get attachmentEmpty;

  /// No description provided for @attachmentInvalidName.
  ///
  /// In en, this message translates to:
  /// **'This filename is not supported.'**
  String get attachmentInvalidName;

  /// No description provided for @attachmentPickerFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the picker.'**
  String get attachmentPickerFailed;

  /// No description provided for @attachmentUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the attachment.'**
  String get attachmentUploadFailed;

  /// No description provided for @attachmentCleanupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not cancel the upload. Try again.'**
  String get attachmentCleanupFailed;

  /// No description provided for @attachmentRemovalFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove an attachment. Try again.'**
  String get attachmentRemovalFailed;

  /// No description provided for @attachmentPreview.
  ///
  /// In en, this message translates to:
  /// **'Attachment preview'**
  String get attachmentPreview;

  /// No description provided for @attachmentCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel upload'**
  String get attachmentCancel;

  /// No description provided for @attachmentDownload.
  ///
  /// In en, this message translates to:
  /// **'Download attachment'**
  String get attachmentDownload;

  /// No description provided for @attachmentDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not download the attachment.'**
  String get attachmentDownloadFailed;

  /// No description provided for @attachmentSave.
  ///
  /// In en, this message translates to:
  /// **'Save attachment'**
  String get attachmentSave;

  /// No description provided for @attachmentSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the attachment.'**
  String get attachmentSaveFailed;

  /// No description provided for @attachmentCancelDownload.
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get attachmentCancelDownload;

  /// No description provided for @groupPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Group photo'**
  String get groupPhotoLabel;

  /// No description provided for @sharedPhotoHeading.
  ///
  /// In en, this message translates to:
  /// **'Shared photos'**
  String get sharedPhotoHeading;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @sharedAttachments.
  ///
  /// In en, this message translates to:
  /// **'Shared attachments'**
  String get sharedAttachments;

  /// No description provided for @sharedPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get sharedPhotos;

  /// No description provided for @sharedFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get sharedFiles;

  /// No description provided for @sharedMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get sharedMusic;

  /// No description provided for @sharedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing shared here yet.'**
  String get sharedEmpty;

  /// No description provided for @sharedFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load shared attachments.'**
  String get sharedFailed;

  /// No description provided for @sharedLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get sharedLoadMore;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get profileBirthday;

  /// No description provided for @profileBio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get profileBio;

  /// No description provided for @profileDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get profileDetails;

  /// No description provided for @profileShareEmail.
  ///
  /// In en, this message translates to:
  /// **'Share email with signed-in users'**
  String get profileShareEmail;

  /// No description provided for @profileShareBirthday.
  ///
  /// In en, this message translates to:
  /// **'Share birthday with signed-in users'**
  String get profileShareBirthday;

  /// No description provided for @profileShareBio.
  ///
  /// In en, this message translates to:
  /// **'Share bio with signed-in users'**
  String get profileShareBio;

  /// No description provided for @profileSaveDetails.
  ///
  /// In en, this message translates to:
  /// **'Save details'**
  String get profileSaveDetails;

  /// No description provided for @profileDetailsSaved.
  ///
  /// In en, this message translates to:
  /// **'Details saved.'**
  String get profileDetailsSaved;

  /// No description provided for @profileDetailsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load or save profile details.'**
  String get profileDetailsFailed;

  /// No description provided for @profileDetailsInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid birthday and a bio of up to 160 characters.'**
  String get profileDetailsInvalid;

  /// No description provided for @profileChooseBirthday.
  ///
  /// In en, this message translates to:
  /// **'Choose birthday'**
  String get profileChooseBirthday;

  /// No description provided for @profileClearBirthday.
  ///
  /// In en, this message translates to:
  /// **'Remove birthday'**
  String get profileClearBirthday;

  /// No description provided for @newGroup.
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get newGroup;

  /// No description provided for @groupDetails.
  ///
  /// In en, this message translates to:
  /// **'Group details'**
  String get groupDetails;

  /// No description provided for @groupName.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get groupName;

  /// No description provided for @groupMemberCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String groupMemberCount(int count);

  /// No description provided for @groupMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get groupMembers;

  /// No description provided for @groupOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get groupOwner;

  /// No description provided for @groupAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get groupAdmin;

  /// No description provided for @groupRemoveMember.
  ///
  /// In en, this message translates to:
  /// **'Remove member'**
  String get groupRemoveMember;

  /// No description provided for @groupPromote.
  ///
  /// In en, this message translates to:
  /// **'Make admin'**
  String get groupPromote;

  /// No description provided for @groupDemote.
  ///
  /// In en, this message translates to:
  /// **'Remove admin role'**
  String get groupDemote;

  /// No description provided for @groupTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership'**
  String get groupTransfer;

  /// No description provided for @groupLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get groupLeave;

  /// No description provided for @groupOwnerLeave.
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership before leaving the group.'**
  String get groupOwnerLeave;

  /// No description provided for @groupAddMembers.
  ///
  /// In en, this message translates to:
  /// **'Add members'**
  String get groupAddMembers;

  /// No description provided for @groupEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit group'**
  String get groupEdit;

  /// No description provided for @groupSave.
  ///
  /// In en, this message translates to:
  /// **'Save group'**
  String get groupSave;

  /// No description provided for @groupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the group.'**
  String get groupFailed;

  /// No description provided for @groupAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'You no longer have access to this group.'**
  String get groupAccessDenied;

  /// No description provided for @groupEditDenied.
  ///
  /// In en, this message translates to:
  /// **'You no longer have permission to edit this group.'**
  String get groupEditDenied;

  /// No description provided for @groupEditInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a group name of 1–80 characters and use a valid photo up to 5 MB.'**
  String get groupEditInvalid;

  /// No description provided for @groupInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a group name and select at least one member. Photos must be valid and under 5 MB.'**
  String get groupInvalid;

  /// No description provided for @groupAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add group photo'**
  String get groupAddPhoto;

  /// No description provided for @groupUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Group created. Save again to retry the photo upload, or remove the photo to continue.'**
  String get groupUploadFailed;

  /// No description provided for @groupPhoto.
  ///
  /// In en, this message translates to:
  /// **'Change group photo'**
  String get groupPhoto;

  /// No description provided for @groupRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove group photo'**
  String get groupRemovePhoto;

  /// No description provided for @groupConversation.
  ///
  /// In en, this message translates to:
  /// **'Group conversation'**
  String get groupConversation;

  /// No description provided for @groupSearch.
  ///
  /// In en, this message translates to:
  /// **'Search conversations'**
  String get groupSearch;

  /// No description provided for @searchContacts.
  ///
  /// In en, this message translates to:
  /// **'Search contacts'**
  String get searchContacts;

  /// No description provided for @searchMatchCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 message found} other{{count} messages found}}'**
  String searchMatchCount(int count);

  /// No description provided for @searchChats.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchChats;

  /// No description provided for @sortContacts.
  ///
  /// In en, this message translates to:
  /// **'Sort contacts'**
  String get sortContacts;

  /// No description provided for @sortByName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortByName;

  /// No description provided for @sortByRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent chats'**
  String get sortByRecent;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
