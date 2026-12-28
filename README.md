# Tsuishin · 追伸

A Flutter messenger for iOS and Android. Open a conversation, jump to a search result and scroll in either direction. Tsuishin reads cached messages first and loads additional pages around the selected message.

<p>
  <img src="docs/design/paper/screens/02-1-chats.png" width="29%" alt="Paper inbox design">
  <img src="docs/design/paper/screens/03-1-conversation.png" width="29%" alt="Paper conversation design">
  <img src="docs/design/paper/screens/12-2-dark-conversation.png" width="29%" alt="Dark conversation design">
</p>

[Paper design mockups](docs/design/paper/README.md) · [Shared Flutter UI Kit](https://github.com/sajad-ahmadi-s/ui_kit)

## Try the demo

Use Flutter 3.50.2 with Dart 3.14.2. Clone both repositories side by side for the local package dependency. The demo runs without Supabase or Firebase credentials.

```sh
git clone https://github.com/sajad-ahmadi-s/ui_kit.git
git clone https://github.com/sajad-ahmadi-s/tsuishin.git
cd tsuishin
flutter pub get
flutter run --dart-define=TSUISHIN_DEMO=true
```

Sign in with `demo@example.test` and `tsuishin-demo`. The demo resets on restart. Use **New message** to find Aya, send a message and check the inbox preview.

## Explore the code

- [Conversations](lib/features/direct_messages) supports replies, reactions, pins, saved messages and scheduled delivery.
- [Local storage](lib/core/storage) uses Drift to isolate cached data by account.
- [Media](lib/features/attachments) includes multi-photo selection, captions and image editing shared with avatar flows.
- [Groups](lib/features/groups) handles roles, membership and ownership transfers.
- [Supabase migrations](supabase/migrations) define the hosted schema and access policies. [Delivery setup](docs/MESSAGING_DELIVERY.md) covers optional integrations. Android push and language processing require external configuration. Apple push is disabled.

## Development

```sh
flutter analyze
flutter test
```

After changing localization files or mapped models, run `flutter gen-l10n` or `dart run build_runner build` respectively.

## Hosted configuration

For a live build, apply the migrations to your own Supabase project. Copy `config/dev.example.json` to `config/dev.json` and fill in the project URL and publishable client key. Keep server credentials out of the app.

```sh
flutter run --dart-define-from-file=config/dev.json
```

Use disposable test accounts. The hosted attachment test requires `VERIFY_HOST` to match the host of your test project in addition to its phase, account and tag parameters.

## Tsuishin UI kit

The app depends on the sibling Flutter package `../ui_kit`. Keep both
directories together. Feature widgets live under `lib/features/`. Branding, navigation
and cross-feature widgets live in `lib/app/widgets/`. Run the app gallery on a configured Flutter device
with `flutter run -t tool/gallery/main.dart`. Run the generic catalog with
`flutter run` from `../ui_kit/example`.

## Direct messaging development

Run the local Supabase integration suite from the project root:

```sh
supabase start
python3 tool/test_local_direct_flow.py
```

The suite creates temporary Auth accounts and matching directory profiles,
checks messaging and membership, then deletes the accounts. To try two clients
manually, create email/password accounts in Supabase Auth and add a row to
`public.profiles` for each account with its Auth user ID and display name.
Configure the app with the project's URL and publishable key.

Tsuishin analysis and widget tests cover the shared UI kit integration. The supplied kit tests also passed separately.

### Offline reading

Live builds save confirmed inbox summaries and up to 1,000 confirmed messages per
conversation in Drift. Files are scoped by Supabase host and authenticated account.
Previously loaded conversations are restored before the network refresh. A saved
messages banner indicates that the restored data may be out of date.

Sign out retains the account cache for later offline reading with a restored
session. Switching accounts opens a separate store. The outbox stores pending texts separately from confirmed messages and retries them while the app is running.

The initial schema is recorded in `drift_schemas/drift_schema_v1.json`.
Native offline restart and account switching still need device verification.

### Profile photos

Open Settings → Profile to choose or remove a photo. JPEG, PNG and WebP images
up to 5 MB are supported. Photos use a private Supabase bucket and stable storage
references, with temporary viewing URLs resolved by repositories. Photo changes
save immediately. An edited display name is saved separately with Save.

Apply the profile migrations before using these controls on another backend.
Authorization checks are in supabase/tests/profile_photos.sql and roll back
all synthetic rows. Native picker behavior still needs physical-device testing.

### Message replies

Swipe a message to reply. Cancel the quote with its close icon, or send the draft
with the quote attached. Tap a sent quote to return to the original message,
including earlier history. Failed replies retain their original retry ID and
reply target. Long press message text for the emoji strip and message actions.

Apply the message reply migration on another backend before using this feature.
Rollback-only authorization checks are in supabase/tests/message_replies.sql.

### Message reactions

Double-tap message text to toggle ❤️. Long press opens the emoji strip and
message actions; its chevron expands the full searchable picker. Tap an existing selected reaction to remove it, or long press the message to
choose another emoji. Counts and your selections restore with cached messages.
Reaction failures can be retried on their message. Preview reactions are read-only.

Apply the message reactions migration when setting up another backend. The
rollback-only policy checks are in supabase/tests/message_reactions.sql.

### Message deletion

Long press an own message and choose Delete, then confirm. Deletion is
for everyone and leaves a Message deleted placeholder. Quotes are redacted,
reactions are removed, and failed deletion requests can be retried individually.
Confirmed deletions restore from the offline cache and reconcile on reconnect.

Apply `20261217050000_message_deletion.sql` before using this feature on a backend.
Rollback-only authorization checks are in `supabase/tests/message_deletion.sql`.

### Conversation search

Use the magnifying glass in a conversation's navigation bar to search confirmed
message text in that conversation. Matching is literal and case-insensitive.
Submit with the keyboard or arrow button. Results page from newest to oldest;
select one to load its history and jump to the original message.

Online search covers server history. If unavailable, a notice identifies results
from this account's cached history only. Deleted messages and unsent drafts are
excluded. A new submission retries full-history search after reconnecting.

The search migration is `20261217060000_message_search.sql`. Rollback-only hosted
scope and authorization checks are in `supabase/tests/message_search.sql`.

### Independent accent color

Settings → Accent color offers Theme default or seven fixed accents. A fixed
accent stays selected when switching themes and restores when reopening the app.
It applies to actions, focus states, message tints and branding gradients in both
light and dark modes. Choose Theme default to follow the selected theme's palette.
A failed save keeps the previous choice and exposes Retry.

### Message actions and full reactions

Long press a confirmed message to open the emoji strip and action menu. The down
chevron expands the full searchable emoji catalog. Double-tap message text for a
heart. Reply, Copy Text, Forward, Select and owner-only Delete are available.
Selection supports multiple messages, chronological copying and forwarding, and
bulk deletion for owned messages. Forwarded copies retain author attribution and
failed forwards can retry without duplicating confirmed copies.

Apply `20261217070000_full_reactions.sql` and
`20261217080000_forward_messages.sql` on another backend before using these flows.
Rollback-only permission checks are in `supabase/tests/message_actions.sql`.

### Online status and last seen

In Settings, **Online status and last seen** defaults to Nobody. Choose People I
message to share your status with participants in your existing conversations.
Changing back to Nobody removes your stored presence sessions. Status refreshes
about every 30 seconds and expires after 90 seconds without a heartbeat; an
unclean disconnect can therefore take up to 90 seconds to appear offline.

Apply `20261217100000_presence.sql` and `20261217110000_presence_order.sql`
on another backend. The rollback-only privacy checks are in
`supabase/tests/presence.sql`.

## License

Original code is [MIT licensed](LICENSE). The [emoji catalog notice](supabase/third_party/emoji_catalog.LICENSE) and dependency licenses apply to third-party material.
