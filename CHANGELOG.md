# Release notes

## v1.1.0-beta.3

- Fixed the ☰ menu opening behind the feed and appearing only after leaving Substack.
- Fixed the Post limit dialog opening behind the feed.
- Added tests that tap the menu in portrait and landscape and check that dialogs appear above the feed and close cleanly.
- Reading statistics remain excluded by default. This update requires no changes to your account or downloads.

## v1.1.0-beta.2

- Substack posts, downloads and the sample article now skip KOReader’s built-in reading statistics by default, including book counts, reading time and pages.
- Choose **Substack Reader → ☰ → Exclude from statistics → Off** to include posts from the next open, subject to KOReader’s own setting.
- Previously recorded statistics, other books, highlights and reading progress are unaffected.
- Tested the tracking behavior with the stock KOReader v2026.07.2 statistics plugin, simulated reading sessions and an isolated SQLite database. Physical device verification is still pending.

## v1.1.0-beta.1

First standalone beta of this fork. Based on [anserina’s v1.0.3](https://codeberg.org/anserina/substack.koplugin/commit/3263b4133b4bc6aa6d86bd4f17d1b3f104b965de).

- Read posts in KOReader’s EPUB reader with normal reading controls, highlights, dictionary and a table of contents built from headings.
- Browse Inbox, Saved and Following with touch navigation, local stars and cached indicators. Try the included offline sample.
- Reopen older posts from Downloads. Hold to remove one. Turn off future downloads or images independently.
- Remove temporary books after closing and clean up abandoned files on the next feed launch.
- Limit network destinations and response sizes. Keep session data out of image requests and new settings.
- Retain the existing plugin folder, session-file location, shortcut identifier and compatible cache tables. Replace the old folder when upgrading.

### Known limitations

The service uses unofficial endpoints. Live account access needs testing on a physical reader. A membership may return a preview or no article. No support for interactive embeds, audio, video, posting, commenting or changing server bookmarks. Downloads are snapshots. Re-fetch edited posts manually.

Network operations are synchronous. Images can slow down large posts. The beta allows up to 12 image attempts per article, 2 MiB per image and 6 MiB of images in total. API responses are limited to 6 MiB each. The post limit controls list length, not total disk usage. Text-only reading and clearing the cache can help on small devices.
