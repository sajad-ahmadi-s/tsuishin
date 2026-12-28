# Milestone 4 — Interaction and profiles

## Scope

Implement the remaining F05–F07 capabilities from TSUISHIN_PLAN.md in
reviewable increments. Use fixture-backed tests and UI kit controls.
Deferred device checks are tracked in [POST_MILESTONE.md](POST_MILESTONE.md).

## Project Structure

```text
lib/features/direct_messages/
├── cubit/
│   ├── direct_thread_cubit.dart
│   └── direct_thread_state.dart
├── data/
│   └── direct_message_repository.dart
├── models/
│   └── direct_message.dart
└── view/
    ├── conversation_preview.dart
    ├── direct_thread_page.dart
    └── inbox_page.dart
```

```text
lib/features/settings/
├── cubit/
│   ├── appearance_cubit.dart
│   └── appearance_state.dart
├── data/
│   └── appearance_repository.dart
├── models/
│   ├── app_accent.dart
│   └── app_theme.dart
└── view/
    └── settings_page.dart
```

The app composition stays in lib/app. Reusable visual controls stay in
../ui_kit. Database authorization changes belong in supabase/migrations.

## Implementation Steps

1. Read-only conversation preview and message copying
   - [x] Long-press inbox rows to open a floating preview card.
   - [x] Preserve unread state without calling mark-read.
   - [x] Use native text selection and copy through a UI kit message widget.
   - [x] Test preview dismissal, unread preservation and missing composer.
2. Profile and appearance
   - [x] Own display-name editing from Settings, owner-only updates and inbox invalidation.
   - [x] Profile photo selection, replacement and removal with private authorized storage.
   - [x] Persist accent preference independently of theme.
3. Conversation interactions
   - [x] Swipe-to-reply, cancellable quote drafts and navigation to original messages.
   - [x] Per-user reactions with a full emoji picker, quick toggle, counts and offline snapshots.
   - [x] Authorized deletion and deleted-message references.
   - [x] Scoped search with result navigation and pagination.
4. Presence and release verification
   - [x] Consent-aware presence and stale last-seen handling.
   - [x] Verify text selection, copying, and unread preservation in the simulator preview.
   - [x] Verify backend policies and cross-account display-name propagation.
   - [x] Verify profile-photo propagation and messaging interactions on two simulators.

## Assumptions

Preview reuses the thread reader and its reconnect/cache behavior.
It exposes no composer and never invokes mark-read.
Chat copying uses the message action menu; preview text retains native selection. The preview uses a blurred backdrop and dismisses without changing read state.
Preview initially displays the loaded
message window without adding older-history controls.

## Deferred Decisions

Presence defaults to hidden; people in existing direct conversations can see it only after explicit opt-in.

## Latest Validation

- Milestone 4's documented iOS simulator interaction checks are complete.
  No Android emulator is currently configured, so Android interaction
  verification remains open.
- All 94 app tests, 18 UI kit messaging tests, and Flutter analysis pass after
  the search-speed adjustment.
- The user confirmed on two simulators that a display-name change appears on the
  other account and that previewing an unread conversation preserves its badge.
- The user confirmed that text selection and copying work in the simulator
  preview and that its unread badge remains after dismissal.
- The user confirmed on two signed-in simulators that profile-photo upload and
  removal propagate to the other account's inbox and preview. Sending, replying,
  jumping to the original, adding and replacing a reaction, deleting a message,
  and redacting its reply quote also worked across both simulators.
- A widget semantics test opens and dismisses the preview with screen-reader
  actions, finds the message text, and confirms that it remains unread.
- An iPhone build succeeded and the app was installed; wireless debugging did
  not connect.
- Flutter analysis passes.
- Photo tests cover supported formats and size, cancellation, picker/upload/removal
  failures, cleanup retry, and preservation of an unsaved display name.
- Local HTTP repository tests cover replacement, interrupted uploads, rejected
  profile updates, ambiguous committed updates, and failed deletion cleanup.
- Hosted photo authorization checks passed with synthetic transaction-only rows.
  All fixture rows were rolled back. No API keys were accessed for these checks.
- Hosted rollback-only checks for profile photos, replies, reactions, deletion,
  search and presence were rerun successfully after the presence changes.
- Focused search, selection and forwarding fixture tests pass. The rollback-only
  hosted forwarding test also passes after updating its reaction expectations to
  match the one-reaction-per-user rule.
- The user confirmed selection and forwarding work on both simulators. Search
  has been restored to the conversation navigation bar. The user reported that
  search-result navigation did not land on the correct message; navigation now
  rechecks the target if message indices change and highlights it on arrival.
  A fixture test checks an older result beyond two loaded pages. The user
  confirmed that search and reply jumps reach and highlight the correct message
  during simulator testing. Search initially paused before jumping; loaded and
  older results now avoid an unnecessary refresh, with fixture coverage. The user
  confirmed that search navigation is faster after this change.
- iOS simulator build passed with the native photo picker dependency.
- Profile-photo upload and removal were verified with signed-in simulator
  accounts.

## Profile Photo Storage

The private profile-photos bucket accepts JPEG, PNG and WebP up to 5 MB. The
profile avatar_url field stores a stable storage://profile-photos/... reference.
Repositories resolve temporary signed display URLs for the app. Owners may
upload and delete only within their account folder. Signed-in directory users
may view currently published profile photos. Replaced and removed objects are
deleted through the Storage API. Cleanup failures are exposed with a retry
while the editor remains open. Pending cleanup is session-only.

## Replies

Swipe a confirmed message toward the end of the reading direction to reply.
The composer focuses automatically and the quote can be cancelled without
changing the draft text. A failed reply retains its message ID and original
target across retries. Quoted messages can be tapped to load older history and
scroll to the original. Missing originals produce an actionable error state.
Long press opens the floating emoji and message action menu.

The server verifies membership and same-conversation reply targets. It owns the
quote snapshot and rejects retries that change the text or reply target. Reply
metadata is stored with confirmed messages and restores from the existing Drift
payload format without a schema change. Legacy cached messages default to no reply.
The reply migration is applied to the demo project. Rollback-only hosted SQL tests
passed for authorization, cross-conversation rejection, and retry idempotency.
Widget tests cover swipe, cancellation, sending, native copy, and original-message
navigation outside the initially loaded history. Two-simulator reply and
original-message navigation passed.
Conversation search is described below.

## Message Reactions

Double-tap message text to toggle a heart. Long press to open a quick emoji strip
and a separate action panel. The down chevron expands a searchable full Unicode
catalog directly in the floating menu. Existing reaction chips toggle their own selection. Long press the message
to choose another emoji. Each user has one reaction per message. Choosing another emoji replaces the previous choice.

Updates use explicit selected/unselected operations so ambiguous retries remain
idempotent. Reactions appear immediately while pending writes block duplicate actions only on their message. Failed writes restore the confirmed state and offer Retry. Failures retain
the requested selection for Retry. Confirmed counts are cached in Drift and stale
responses cannot overwrite newer confirmed data. Preview chips remain read-only.
Reaction changes invalidate authorized subscribers without reordering the inbox.

The client and database share the pinned emojis 3.3.0 catalog of 3,998 sequences.
The server allowlist is generated with tool/export_reaction_catalog.dart and its
license is retained in supabase/third_party/emoji_catalog.LICENSE. Arbitrary text
and concatenated emoji are rejected. Hosted authorization, retry, and catalog
checks pass.

## Message Deletion

Long press an own confirmed message and choose Delete message. A UI kit dialog
asks for confirmation before deleting it for everyone. Failed requests expose a
retry on that message. Peer messages never offer deletion, and server permissions
independently enforce ownership and conversation membership.

Deletion retains a tombstone with the original identity, timestamp and sequence.
It clears the body, reactions and any outgoing quote. Existing replies keep their
original target link but display Message deleted in place of its snapshot. New
replies and reactions to a deleted target are rejected. Conversation ordering and
read cursors stay unchanged.

Reconnect refreshes the conversation's deleted IDs, including deletions older
than the newest message cursor. Drift snapshots, active drafts, failed reply
quotes and cached latest-message inbox previews are redacted. Monotonic merge
rules prevent stale pages and reaction responses from restoring deleted content.
The existing JSON cache format supports deletion flags without a schema change.

App tests cover ownership, confirmation/cancellation, idempotent retries,
reconnect, stale responses, quote redaction and offline database reopen. UI kit
messaging checks and Flutter analysis pass. The deletion migration is applied to the demo project. Rollback-only hosted
authorization checks passed for owner-only deletion, outsider isolation, quote
redaction, reaction removal, idempotency and rejected replies/reactions to deleted
targets. The hosted reaction permission suite also passes after this migration.
Deletion and reply-quote redaction passed across two simulators.

## Conversation Search Implementation

Scope is literal, case-insensitive text matching in the current direct
conversation, newest results first. Deleted messages and unsent drafts are
excluded. Online search covers server history. Offline fallback covers only this
account's cached history and is explicitly labeled. Search uses submission rather
than issuing a request for every keystroke.

1. [x] Add membership-checked server search with a sequence cursor.
2. [x] Add typed search pages and cached-history fallback without adding sparse
   search matches to the continuous timeline cache.
3. [x] Add a UI kit search screen and a navigation-bar search action.
4. [x] Reuse original-message navigation to load history and reveal results.
5. [x] Test scope, literal matching, pagination, stale responses, offline fallback,
   deleted results and navigation outside the loaded history.
6. [x] Run analysis, app tests and rollback-only hosted search permission checks.

Search is available from the conversation navigation bar. Submit with the
keyboard or arrow button. The UI kit search field, conversation rows,
shimmer, feedback and icon controls use the selected theme. Results use a stable
sequence cursor in pages of 30; scroll or use the older-results icon to continue.
Selecting a result, pin, or reply opens the original message from the loaded
timeline or the account's persistent cache first. For a distant target, two
parallel sequence queries fetch the target and up to 29 earlier messages,
plus up to 30 later messages. Scrolling loads another 30 from either edge.
The viewport stays anchored to the selected row while pages arrive. Jump to
latest returns to the live end. Viewing older history does not mark newer
messages as read.

When a remote request fails, search restarts within cached history and displays
a scope notice. Further pages stay in that scope until a new search is submitted.
Search matches are not written into the timeline cache, which avoids introducing
sparse history. Query revisions discard stale results and page responses after
editing, clearing or submitting another query. Deleted messages are excluded.

The search migration is applied to the demo project. Rollback-only hosted tests
passed for member/outsider permissions, literal wildcard matching, Unicode,
deleted-message exclusion, query bounds and cursor pagination. App tests cover
remote and cached pagination, account/conversation isolation, failed-page retry,
stale responses and navigation to a result outside the loaded history, including
an in-flight refresh. All 61 app tests, UI kit messaging tests and analysis pass.
The user confirmed search-result navigation on the simulators; presence was
subsequently verified as described below.

## Independent Accent Implementation

Fixed accents apply to interactive colors, focus states and branding gradients
while retaining the selected theme's surfaces and text. Theme default restores
the original theme palette. The preference is device-wide, matching the existing
theme preference, and is stored separately from it.

1. [x] Add a pure accent preference model and independent storage key.
2. [x] Add UI kit accent composition and an accessible color selector.
3. [x] Apply the accent to both UI kit and Material themes, including system mode.
4. [x] Add the selector in Settings with failure feedback and retry.
5. [x] Test persistence, theme independence, error recovery, system brightness,
   accessibility and readable action colors. Run full analysis and app tests.

Settings offers Theme default plus Blue, Teal, Green, Amber, Coral, Rose and Violet.
UiColorPicker provides named swatches, exclusive checked semantics, keyboard
activation and responsive layout. Theme and accent controls are disabled during
persistence. A failed write keeps the last confirmed choice and records the
requested value so Retry repeats that operation. Unknown or absent accent values
fall back to Theme default without replacing an existing theme preference.

The accent uses the separate appearance.accent preference key. It is restored
alongside appearance.theme before startup, including system brightness changes.
Both Material and UI kit themes receive the same accent composition. Accent ink
is adjusted for readable contrast on theme surfaces and filled controls retain
contrasting text. Surfaces, regular text and semantic status colors retain their
theme values; focus colors, action colors, message tints and branding gradients
follow the accent.

Review and validation pass for all 69 app tests and seven targeted UI kit tests.
Tests cover repository recreation, app reopen, theme independence, theme-default
reset, unknown preferences, read/write failures and retry, concurrent writes,
closing during a save, system light/dark changes, contrast across all theme/accent
pairs, keyboard access, disabled controls and large-text RTL layout. Flutter
analysis reports no issues.

## Chat Context Menu Refinement

1. [x] Anchor the floating date to stable navigation geometry from its first frame.
2. [x] Replace long-press text controls with separate emoji and action surfaces,
   leaving a transparent gap. Default double-tap to heart.
3. [x] Add a searchable full Unicode emoji browser to the UI kit and extend
   server reaction validation to the same catalog.
4. [x] Wire Reply, Copy, Forward, Select and owner-only Delete to real actions.
5. [x] Test layout stability, menu interactions, selection, forwarding, emoji
   validation and hosted authorization. Run Flutter analysis and app tests.

The floating date now uses stable device/navigation geometry. Cached/error/forward
feedback is a separate visible overlay and never resizes the message viewport. A regression test verifies its first cached
position and its live position are identical.

The UI kit context menu renders a lifted message, rounded emoji strip and action
panel with a transparent 12-point gap. It supports narrow RTL screens and keyboard
insets in light/dark themes. Reply, Copy Text, Forward, Select and owner-only Delete
perform real actions. Select enters multi-message mode, hides the composer and
exposes copy/forward and authorized bulk deletion. Back exits selection first.

Forwarding requires membership in both conversations and creates a server-owned
text/author snapshot. It preserves original attribution when forwarding a copy.
Batches retain chronological order, while failed writes keep stable IDs for
idempotent retries. Original deletion leaves existing forwarded copies intact;
deleting the copy itself redacts its text and attribution. Confirmed copies are
cached in their destination conversation.

Both new migrations are applied to the demo backend. Rollback-only hosted checks
pass for source/destination permissions, full emoji validation, forwarding retries,
copy deletion, and existing reaction/deletion policies. All 76 app tests, nine
focused UI kit checks and Flutter analysis pass. Two-simulator send, reply,
reaction replacement, deletion, forwarding and selection checks passed on two
simulators. Native visual comparison remains pending. Pin and translation
are separate features and are not exposed as inactive menu actions.


## Full-screen Message Focus

Long press now opens a root-navigator, full-screen blurred focus presentation.
It no longer uses the source bubble's screen rectangle. The focused message is
positioned at the viewport's vertical center, with the emoji strip above and the
action panel below. Incoming/outgoing alignment is retained. Actual measured
content sizes determine placement; small screens and keyboard insets constrain
scrollable regions so the controls stay accessible.

Reaction and action surfaces use theme-aware translucent glass, larger rounded
corners and subtle outlines. The chevron has a 32-point translucent circular
background inside a 44-point touch target. A transparent 12-point gap separates
the focused bubble from the actions. Selected message previews preserve quotes,
read-only reactions, forwarding attribution, timestamp, receipts and group-tail
shape. The active message/action order matches the new reference arrangement.

All 79 app tests, 14 targeted UI kit checks and Flutter analysis pass. Focus tests
cover both top and bottom source messages, full-screen blur coverage, centered
placement, preview metadata, chevron geometry, RTL and keyboard-safe light/dark
layout.


Reaction chips animate with a compact scale-and-fade transition, respecting reduced
motion. The database enforces one reaction per user and message. Existing multiple
choices are reduced deterministically when the migration is applied. The selected
emoji replaces the actor’s prior choice without removing another actor’s reaction.

## Presence implementation

1. [x] Add opt-in server-side visibility and account-scoped device heartbeats.
2. [x] Enforce participant-only presence access and expire stale sessions.
3. [x] Add account lifecycle coordination and privacy settings with error states.
4. [x] Show online, last seen, hidden, and unavailable states in the UI kit header.
5. [x] Test lifecycle, privacy, stale data, account isolation, and server policies.

```text
lib/features/presence/
├── cubit/
├── data/
├── logic/
├── models/
└── widgets/
```

Presence is hidden by default. Settings → Online status and last seen offers
Nobody and People I message; changes are stored per account on the server.
Only members of an existing direct conversation can request the peer’s status,
and raw session rows and settings are not accessible directly. Revoking consent
clears all session data. A failed or ambiguous setting change shows an error and
Retry repeats the intended choice.

An opted-in foreground app sends a heartbeat every 30 seconds; backgrounding or
signing out sends an inactive update. Each device session has ordered updates,
so an earlier delayed heartbeat cannot override a newer offline update. Sessions
expire after 90 seconds without a heartbeat, including process termination and
connection loss. A failed sign-out update is bounded by a three-second timeout;
expiry is the fallback. Other active sessions keep the account online.

The conversation header polls every 30 seconds while active. Hidden, unknown,
online and last-seen states are distinct. On background, failed lookup, stalled
requests, or stale observations it shows Status unavailable instead of a stale
online status. Last-seen timestamps use the server session clock; after an
unclean disconnect they can be up to 90 seconds later than actual activity.
Visibility revocation reaches existing readers at their next poll (up to 30
seconds during a healthy connection). Presence is not persisted in Drift.

The presence and ordering migrations are applied to the demo project. Rollback-only
hosted tests cover hidden defaults, membership, outsider denial, opt-in, revocation,
multiple devices, stale sessions and out-of-order updates. Fixture, widget and
HTTP repository tests cover lifecycle, status display, failed saves, request
mapping, stale data and late responses. The user confirmed that both signed-in
accounts display Online while both apps are foregrounded, and that when only
one account shares its status, the other account sees Online while the sharing
account sees Last seen hidden. The user also confirmed that backgrounding an
account changes its status from Online to last seen on the other device.
Further device lifecycle checks are tracked in [POST_MILESTONE.md](POST_MILESTONE.md).
