# Milestone 7

## Progress

- [x] Add shared pin and unpin actions for direct and group conversations.
- [x] Show the pinned message banner and navigate to the original message.
- [x] Restrict pin reads and writes to current members. Clear pins when messages are deleted.
- [x] Test pin state, menu interaction, and rollback-only database authorization on an isolated PostgreSQL fixture.
- [x] Apply the pin migration to the demo project and run rollback-only hosted permission checks.
- [x] Apply the multi-pin migration and verify member access and deletion with rollback-only hosted checks.
- [x] Add optimistic pin updates with rollback and padded message navigation highlights.
- [x] Verify pin synchronization on two simulators (user confirmed).
- [x] Connect voice recording, cancellation, attachment upload, and playback with permission and interruption handling.
- [x] Run Flutter analysis, voice fixture tests, and iOS simulator and Android debug builds.
- [ ] Verify voice behavior on physical devices.
- [x] Complete independent fixture checks for text forwarding, selection, and pins.
- [x] Implement independent attachment copies for forwarding, with source and destination membership checks and retry identity.
- [x] Apply the forwarded-attachment migration to tsuishin-demo and run rollback-only hosted permission checks.
- [ ] Verify media forwarding between two simulators.
  - Receiver photo display, attribution, and independence from the original were confirmed.
  - Sender cache hydration was corrected. Recheck sender display and file forwarding on both simulators.

## Pin behavior

Each conversation supports multiple shared pins. Any current member can pin or
unpin a message. The banner shows the latest pin and opens a list of all pins.
Both pin migrations are applied to tsuishin-demo. The app restores confirmed
pins from the account’s local conversation cache and refreshes the list
alongside the timeline. Pin changes require a live connection.

Media forwarding uses a separate uploaded copy. The new migration rejects
filename-only forwarding from older clients. Its rollback-only permission and
retry checks passed on an isolated PostgreSQL fixture and on tsuishin-demo.
Photo and PDF forwarding authorization checks also passed on the demo project.

Physical-device checks are tracked in [POST_MILESTONE.md](POST_MILESTONE.md).

The pin interface redesign is deferred to the post-milestone work.

Notifications and translation are deferred to [POST_MILESTONE.md](POST_MILESTONE.md).
