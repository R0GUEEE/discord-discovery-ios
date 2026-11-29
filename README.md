# Discord Scout — multi-source server browser

Discord Scout is an independent iOS browser for public Discord community listings. It loads public directory pages, normalizes listing cards, lets you search by topic/tag and filter by source, and links every result to its original listing. It is a browse/search/filter app—not a favorites, collections, or invite library. Scout does not join servers, sign in to directories, or claim directory-wide coverage.

## Integrated public page sources

- **DISBOARD** — public browse page `https://disboard.org/servers`; topic queries use the site's public `/servers/tag/{tag}` pages. Its current robots.txt allows general crawling and publishes a sitemap; the adapter requests only the relevant page, no sitemap-scale enumeration, join route, or pagination.
- **Discord Me** — public Explore/category pages `https://discord.me/explore` and `/servers/tag/{tag}`. Its current robots.txt allows public pages and disallows `/cr/` and `/api/unit`; Scout does not request either disallowed path. Result cards link back to the directory entry.

These are the two implemented and tested adapter formats. They are live HTML page integrations, not official APIs; site markup, request access, and regional availability can change. Requests are one page per source per query, concurrently, with an 18-second timeout and graceful per-source errors. There is no sign-in, credential/token use, private endpoint, automated paging, bulk crawling, anti-bot bypass, or invite verification. Search term is sent to these selected listing websites. Use their sites' current terms and policies; stop using a source if its published rules change.

**Not integrated as data sources:** DiscordServers.com, Discords.com, Top.gg, DiscordServers.me, and Discord's own directory. They are not represented as covered results; access/markup and a clearly permitted stable interface were not established for this build. Expanded source options: add a directory only after documenting its current public access rules and testing an explicitly public interface; or add source-specific external-search buttons where direct integration isn't appropriate. More optional future work: sorting, age/language/topic filters where the source exposes them, report-broken-link feedback, and source-attributed editorial review. No completeness or safety guarantee is implied.

## Tests and build

Unit tests cover parser normalization, malformed/no-match documents, source URL selection, and deduplication-oriented record identities. SwiftUI, iOS 16 minimum. Generate project with `brew install xcodegen && xcodegen generate`; GitHub Actions runs tests and creates an **unsigned** device IPA on pushes to `main` or manual dispatch. Artifact: `DiscordScout-unsigned-IPA` (30-day retention). Unsigned IPA must be signed using an appropriate certificate/method before ordinary iOS installation. CI needs no signing secrets.

Discord Scout is independent and not affiliated with Discord. Listing descriptions are user-submitted third-party content. Review the original source, invite, age requirements, and rules before joining.
