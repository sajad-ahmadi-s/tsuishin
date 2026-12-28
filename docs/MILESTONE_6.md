# Milestone 6 — Groups

## Project Structure

```text
lib/features/groups/
├── cubit/
├── data/
├── models/
└── view/
```

The existing direct-message inbox and thread own the shared chat experience.
The group feature supplies creation and details. The UI kit supplies the
conversation controls. Database permissions live in `supabase/`.

## Steps

1. [x] Support multiple photo selections and native multi-file selection with
   independent upload progress and retry.
2. [x] Show direct and group conversations together, ordered by activity, with
   shared search, unread counts, previews, and the same thread screen.
3. [x] Add group creation, owner-controlled name and photo editing, and adding
   members. Start a group from the compose screen. Show sender names in group threads.
4. [x] Reuse messaging, replies, reactions, attachments, and forwarding in
   group threads. Include groups as forwarding destinations.
5. [x] Apply the group migration to tsuishin-demo.
6. [x] Run Flutter analysis and app tests, including group and batch fixtures.
7. [x] Run the migration chain and rollback-only group authorization checks on
   isolated PostgreSQL.
8. [ ] Verify group creation, membership updates, photo changes, messaging,
   unread counts, and batch uploads between two signed-in simulators.

## Access and behavior

Only members can read or send to a group. The owner can rename the group,
change its photo, and add members. Newly added members can read existing
history. Group read ticks indicate that all other current members have read
the message. Removing members and transferring ownership are outside this
milestone.

The hosted migration was applied with approval. Read-only hosted checks confirmed
that group functions allow authenticated access and deny anonymous execution.
The iOS simulator build launched on iPhone 18 Pro and Pro Max.
Local SQL checks used a
minimal Supabase-compatible PostgreSQL fixture and did not exercise hosted
Storage or Realtime.

Physical-device checks remain in [POST_MILESTONE.md](POST_MILESTONE.md).
