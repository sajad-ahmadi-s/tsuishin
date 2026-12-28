# Tsuishin — Japanese paper brand research

## Recommendation

Build the identity around contemporary Japanese correspondence. Warm paper, dark ink, quiet margins, and a small amount of indigo provide the everyday visual language. Use Japanese decorative paper arts for optional wallpapers, onboarding, and editorial illustrations. Preserve the established iOS navigation and messaging interactions.

This is a proposed design direction. The palette, measurements, and component treatments below are original recommendations, not historical standards. Research covered cultural institutions, paper makers, typography research, published app screens, and the current theme code. Apps were assessed through published references rather than hands-on testing. No production UI was changed.

## Cultural and material references

| Reference | Finding | Application to Tsuishin |
| --- | --- | --- |
| [UNESCO — washi craftsmanship](https://ich.unesco.org/en/RL/washi-craftsmanship-of-traditional-japanese-hand-made-paper-02291) | Handmade paper is a living craft with community transmission and everyday uses. | Treat paper as a useful writing surface. Keep the connection to communication central. |
| [Japan House London — Washi](https://www.japanhouselondon.uk/read-and-watch/washi/) | Kōzo, mitsumata, and ganpi fibres produce strong papers used in writing, objects, and architecture. | Fine visible fibres and gentle translucency can suggest material character. Avoid describing all washi as rice paper. |
| [MIDORI — original papers](https://www.midori-japan.co.jp/english/products/paper/) | White and cream writing papers emphasize the relationship between surface and writing. The collection also includes colored translucent washi. | A lightly warm background and near-white writing surfaces are a strong baseline. Fresh stationery is the reference for color. |
| [Tokyo Metropolitan Government — Edo Karakami](https://www.dento-tokyo.metro.tokyo.lg.jp/english/items/35.html) | Patterned paper combines woodblock printing, stencil techniques, and decorative materials. It appears in interiors and stationery. | Optional low-contrast patterned backgrounds, carefully framed in empty states. A restrained repeat can provide identity at large scale. |
| [Taito Traditional Crafts Center — Katazome](https://craft.city.taito.lg.jp/center/en/list/%E5%9E%8B%E6%9F%93%E3%82%81en/) | Cut paper stencils are used in a dyeing process. | Learn from simplified shapes and rhythm for illustration. Katazome is a process with specific materials, so avoid using its name for arbitrary digital noise. |
| [The Met — decorated poem paper](https://www.metmuseum.org/art/collection/search/54779) | Ogata Sōken’s poem card combines ink and gold on paper. | Contrast expressive artwork with calm reading space. Reserve metallic or floral decoration for brand moments. |
| [The Met — Rinpa catalogue](https://resources.metmuseum.org/resources/metpublications/pdf/Designing_Nature_The_Rinpa_Aesthetic_in_Japanese_Art.pdf) | Decorated papers combine calligraphy, repeating motifs, and large areas of open space. | Explore asymmetrical compositions in illustrations and launch artwork. Preserve stable alignment in functional screens. |
| [Japan House LA — TAKEO SUBTLE](https://www.japanhousela.com/exhibitions/takeo-paper/) | Kenya Hara’s exhibition explores paper through close observation and contemporary design. | Let the identity emerge through fine edges, spacing, and restrained surface differences. |

Japanese paper art spans plain, brightly colored, patterned, metallic, and translucent work. A quiet palette is our product decision. It should not be presented as a universal definition of Japanese design. Historical yellowing, torn edges, cherry blossoms, and seals are optional visual devices with different origins and meanings.

## App and mockup references

| Reference | What to study | Adaptation |
| --- | --- | --- |
| [Bear official product screens](https://bear.app/) and [theme examples](https://bear.app/faq/about-free-and-pro-themes-in-bear/) | Writing hierarchy, legible content, coordinated themes, supporting controls. | Use consistent typography and restrained controls across profiles, settings, and conversations. |
| [PenCake published iPhone screen](https://applion.jp/PenCake/iphone-1382218014/) | A Japanese diary screen with a centered heading, simple dated rows, and thin separators. | Useful for the inbox’s visual rhythm. Messaging still needs avatars, badges, delivery states, and denser rows. The listing was available through image search, but direct page access failed. |
| [Slowly official product presentation](https://slowly.app/) | Correspondence expressed through letters, stamps, and personal identity. | Take the emotional connection to writing. Tsuishin should retain immediate delivery and its existing chat behavior. |
| [Hibi creator’s presentation](https://note.com/nemuiasa/n/n7d3e7bb7387c) | Published diary artwork uses prominent Japanese characters, generous space, and a small seal. | An expressive direction for launch artwork or shared cards. It has much less information than a chat screen. |
| Telegram screenshots supplied in this conversation | Stable navigation, media previews, attachment sheets, captions, and contextual actions. | Preserve the familiar placement and interaction model while changing surfaces and typography. |
| [Apple materials guidance](https://developer.apple.com/design/human-interface-guidelines/materials) | Materials separate controls and content and respond to accessibility settings. | Keep translucency on navigation and overlays. Use solid paper surfaces for reading. |

Published app screens and promotional mockups are visual references. They do not establish keyboard behavior, accessibility quality, animation performance, or offline behavior. Those require interactive prototypes and device testing.

## Three candidate directions

| Direction | Palette and surface | Advantages | Tradeoff |
| --- | --- | --- | --- |
| Contemporary stationery — recommended | Warm white, charcoal, pale indigo, very fine fibres | Comfortable for long conversations, compatible with photography and iOS controls | Requires careful details to feel distinctive |
| Karakami | Muted pigments and repeating botanical or geometric patterns | Strong identity and rich customization potential | Patterns can compete with messages and accessibility |
| Ink and calligraphy | High contrast ink, expressive lettering, sparse red accent | Memorable app icon and editorial identity | Expressive marks lose clarity in small controls and multilingual layouts |

Use contemporary stationery for the default app. Develop Karakami as an optional wallpaper family. Use calligraphy selectively in brand artwork after native-language review.

## Proposed color system

These are starting values for a prototype. They require contrast verification with actual text sizes, compositing, wallpaper, and accessibility settings.

| Role | Light | Dark |
| --- | --- | --- |
| Background | `#F5F1E8` | `#1D201F` |
| Raised paper / received message | `#FFFCF5` | `#292D2B` |
| Sent message | `#E5EAE5` | `#343E3B` |
| Main ink | `#282A27` | `#EEEAE0` |
| Secondary ink | `#62655E` | `#B4B8AE` |
| Separator | `#D8D2C5` | `#484D47` |
| Accent fill | `#345568` | `#9ABAC5` |
| Error | `#A33F32` | `#F1A194` |

Honor the existing preference for neutral text and icons. Default labels and toolbar symbols use ink. Accent appears in selection backgrounds, the send button, and restrained markers. Choose the foreground of filled controls for contrast. Underline links and provide labels or shapes for status so color carries no meaning alone. Error red remains distinct from decoration.

Dark mode should use its own charcoal and pigment values. Apply subtler texture than light mode. Provide an opaque version of translucent controls when Reduce Transparency is enabled.

## Typography

Use a readable UI sans serif for messages, controls, timestamps, and file names. Test Japanese Gothic alongside system fonts. A Mincho face can be considered for the wordmark and large editorial headings. Avoid making a thin display face the default for small labels.

The Japanese Society for the Science of Design reported different readability outcomes across type sizes in a comparison of Gothic and Mincho. This supports testing the actual sizes and fonts rather than declaring a whole category universally better. [Study](https://www.jstage.jst.go.jp/article/jssd/66/0/66_266/_article/-char/en)

Suggested starting sizes are 16–17 logical pixels for message text, 15–16 for rows and settings, 12–13 for metadata, and 22–28 for page headings. Respect text scaling. Japanese, Latin, and Persian samples must be compared for baseline, line height, punctuation, truncation, and fallback. Retain Vazirmatn support already present in the UI kit. Review font licensing and application bundling before choosing new families.

## Paper treatment

Use a small, seamless, original or licensed texture with low contrast. Start around 1–2% opacity and inspect on actual screens. Put it on the large background surface. Leave message text, photos, video, thumbnails, and controls clean. A paper impression should remain recognizable when texture is disabled through color, spacing, and edges.

Use shallow shadows and fine borders for elevation. Avoid torn edges on individual messages, moving grain, page curls during sending, or repeating floral stamps behind text. These add visual motion or noise to frequently used interactions.

Translucent navigation can coexist with paper content. Tint the blur toward the paper palette, keep the circular controls consistent, and prevent background photography from reducing text contrast. Preserve Cupertino sheet presentation and safe areas.

## Screen direction

| Screen | Proposed treatment |
| --- | --- |
| Chats | Warm paper background, ink heading, circular compose control, thin row separators, neutral unread badge with legible count. Keep Contacts, Chats, Settings. |
| Conversation | Received messages on near-white paper, sent messages on pale pigment. Content-sized bubbles, stable media dimensions, unobtrusive metadata. |
| Composer | Rounded near-white writing field, neutral attachment and microphone icons, accent-filled send control. One line initially, expanding with content. |
| Media | Full-color photography, existing caption behavior, controls over appropriate solid or translucent surfaces. Preserve uncaptioned borderless media. |
| Attachment picker | A shared Cupertino sheet with Gallery, File, Camera controls. Warm surfaces surrounding a clean grid. Selection markers remain crisp and numbered. |
| Context menu | Translucent warm panel, neutral action labels, clearly marked destructive action. Preserve anchoring to the selected bubble. |
| Profile and group details | Portrait, generous name spacing, grouped paper sections, consistent round back button, clearly separated editing. |
| Settings | Neutral labels, fine separators, grouped sections. Use modest color swatches for theme previews. |
| Loading and errors | Subtle shimmer over paper tones, stable placeholders, compact readable error presentation. Keep progress visible inside the relevant message. |

Spacing should follow a consistent 4/8-point rhythm. Start with 16–20-point page margins and 12–16-point content insets. Keep touch areas generous even when visible symbols are compact. Message density needs less whitespace than a journal cover.

## Logo and voice

Explore a simple folded letter or paired paper shape at app-icon size. A small warm background and dark mark could carry the identity without requiring texture. Test recognition at small sizes and against both light and dark system backgrounds. The current Japanese wordmark needs native-language review before making claims about its reading or meaning. Keep ordinary interface labels direct and familiar.

Suggested voice is calm, personal, and concise. Examples include “Message”, “Add a caption”, and “Couldn’t send. Try again.” Avoid decorative language that obscures delivery status or privacy choices.

## Fit with the existing code

`lib/app/app_theme_data.dart` already selects paper and other UI kit themes. `../ui_kit/lib/src/tokens/ui_colors.dart` currently maps the cream names to cool gray and white, including `#F5F5F7`, `#FFFFFF`, and `#E7E7EC`. Tsuishin overrides these defaults in `lib/app/paper_theme.dart`.

Typography currently includes Inter Tight, JetBrains Mono, and Vazirmatn. The app already has theme and accent selection, so future changes should use semantic roles in the UI kit and preserve user choices. Introduce any paper texture at the shared surface level. Keep presentation changes independent of messaging and caching behavior.

## Validation before adopting the direction

Compare light and dark prototypes using the same realistic chat content. Include a long Japanese message, Persian RTL text, emoji, a photo with caption, a document, a voice message, unread counts, a failed send, and group attribution. Test keyboard appearance, selected tabs, large text, reduced motion, reduced transparency, and wallpaper backgrounds.

Check text contrast, control recognition, reading comfort, scrolling smoothness, and thumbnail clarity. Inspect at actual phone scale. A texture that looks appealing in an enlarged mockup may look dirty or disappear on a device.

The first prototype should cover Chats, Conversation, and Settings with one consistent palette. Artwork and textures from the references require separate rights checks before inclusion. This research does not grant reuse permission, and no third-party artwork has been added to the app.
