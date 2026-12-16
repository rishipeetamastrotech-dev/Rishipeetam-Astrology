# Architecture

## Layers
Presentation (`lib/features/*`) → domain models → repositories → local database → optional sync.
State: Riverpod. Navigation: GoRouter. `lib/app` holds theme and router, `lib/core` shared code.
A feature folder is created when the feature is built, not before.

## Offline data strategy
- Public content ships in the APK as seed data with a `seedVersion`; from Phase 4 it is imported into SQLite (Drift).
- User data (bookmarks, japa, notes, progress) lives only on the device; backup and restore export a file the user controls.
- Images are WebP in `assets/`; large audio is downloaded on request and cached.
- Only rows with status `published` are exported into a release seed.
- **Restricted content (classes C, D) is never put in the APK.** Anything inside an APK can be extracted,
  so an on-device lock cannot protect it. It needs a server that checks authorisation per request.
- No paid API in any core function.

## Backend (optional, needed only for)
Admin CMS, Guru authorisation, audit log, content updates. Node.js REST + PostgreSQL.
Until it exists the app has no admin screen and no restricted content.

## Design system
| Token | Value | Use |
|---|---|---|
| midnightBlue | #081630 | primary background |
| royalBlue | #0B1E3F | secondary background |
| deepBlue | #142C54 | cards |
| darkTempleBlue | #101C35 | sheets |
| gold / softGold / lightGold | #D4AF37 / #E6C768 / #F5E6A8 | headings |
| antiqueGold | #A98736 | borders, Sanskrit headings |
| ivory / cream | #FFF8E8 / #EDE0C5 | body text / reader |
| copper / sacredRed / ash | #A65E32 / #8B1E2D / #B9B9B9 | accent / warnings / muted |

Themes: Royal Bhairava (default), Ancient Grantha, Midnight Sadhana (`lib/app/theme.dart`; tokens are added there as they are first used).
Type: Cinzel for Latin headings, Noto Serif Telugu, Noto Serif Devanagari (all OFL, bundled).
Rules: no fixed-height text containers; follow the system font scale; cards radius 16 with a thin gold border.

## AI research assistant (later)
Local full-text search over published records only. It returns stored passages with their citations; with no match it says
"ఈ విషయానికి సంబంధించి ధృవీకరించబడిన గ్రంథ ఆధారం ప్రస్తుతం అందుబాటులో లేదు." It does not generate scripture text.
