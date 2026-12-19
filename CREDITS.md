# Credits

**Substack Native is a fork of [Substack Reader for KOReader](https://codeberg.org/anserina/substack.koplugin) by [anserina](https://codeberg.org/anserina).**

The starting point is [version 1.0.3, 6 January 2026](https://codeberg.org/anserina/substack.koplugin/commit/3263b4133b4bc6aa6d86bd4f17d1b3f104b965de). All 13 files in the starting installation matched the corresponding files in that Codeberg revision byte for byte.

## What came from upstream

- The original plugin, its Substack API approach, session-file convention, settings, storage schema, subscription favourites and dispatcher action.
- The upstream README acknowledges Gemini via Antigravity and points to [NHagar’s substack_api](https://github.com/NHagar/substack_api). These are acknowledgements from the original project.

## What this edition changes

This fork replaces the custom article viewer with temporary EPUBs in KOReader’s normal book reader. It adds a touchscreen feed, a local Downloads view, optional retention, individual removal, a sample article, network safeguards, tests and packaging. The plugin retains the upstream identifier `substack` for upgrades.

[KOReader](https://github.com/koreader/koreader) provides the application, fonts, icons, widgets, SQLite interface, networking libraries and archive writer at runtime. [ZenOS](https://github.com/xZenLabs/zen-os) inspired the earlier feed design. This distribution contains no ZenOS modules or artwork. Both projects retain their own licenses.

## Licensing

The upstream [LICENSE.txt](LICENSE.txt) is preserved verbatim, including the unfilled copyright line. The attribution above identifies the upstream author without guessing a legal name or filling in that line on their behalf. Changes in this fork are offered under the same MIT terms. Keep the copyright and permission notice with copies or substantial portions of the software. Please also retain these credits.

The license is for the plugin. Articles, photographs, subscription material and third-party trademarks remain with their respective rights holders.
