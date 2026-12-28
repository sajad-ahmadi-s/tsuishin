# Tsuishin • Paper for iOS

[Implementation plan](../../BRAND_REDESIGN_PLAN.md) · [Individual screens](screens/) · [Full comparison sheets](sheets/)

Open any screen by name or compare four states side by side. The images show proposed UI. Use the app’s localized labels, real permissions, system keyboard and safe areas. Treat portrait photos, sample content, timestamps and badges as illustrative.

## Navigation

- **Chats** opens the inbox. Pull down to find conversations. Compose opens New message, which includes New group.
- **Tap a portrait** in a direct or group chat to view the full photo and pinch to zoom. Initials appear when a photo is unavailable.
- **Tap the name** in a direct thread to open [Profile](screens/10-1-contact-profile.png). Under the portrait, place Message and Search messages together. Message returns to the thread. [Search messages](screens/04-2-search-messages.png) searches that conversation only. Selecting a match returns to the message and highlights it. Hide search when the callback is unavailable.
- **Tap a group title** to open Group details. Keep membership actions permission-aware. Do not expose call or video-call controls.
- **Tap the smiley** to insert emoji. Keep the system keyboard toggle in its place while the grid is open. Search and grid are the first implementation. Category shortcuts are optional. Long press a message for reactions.
- **Settings** opens the account profile, appearance and presence controls. Keep sign-out separate from everyday preferences.

## Rendering decisions

Use the [light conversation](screens/03-1-conversation.png) for canonical message spacing and the [dark conversation](screens/12-2-dark-conversation.png) for dark colors. Use one timestamp per message, in the caption row when present. Use one consistent send arrow. Keep the active tab unambiguous. Use transparent rows and inset hairlines for all browsing lists. Reserve rounded groups for Settings and profile sections. Never bake generated text, keyboard graphics, illustrations or mockups into the app.

### List and sheet rules

Use the [dark inbox](screens/12-1-dark-chats.png) as the layout reference for the [light inbox](screens/02-1-chats.png). Keep the leading Tsuishin title, Chats subtitle, filled compose control and bottom tabs. Target 76 pt rows, 52 pt avatars and 16 pt page gutters. Begin each hairline under the name. Apply this structure to contact, search, member and file rows.

Use Cupertino sheets for recipient selection, group creation, adding members and pinned messages. Preserve the expandable attachment picker inside its Cupertino route. It opens at 65% and snaps to 45%, 65% or 100%. See the [presentation table](../../BRAND_REDESIGN_PLAN.md#ios-presentation-by-task) for the other routes.

When references differ, follow these decisions.

- Keep the bottom navigation from Chats behind the conversation preview. Do not add a second tab switcher.
- At the authentication root, omit the back chevron. Keep the labels visible when fields contain text.
- In New group, drive chips, checks and counts from the same selection. Use the Group details layout for every role. Hide privileged actions for ordinary members.
- Use the profile header in sheet 10 with the conditional details in sheet 13. Stack Message and Search messages when larger text requires it.
- Keep the same layout in light and dark mode. Keep the compact Settings header and grouped preferences in both modes. Use the existing brand assets and the current theme names. Render the preview from the effective theme, including indigo outgoing bubbles.

## 01 · Access

Keep one form and switch modes in place. Use the original bundled calligraphy and wordmark. Registration requires an authentication change.

[![Access](sheets/01-launch.png)](sheets/01-launch.png)

[Launch](screens/01-1-launch.png) · [Sign in](screens/01-2-sign-in.png) · [Register](screens/01-3-register.png) · [Sign-in error](screens/01-4-sign-in-error.png)

## 02 · Find a conversation

Keep the three root tabs in order. Pull down to reveal chat search. Open the contact picker from compose.

[![Find a conversation](sheets/02-chats.png)](sheets/02-chats.png)

[Chats](screens/02-1-chats.png) · [Search](screens/02-2-chat-search.png) · [Contacts](screens/02-3-contacts.png) · [New message](screens/02-4-new-message.png)

## 03 · Write a message

Use a smiley in the field and swap it for a keyboard toggle. Composer emoji insert into the draft. Long-press emoji react to the message.

[![Write a message](sheets/03-conversation.png)](sheets/03-conversation.png)

[Conversation](screens/03-1-conversation.png) · [Emoji](screens/03-2-emoji-picker.png) · [Reply](screens/03-3-reply.png) · [Reactions](screens/03-4-reaction-menu.png)

## 04 · Find a message

Keep the date clear of pins. Tapping a result or pin reveals its message.

[![Find a message](sheets/04-conversation-preview.png)](sheets/04-conversation-preview.png)

[Preview](screens/04-1-conversation-preview.png) · [Search messages](screens/04-2-search-messages.png) · [Pin banner](screens/04-3-pin-banner.png) · [Pinned messages](screens/04-4-pinned-messages.png)

## 05 · Manage messages

Show actions permitted for the selection. Forwarding stages a draft for confirmation.

[![Manage messages](sheets/05-selection.png)](sheets/05-selection.png)

[Selection](screens/05-1-selection.png) · [Forward destination](screens/05-2-forward-to.png) · [Forward draft](screens/05-3-forward-draft.png) · [Delete confirmation](screens/05-4-delete-confirmation.png)

## 06 · Attach

Preserve selection order while switching tabs. Keep caption, preview and send controls above the keyboard.

[![Attach](sheets/06-gallery.png)](sheets/06-gallery.png)

[Gallery](screens/06-1-gallery.png) · [File](screens/06-2-file-picker.png) · [Camera](screens/06-3-camera.png) · [Caption](screens/06-4-caption.png)

## 07 · Media and delivery

Show file progress, cancellation and retry independently. Keep photos free of paper texture.

[![Media and delivery](sheets/07-transfers.png)](sheets/07-transfers.png)

[Transfer](screens/07-1-transfers.png) · [Photo viewer](screens/07-2-photo-viewer.png) · [Recording](screens/07-3-voice-recording.png) · [Playback and retry](screens/07-4-voice-playback-retry.png)

## 08 · Groups

Use the shared thread with sender labels. Hide unavailable editing controls.

[![Groups](sheets/08-new-group.png)](sheets/08-new-group.png)

[New group](screens/08-1-new-group.png) · [Group chat](screens/08-2-group-conversation.png) · [Details](screens/08-3-group-details.png) · [Edit group](screens/08-4-edit-group.png)

## 09 · Membership

Derive actions from membership and role. Require confirmation for ownership transfer.

[![Membership](sheets/09-add-members.png)](sheets/09-add-members.png)

[Add members](screens/09-1-add-members.png) · [Member actions](screens/09-2-member-actions.png) · [Transfer ownership](screens/09-3-transfer-ownership.png) · [Member view](screens/09-4-member-view.png)

## 10 · Profiles

Use one shared attachment section. Only the account owner edits their photo and display name.

[![Profiles](sheets/10-contact-profile.png)](sheets/10-contact-profile.png)

[Photos](screens/10-1-contact-profile.png) · [Files](screens/10-2-shared-files.png) · [Music](screens/10-3-shared-music.png) · [Edit profile](screens/10-4-edit-profile.png)

## 11 · Preferences

Use the existing theme and accent enums as the definitive list. Persist selections and keep the outgoing Paper fill indigo.

[![Preferences](sheets/11-settings.png)](sheets/11-settings.png)

[Settings](screens/11-1-settings.png) · [Theme](screens/11-2-theme.png) · [Accent color](screens/11-3-accent.png) · [Presence](screens/11-4-presence.png)

## 12 · Paper after dark

Resolve System dark to Paper Dark. Retain manual theme choices and use light foregrounds on indigo.

[![Paper after dark](sheets/12-dark-chats.png)](sheets/12-dark-chats.png)

[Chats](screens/12-1-dark-chats.png) · [Conversation](screens/12-2-dark-conversation.png) · [Settings](screens/12-3-dark-settings.png) · [Sign in](screens/12-4-dark-sign-in.png)

## 13 · Profile details and visibility

Render only the details the contact has shared. Omit the entire section when empty. Keep sharing switches on the owner’s profile only. The wheel is an iOS design proposal for the existing date picker.

[![Profile details](sheets/13-contact-details.png)](sheets/13-contact-details.png)

[Contact details](screens/13-1-contact-details.png) · [Limited profile](screens/13-2-limited-profile.png) · [Edit details](screens/13-3-edit-details.png) · [Birthday](screens/13-4-birthday.png)

## Flutter implementation notes

The app uses original generated artwork in [fibers.png](../../../assets/branding/fibers.png) and [landscape.png](../../../assets/branding/landscape.png). The reference screens stay outside the runtime bundle. The landscape is anchored to the physical right, with a plain canvas for high contrast. System brightness controls automatic Paper appearance. Explicit Paper stays light.

The Settings profile row uses the account name and a localized profile link. The profile summary does not expose email. Attachment and voice actions require the corresponding repository, so the offline demo omits them. Demo registration simulates confirmation without sending email.

Apply the [registration migration](../../../supabase/migrations/20261229000000_registration_profiles.sql) before enabling signup against a Supabase environment. It provisions a profile on confirmed signup and preserves existing names. The [SQL regression test](../../../supabase/tests/registration_profiles.sql) rolls back its fixtures. Verify email delivery, confirmation links and sign-in against the target environment before release.
