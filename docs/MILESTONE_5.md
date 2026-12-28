# Milestone 5 — Attachments and profiles

## Project Structure

```text
lib/features/direct_messages/
├── cubit/
├── data/
├── logic/
├── models/
├── view/
└── widgets/
```

```text
lib/features/profile/
├── cubit/
├── data/
├── logic/
├── models/
├── view/
└── widgets/
```

App-level composition stays in `lib/app`; reusable controls live in
`../ui_kit`; authorization and storage policies live in `supabase/`.

## Steps

1. [x] Add read-only other-user profile entry from the conversation and directory,
   with explicit conversation navigation and no creation side effect on viewing.
2. [x] Add authorized attachment metadata and private storage with lifecycle rules.
3. [x] Add gallery, camera, and file selection with size/type validation.
4. [x] Add upload/download progress, cancellation, retry, and cleanup.
5. [x] Add timeline media and file presentation, previews, and full-image viewer.
6. [x] Add profile attachment categories, with music only for supported audio.
7. [x] Verify permissions, failures, account isolation, and two-client flows
   using hosted checks, fixtures, and simulator checks.

Physical-device work is tracked in [POST_MILESTONE.md](POST_MILESTONE.md).

## Current implementation

The chat avatar and directory profile action open a read-only contact profile.
The profile shows the name and available avatar from the selected contact. Its
Message action returns to the existing conversation or explicitly opens one from
the directory. Existing conversations also show shared attachments below the
profile header. An open profile does not automatically refresh.
Fixture tests cover both entry points and verify that viewing creates no chat.
The checklist records implementation progress. Live verification remains open.

The attachment migration is applied to tsuishin-demo. It adds a private bucket, participant-scoped
reads, owner-scoped upload reservations, validation, idempotent finalization, and
pending-upload cancellation. Synthetic hosted authorization checks run inside a
transaction that rolls back. Typed metadata supports account-scoped cache
serialization and deletion redaction. Native gallery, camera and file picking,
20 MB validation, and authenticated streamed upload/download code have fixture
coverage, including retries, progress, cancellation and account switching.
The UI kit has photo-bubble and zoomable-viewer components. Pending-upload
cancellation claims the reservation before deleting bytes; a draft server cleanup
function handles objects belonging to deleted messages. Fixture tests cover
authorization, retry and error handling. The signed-in app supplies the same
attachment repository to message reads and the conversation composer.
Conversation presentation supports photo previews,
zooming, file download and saving, transfer cancellation and retry, with fixture
and widget coverage. Deleted-message cleanup runs after deletion and failed
cleanup can be retried. When the owner opens the inbox, the app also retries
cleanup of deleted objects and uploads abandoned for at least 24 hours; this
is owner-driven, not a scheduled server job. The cleanup function is deployed.
The bucket is confirmed private and limited to 20 MiB. The user confirmed
photo sending, opening, zooming, and message deletion on both simulators.
File transfers, storage-object removal, and broader two-simulator checks remain open.

The attachment sheet now shows a recent-photo grid, a live rear-camera tile,
and a floating source bar. It supports up to ten photos, sends them in order,
and queues them in the conversation with individual circular progress, cancellation,
and retry. Upload queues remain available while navigating between chats during
the signed-in session. It falls back to the system
photo picker when library access is unavailable. Inbox previews identify photos
without exposing generated filenames. The optimized inbox preview query has
passed a rollback-only database test and is deployed to tsuishin-demo. Older schemas use
the existing participant-scoped message and attachment queries as a fallback.
Earlier fixture-based integration tests passed on both simulators, but the user
reported that the actual drag handle, header, and sending were broken. The revised
handle, header, and in-chat upload flow need fresh visual and live transfer checks.
Physical camera checks remain deferred.

Gallery photos with unusable library titles now receive a safe filename. A
simulator integration test has prepared two real library photos; live delivery
still needs a two-simulator check. New gallery photos store their dimensions in
the deployed attachment metadata migration, allowing matching placeholders
while downloading. Older attachments and images the device cannot decode
fall back to a fixed aspect ratio. Multi-file selection remains open.

The sender reuses image bytes from the signed-in session while upload and
confirmation overlap. New images carry a private, small preview in attachment
metadata, so receivers can display it during download; the preview migration is
deployed. Images sent before this change do not have server-side previews.
Live visual verification on both simulators remains open.
Photo widgets now reserve their aspect-correct size inside message bubbles from
the start of an upload through confirmation and subsequent preview loading.
Widget coverage checks that a confirmed photo does not move earlier messages
or trigger another download. The inbox keeps its loading skeleton while an
empty cache is checked against the live inbox.
Upload and photo-download progress updates now rebuild only their controls;
tests verify that the photo widget remains stable as progress changes.

## Shared attachments on contact profiles

Existing conversations show a read-only shared attachments section on the
contact profile. Photos, files, and supported audio are paginated separately.
The Music tab appears when supported audio exists. Opening an item uses the
same private download and preview controls as the conversation. Viewing a
directory profile without an existing conversation does not create one.

The query uses the existing participant-scoped attachment and message policies.
The shared photo grid and photo viewer were checked on iPhone 18 Pro and
iPhone 18 Pro Max using the signed-in demo accounts. The empty Files state was
checked on the first simulator. Category switching, pagination, conditional
Music visibility, errors, retries, and stale responses have fixture coverage.
The hosted attachment and message read policies were inspected in a read-only
transaction. The full app suite passed with 166 tests and `flutter analyze`
reported no issues.

## Verification update

- [x] Apply the profile-details migration to tsuishin-demo.
- [x] Run rollback-only hosted profile privacy and attachment authorization
  checks, including participant and outsider access.
- [x] Send a synthetic text file and WAV from iPhone 18 Pro and download
  byte-identical copies on iPhone 18 Pro Max using the app repositories.
- [x] Delete the synthetic messages and remove their stored objects and
  attachment records through the cleanup lifecycle.
- [x] Cover transfer failures, cancellation, retry, account isolation, and
  profile consent in automated tests.
- [x] Allow full photo-library access and verify the photo grid and drag-to-expand
  sheet on both simulators.
- [x] Open the native file picker on iPhone 18 Pro Max without selecting a file.
- [x] Verify the populated Music tab and native file-save dialog on both
  simulators using an isolated local fixture app. The save dialog accepted the
  sample file and returned to the file view on each simulator.

The profile now supports optional birthday and bio, and explicit sharing
controls for email, birthday, and bio. Details default to private. Profile
search opens the selected message in the existing conversation. Photo grids
show shimmer placeholders while loading, and modal close actions use the
leading edge.

The hosted transfer check used the repository layer with synthetic data.
It does not verify native picker or save dialogs. The integration runner
cleared the simulator app sessions, so the apps were restored afterward.
The separate local fixture check used the app's shared attachment section and
file view with the native file picker plugin. It did not verify audio playback
or physical-device behavior.
Physical-device checks remain in [POST_MILESTONE.md](POST_MILESTONE.md).
