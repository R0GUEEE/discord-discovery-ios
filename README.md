# Discord Scout — public server directory browser

A native SwiftUI directory browser for discovering public Discord communities. The redesigned Explore screen combines live listing cards from supported public pages with direct links to all seven requested directory sources. Search is topic/tag-based; listing cards open their original directory entries. Scout does not join servers, sign in, verify invites, or endorse listing safety.

## Source coverage (explicit, not implied)

**In-app results currently integrated:**
- **DISBOARD** — public `/servers` page and public `/servers/tag/{topic}` pages. Current `robots.txt` says `search=yes`, `use=reference`, and allows `/` for the general user-agent. Only a single relevant page is requested per search; no bulk crawl or automated paging.
- **Discord.me** — public `/explore` and `/servers/tag/{topic}` pages. Its robots policy allows public pages and disallows `/cr/` and `/api/unit`; neither disallowed path is requested.

**Included as clearly labeled direct-to-site options, not aggregated result sources:**
DiscordServers.com, CommunityOne, Discadia, The Hive Index, and Top.gg, plus DISBOARD and Discord.me direct links. These options open the supplied public directory pages. This is intentional: current checks found Cloudflare challenge pages for CommunityOne and Top.gg, a challenge redirect for Discadia, and no stable, explicitly approved public feed/API or sufficiently verified parser for those sources. robots.txt permission alone is not an API or a guarantee that collection is permitted. DiscordServers.com robots permits its public surface but its available page interface is dynamic; a stable, appropriately permitted parser has not been established. No challenge is solved or bypassed. The Hive Index public page is accessible and its robots allows `/`, but its directory is not yet adapted into validated server listing cards. Thus those sources are not falsely shown as live in-app results.

The app makes at most one public page request per integrated source for each search, in parallel, with a bounded timeout and partial-failure reporting. It uses no login, cookies, private API, anti-bot workaround, automatic paging, or invite extraction. Public page HTML and access policies may change; integration can fail or show incomplete results. Search terms are sent to the selected live directories. Respect the sites' current terms and policies.

## Expanded source options

Possible next additions (only after verifying public access and permission): source-specific search links that carry the entered query; official/partner feeds where offered; additional read-only HTML adapters with fixture tests and modest request limits; language, category, and member-count filters where source data permits; and reporting broken or inappropriate listings. Never present a source as aggregated until its adapter is implemented and tested.

## Build and tests

SwiftUI, iOS 16 minimum; XcodeGen project. `brew install xcodegen && xcodegen generate`. GitHub Actions tests and builds an **unsigned** device IPA on pushes to `main` or manual dispatch; artifact `DiscordScout-unsigned-IPA` is retained for 30 days. An unsigned IPA requires an appropriate signing/install method. Unit tests cover source URL selection, parser normalization, malformed documents, and listing text limits.

Discord Scout is independent and not affiliated with Discord. Directory entries and descriptions are third-party submitted content. Review the source, invite, age requirements, and rules before joining.
