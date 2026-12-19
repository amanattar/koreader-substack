# Local data and privacy

## Account access

The plugin reads your session from a local plain-text file when you open the feed. Anyone with access to that file may be able to use your account. Keep it out of cloud-synced folders, version control, screen recordings, chat and bug reports. Never provide a password to this plugin.

The plugin requests lists and articles from the unofficial HTTPS API on `substack.com` and publication subdomains. It checks the certificate chain with KOReader’s CA bundle and checks the DNS name. It does not follow redirects on signed-in requests. Substack receives your session and normal request information. If the service changes, a request may fail.

Optional image requests go to allowed Substack, Substack CDN or Substack post-media hosts. Image requests carry no session cookie. They can still disclose your IP address and the resource being requested. Blocking images affects new downloads. Embedded links open only when you choose to follow them, subject to KOReader’s own behavior.

**Offline mode** prevents this plugin from requesting data. It does not switch off the device radio or affect other plugins. Reading normally does not require any traffic to the maintainer. The plugin has no update service or analytics.

## Files on the device

Paths below are relative to the KOReader **settings** directory. On a typical Kindle this is `koreader/settings/`.

| Path | Purpose |
| --- | --- |
| `substack_cookie.txt` | Session value you supplied. Remove it with KOReader closed to disconnect locally. |
| `substack_settings.json` | Local preferences and favourite publication IDs. Older versions could also store a cookie here. On opening the feed this edition attempts to remove that legacy field. Treat prior backups as sensitive. |
| `substack_inbox_cache.json`, `substack_saved_cache.json`, `substack_subscriptions_cache.json` | Cached lists. New lists retain selected metadata. Older lists may contain more data. |
| `substack_pub_posts_cache/` | Lists for individual publications. |
| `substack_cache.sqlite3` | Locally retained text, article metadata and images. The database can also have temporary SQLite journal files. |
| `substack_native/` | Temporary `post-*.epub` files, incomplete `.part` files and potentially valuable KOReader reading metadata. Reserve this folder for the plugin. |
| `substack_current_post/` | Possible leftovers from the old reader. Review privately after migration. |

**Exclude from statistics** is on by default. While on, opening a plugin article skips tracking in KOReader’s built-in Reading statistics plugin. The switch does not delete existing entries, change the global tracking preference or control third-party trackers.

KOReader itself can keep highlights, progress, sidecars, reading statistics, caches and history outside this directory, depending on its settings. Closing an article and clearing downloads are **not** secure erasure.

## Changing accounts or handing over the device

1. Close the article and choose **Substack Reader → ☰ → Clear offline cache**. This also removes any downloaded posts that are no longer in a feed.
2. Exit KOReader. Remove `substack_cookie.txt`. For a fresh start, remove `substack_settings.json` as well. Check old backups and any legacy folder privately.
3. Back up any annotations you want to keep before removing reading data. Check KOReader’s configured metadata storage too.
4. If a session file was exposed, use Substack’s account controls or contact Substack support to invalidate the session. Deleting a local file cannot revoke a remote session.
