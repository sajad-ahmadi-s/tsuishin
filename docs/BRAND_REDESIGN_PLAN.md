# Tsuishin • Washi and indigo

Reproduce the Kyoto chat mockup in the existing iOS conversation screen first. The signature is a warm, fibrous sheet behind clean ivory and indigo messages. A small vermilion sun, misty blue mountains and a pine sit at the foot of the conversation. The header and composer frame the scene in solid ivory. Carry the same ink, spacing and controls into the rest of Tsuishin once the thread works at phone scale.

The **light Paper theme with the default accent** is the visual reference. Dark Paper is an adaptation. The [brand research](design/JAPANESE_PAPER_RESEARCH.md) provides background. This plan supersedes the pale green outgoing bubble proposal.

## 1. Establish the comparison

- [ ] Continue on `feat/japanese-paper-brand-redesign`. Record HEAD and the working diff before implementation. At review, HEAD was `61558dc`. Local work already adds Paper Dark, message surface roles, accent preservation, tests and [device checks](POST_MILESTONE.md). Review and build on those changes without resetting them.
- [ ] Use the [Paper mockup index](design/paper/README.md) and [updated thread](design/paper/screens/03-1-conversation.png) for review. These supersede the original image with unsupported actions. Keep all reference PNGs out of the application bundle.
- [ ] Capture the current thread at 375 × 812 and 430 × 932 logical pixels with default text size, keyboard closed, then open. Record simulator, OS, locale, theme and test results. Reuse identical fixture data and viewport sizes after each pass.
- [ ] Use a deterministic test fixture with Yui Tanaka online, a portrait, one centered Today chip and the following chronological messages. Use a local, rights-cleared 4:3 Kyoto street photo. Keep fixture content out of production data and localization.

| Local time | Side | Content |
| --- | --- | --- |
| 3:12 PM | Incoming | Made it to Kyoto! |
| 3:13 PM | Outgoing, read | How’s the rain? |
| 3:14 PM | Incoming | Photo with caption “It just stopped ☁️” |
| 3:16 PM | Outgoing, read | Looks like a postcard. |
| 3:17 PM | Incoming | Tea at our usual spot? |
| 3:18 PM | Outgoing, read | See you there at 4! |

Compare at equal logical width. Match hierarchy, bubble silhouette, photo framing and relative spacing. Keep the live timeline bottom-anchored. The illustration may be partially covered by messages. Never insert a blank footer or move the latest message to expose the art.

## Project Structure

```text
lib/features/direct_messages/
├── view/
│   ├── direct_thread_page.dart       # Shared direct/group screen and insets
│   ├── conversation_preview.dart     # Preview parity
│   ├── conversation_search_page.dart
│   ├── inbox_page.dart
│   └── contacts_page.dart
└── widgets/
    ├── conversation_wallpaper.dart   # Proposed static artwork layer
    ├── message_timeline.dart         # Reversed list, dates, drafts and receipts
    ├── message_actions.dart          # Long-press preview
    ├── pinned_message_banner.dart
    └── chat_loading.dart

lib/features/attachments/
└── view/
    ├── message_attachment.dart
    ├── attachment_upload_bubble.dart
    └── attachment_sheet.dart

lib/features/settings/
└── view/
    └── settings_page.dart
```

App theme resolution lives in `lib/app/app_theme_data.dart` and `lib/app/tsuishin_app.dart`. Keep messaging and Paper styling in Tsuishin. Generic controls belong in the sibling `../ui_kit` package. Use its public `ui_kit.dart` exports. Tsuishin owns artwork, localization, profile navigation, presence, permissions, attachment handling and voice recording.

Follow the [repository rules](../../ui_kit/docs/rules/AGENTS.md), [architecture](../../ui_kit/docs/rules/architecture.md) and [four principles](../../ui_kit/docs/rules/four_principles.md). Keep UI → Cubit/Bloc → Repository → External intact. Use package imports and small declarative widgets. The visual changes need no new state layer, preference or dependency. Registration has separate authentication requirements below.

## 2. Make both message directions readable

Start in `lib/app/paper_theme.dart`. These are prototype sRGB values for visual review. Reuse existing roles where indicated. Scope new foreground roles to messages.

| Surface or role | Paper | Paper Dark |
| --- | --- | --- |
| Canvas • `cream0` | `#F7EFE4` | `#1D201F` |
| Header, composer, date and `incomingMessage` • `cream1` | `#FFFAF5` | `#292D2B` |
| Hairline • `cream2` | `#DED4C8` | `#484D47` |
| Incoming text • `ink0` | `#16171D` | `#F6EFE6` |
| Incoming metadata • `ink2` | `#605C59` | `#C1BDB7` |
| `outgoingMessage` | `#303D80` | `#354784` |
| Outgoing text and read checks | `#FFFFFF` | `#FFFFFF` |
| Outgoing time and secondary labels | `#E1E6FF` | `#E1E6FF` |
| Default control accent | `#253674` | `#BAC7FF` |

- [ ] Keep the existing `_messageOutgoing` override independent of `sage3` and preserve it through `withAccent`. Keep all other themes’ existing fills and matching foregrounds. Use the effective theme to identify Paper styling, including after accent changes. Avoid comparing raw colors or branching on names in individual widgets.
- [ ] Resolve the text, secondary label and receipt colors alongside the bubble fill. Treat borderless media, overlay timestamps and independently filled quote cards as separate surfaces. Preserve pending, sent, read and failed semantics, including a visible failure icon and retry affordance on indigo.
- [ ] In `test/paper_theme_test.dart`, replace the assumption that `ink0` works on both fills. Test the actual pairs with default and custom accents, including composited translucent backgrounds. Require 4.5:1 for normal text and 3:1 for large text and meaningful graphics. Update exact palette expectations only for intentionally changed roles.
- [ ] Resolve System light → Paper, System dark → Paper Dark, explicit Paper → light Paper. Preserve all other explicit selections including Midnight. Apply the saved accent once. Currently Cupertino uses `selected` while Material and `UiTheme` use `effective`. Give all three the same resolved brightness and palette, including after a live system change. Verify `UiSelect` and `UiColorPicker` still restore saved choices after restart.

### Shared list layout for both appearances

The [dark inbox](design/paper/screens/12-1-dark-chats.png) defines the geometry for the [light inbox](design/paper/screens/02-1-chats.png). Use the same widget tree, spacing, title hierarchy, density and gestures in both modes. Change semantic colors and paper artwork only. These rules take precedence over incidental differences in the reference images.

- [ ] In `lib/features/direct_messages/view/inbox_page.dart`, align Tsuishin at the leading edge with Chats beneath it, a filled indigo rounded-square compose button at the trailing edge, and search revealed on pull-down. Keep the existing bottom tabs and one active indicator. Give Contacts the same title hierarchy.
- [ ] Keep `ConversationRow` transparent. Update the current 44 pt portrait to 52 pt and use 12 pt between portrait and text. Use 16 pt total outer gutters, counted once across parent and row. Target 76 pt minimum height with room to grow for larger type. Use 17 pt semibold names, 15 pt secondary previews, 13 pt timestamps and solid contrast-tested unread badges. Default to a single preview line at standard size. Preserve accessible unread counts, pressed feedback and long press.
- [ ] Draw one physical-pixel separator between visible rows, from the text column (80 pt from the leading edge at standard size) to the trailing gutter. Mirror in RTL. Compute the inset from actual layout. Skip the final divider and avoid doubling section boundaries. Apply after filtering so hidden entries leave no lines.
- [ ] Use flat rows for Contacts, recipient and member pickers, group rosters, search results, pinned messages and file lists. Align dividers with each row’s text column. Do not add individual fills, rounded outlines or shadows. Keep rounded containers for grouped Settings and profile sections, message bubbles and contextual overlays. Use a single container per group with dividers inside. Keep Settings compact in both themes.
- [ ] Compare both inboxes using identical fixtures at each target size. Verify equal row bounds, aligned baselines and divider positions. Check one result, no results, long names, unread counts, RTL and large text.

### iOS presentation by task

| Flow | Presentation | Behavior |
| --- | --- | --- |
| New message, New group, Add members, Forward to, Pinned messages | `showCupertinoSheet` | Use `scrollableBuilder` and connect its controller to the primary list. Keep close, swipe dismissal and typed results. |
| Gallery, File, Camera | Existing `showCupertinoSheet` with `AttachmentDraggableSheet` and `UiBottomSheet` | Preserve 45%, 65% and 100% of available sheet height. Open at 65%. |
| Contact profile and conversation search | `CupertinoPageRoute` | Preserve back swipe, return the selected match and reveal it in the original thread. |
| Delete confirmation | `CupertinoActionSheet` in `showCupertinoModalPopup` | Separate Cancel from the destructive choice. Preserve permission checks. |
| Ownership transfer | `CupertinoAlertDialog` | Name the recipient and require explicit confirmation. |
| Emoji entry and message reactions | Inline keyboard replacement and anchored context menu respectively | Keep draft insertion separate from reacting. |

- [ ] Keep route ownership in the app. Use UI kit surfaces for paper styling. Avoid wrapping standard Cupertino sheets in a second draggable panel. Use one handle and one safe-area inset. Keep the opening transition, dimming and prior route visible.
- [ ] In `direct_thread_page.dart`, retain `enableDrag: false` for attachments only. Let `attachment_draggable_sheet.dart` own resizing and hand off scrolling to the active tab via its controller. Preserve the top gap, `shouldCloseOnMinExtent: false`, explicit dismissal, selection order, camera lifecycle and caption return. Avoid competing vertical gestures.
- [ ] Test opening, scrolling, drag dismissal, cancel, keyboard avoidance and returning a selection for each sheet. Verify the picker opens at 65%, snaps to either limit, scrolls at full height and preserves selected media through tab changes. Test both appearances.

## 3. Build the message and photo treatment in Tsuishin

- [ ] **Shape.** Retain `MessageBubble`, its custom painter and 84% width ceiling. Shrink short messages to content. Start at 16 pt outer gutters, 10–14 pt between turns, 14 × 9 pt horizontal/vertical text padding and 18–20 pt radii. Draw a short curved lower tail on the speaker’s side. Give ivory bubbles a faint warm shadow and fine edge. Keep indigo solid with a matching tail and no pale outline. Preserve failed borders.
- [ ] **Type.** Use the iOS system body face at 17 pt with about 22 pt line height for text, captions and input. Use 12–13 pt metadata. Scope these styles to messaging instead of changing the kit’s 14 pt body token globally. Verify Japanese system fallback, emoji, Vazirmatn and mixed RTL text at larger sizes.
- [ ] **Foreground propagation.** Both `MessageBubble` and `MessageText` currently impose `ink0`. Let message text inherit the resolved bubble style while preserving standalone text and native selection. Pass explicit matching colors to captions, sender and forwarded labels, timestamps and checks. Check voice controls, document names, transfer bytes, replies and reactions on their actual backgrounds.
- [ ] **Time and receipts.** The current column puts `_MessageTimestamp` below every body. Place time and checks at the trailing baseline beside short text or a short caption with an 8 pt minimum gap. If the row cannot fit, wrap the content and give metadata its own trailing line. Use directional alignment, actual text scaling and locale. Keep arbitrary widget bodies, quotes and reactions on a safe stacked layout. Preserve selection, double tap and long press.
- [ ] **Photos.** Use `PhotoAttachment` and `MediaFrame`. For captioned media, target about 72% of screen width within the bubble limit, a 3–4 pt inner frame, rounded image corners and a compact caption beneath. Preserve source aspect ratio and reserve dimensions through loading, transfer and retry. Keep uncaptioned media borderless with readable overlay metadata. Preserve viewer transitions and transfer controls.
- [ ] Compare the same outgoing message across `MessageTimeline`, pending and failed drafts, `AttachmentUploadBubble`, conversation preview and context menu. Acknowledgement must not change its colors, caption position or width unexpectedly.

## 4. Frame the conversation

### Header and date

- [ ] In `direct_thread_page.dart`, replace the floating glass arrangement for Paper threads with a continuous ivory bar, bottom hairline and indigo back chevron. Move the trailing avatar beside the back control. Use a 44–48 pt portrait with initials fallback, a leading-aligned 19–20 pt semibold name and a 14–15 pt secondary line. Show a small green dot with localized online text only when presence confirms it. Preserve last seen, unavailable, group subtitle and profile taps.
- [ ] Adapt `ChatNavigationBar` and `ChatTitle` with a scoped layout option where needed. Preserve other callers and selection mode with count, copy, forward and permitted delete. The mockup’s phone and video glyphs have no actions in this thread. Omit them and give the title the available width. Retain native status bar, back gesture and safe areas.
- [ ] Replace the fixed top padding plus 64 calculation with one shared header extent if height changes. Account for the status area once. Use that extent for timeline padding, pins, notices and `FloatingDate`. Keep the date centered 12 pt below the bar when unpinned. Check day boundaries and cached refresh for duplicate chips or jumps.

### Contact details and search

- [ ] Make the avatar and name one accessible profile target. In [Contact details](design/paper/screens/10-1-contact-profile.png), use `ContactProfilePage` and `ContactProfileHeader` to place Message and Search messages below the portrait. Show only [shared profile details](design/paper/screens/13-1-contact-details.png) above the attachments. Keep [visibility switches](design/paper/screens/13-3-edit-details.png) on the owner’s profile. Use the existing `onSearch` callback and hide the action when unavailable.
- [ ] Open [conversation search](design/paper/screens/04-2-search-messages.png) scoped to the current thread. Keep cached-only feedback, empty results, retry and pagination. Selecting a match returns to the thread and highlights it. Keep inbox filtering separate.

### Composer

- [ ] Use a full-width ivory bottom surface extending through the home indicator inset, a fine top rule, outlined circular plus, pale pill field with localized placeholder and a separate filled indigo mic button. Start with 12 pt side padding, 8 pt gaps and 44 pt minimum hit areas.
- [ ] In `MessageComposer`, move the current suffix mic/send action outside the field for this treatment. Wire plus to the existing attach callback. Keep action availability tied to callbacks. Place a smiley inside the trailing edge of the input. Keep it available independently of attachments. Toggle between the keyboard and the existing searchable `EmojiPicker` currently used by `MessageContextMenu`. In the composer, insert at the saved selection, replace selected text, advance the caret past the full emoji sequence and preserve draft, reply and focus. Keep reaction selection separate. Test empty drafts, flags, skin tones, joined emoji, RTL and keyboard dismissal. Preserve the one-to-five-line field, focus, validation, disabled state and send transition for text or staged forwards.
- [ ] Keep `VoiceRecordingComposer`, reply/forward previews, cancellation and selection behavior. Retain one owner for keyboard insets. Check the last message and `JumpLatest` against the actual growing bottom bar, keyboard and safe area. Avoid double padding with the existing extended Scaffold.

## 5. Add the washi and landscape

- [ ] Prepare two original or licensed assets under `assets/branding/` and register their exact paths in the app’s `pubspec.yaml`. Record authorship, rights and export dimensions. Use a small seamless transparent fiber tile and a separate transparent wide landscape with a soft upper fade. Keep the photo inside the message only.
- [ ] In the thread body Stack, place one noninteractive, semantics-excluded wallpaper behind both loading and populated states. Paint the warm canvas, tile the fibers at a starting opacity of 2–4%, then anchor the landscape at the lower right immediately above the resting composer. Keep bars, bubbles, photos and menus free of grain.
- [ ] At portrait size, keep misty layered blue-gray ridges in the bottom 12–16% of the viewport. Place a small muted vermilion disc around 71% of the width, just above the ridges, and crop the pine naturally at the right edge. Preserve aspect ratio across widths. Keep the artwork physically right in RTL while mirroring controls as appropriate.
- [ ] Keep the scene fixed during scroll, independent of message count. Let the keyboard cover it without squeezing it into the reading area. Use subdued lighter washes on dark paper and a plain canvas for high contrast or missing assets. Keep non-Paper wallpapers unchanged.
- [ ] Cache decoded assets at display scale. Isolate static painting from scroll and transfer updates. Check seams, cold opening, route transitions and sustained scrolling in profile mode. Avoid animated noise, per-row images and additional full-screen blur.

### Login and registration

- [ ] In `lib/features/login/view/login_page.dart`, retain `PostscriptLogo`, `TsuishinWordmark` and the localized tagline. Center a bounded, scrollable form above the landscape. Use `UiSegmentedChoice` for Sign in and Register in the same page. Keep labels visible during entry and clear of the keyboard.
- [ ] Sign in uses email and password. Register adds display name and changes the primary action to Create account. Preserve email across switches, clear passwords and stale errors, keep the password visibility toggle and use mode-specific autofill. Disable repeated submission and announce inline errors.
- [ ] Registration is proposed. Extend the authentication repository contract, implementations and Cubit before enabling it. Verify how the provider handles email confirmation and display name persistence. Route only authenticated sessions into Chats. Test validation, duplicate submission, confirmation pending, retry and return to sign-in. Localize all new copy.

## 6. Review the thread before expanding the brand

- [ ] Compare the six-message fixture side by side with the reference. Confirm short bubbles hug text, metadata fits, the image reads as one captioned message, and the background remains quiet. Capture light, dark, keyboard, long group title, pinned, selected and failed states. Document intentional differences from the mockup.
- [ ] Exercise cached opening, pagination, incoming messages, unread tracking, jump to latest, reply navigation, reactions, forwarding, search, pin/unpin, deletion permissions, recording, upload cancellation and retry. Preserve reversed indexing and existing Cubit transitions.
- [ ] After the thread passes, apply the same warm surfaces, neutral labels, indigo actions and thin separators to Chats, Contacts, search, Settings, profiles and group details. Keep list backgrounds plain. Check unread badges, exactly one selected tab, search reveal and clear, and the current Contacts/Chats/Settings order.
- [ ] Carry the treatment into Gallery/File/Camera sheets, selection numbering, caption editor, loading, offline, empty and error states. Preserve Cupertino transitions and media colors. Keep the existing logo, wordmark and app icon.

## 7. Verification and delivery

Run from the project root before implementation and after the relevant changes. Add focused rendering tests for short and wrapped timestamps, indigo captions and checks, alternate themes, presence, keyboard growth and wallpaper visibility. Use fixed local images, clocks and fonts for visual regression captures.

```sh
flutter analyze
flutter test test/inbox_pull_search_test.dart test/group_inbox_flow_test.dart test/contact_profile_flow_test.dart test/pinned_message_banner_test.dart test/attachment_draggable_sheet_test.dart test/attachment_sheet_test.dart
flutter test test/appearance_test.dart test/message_header_test.dart test/media_message_layout_test.dart test/attachment_thread_test.dart test/conversation_preview_test.dart test/message_context_actions_flow_test.dart test/voice_messages_test.dart
(cd ../ui_kit && flutter analyze && flutter test test/theme test/widgets)
```

- [ ] Run both complete suites with `flutter test` and `(cd ../ui_kit && flutter test)` before merge. Review existing assertion failures against baseline. Preserve behavioral checks when changing visual expectations.
- [ ] On both sizes, verify default and enlarged text, English, Japanese content, RTL, long filenames, emoji, mixed scripts, high contrast, reduced motion and opaque alternatives to transparency. Check touch targets, semantic labels and focus order.
- [ ] Record before/after screenshots, final token values, asset provenance, performance observations and test results. Leave outstanding OLED, VoiceOver, camera and sustained device checks in [post-milestone tracking](POST_MILESTONE.md) until performed.
- [ ] Review separate diffs for theme and contrast, messaging layout, app artwork and broader adoption. Confirm no unrelated edits, preference migration, dead controls or screenshot assets ship.
