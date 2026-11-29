A native SwiftUI discovery browser for finding public Discord communities. The Explore screen offers live search against integrated public listing pages, locally derived topic facets, source filtering, name sorting, result cards with original-source attribution, listing details, direct links to directory sites, and loading/empty/partial-failure states. Scout does not join servers, sign in, verify invites, or endorse listing safety. The interface is intentionally discovery-focused rather than a favorites manager.

## Discovery and source coverage

**In-app results currently integrated:** DISBOARD and Discord.me public server search/tag pages. Search is debounced and requests one relevant page per source in parallel; partial failures are reported separately so a reachable source can still contribute results. There is no automatic pagination because the current adapters do not expose validated, supported pagination. Source filters select either live source or both. Topic chips are derived locally from returned listing names/descriptions; selecting a chip filters the current result set and does not claim a source-side category index. Sorting supports relevance (directory response order) and name A–Z.

**Direct-to-site only:** DiscordServers.com, CommunityOne, Discadia, The Hive Index, and Top.gg open their public directory pages and are explicitly identified as not aggregated. This separation is intentional: there is no established, appropriately permitted, validated parser/feed for these sources. Some currently show challenges or dynamic pages; no challenge is solved or bypassed. Robots permission is not itself an API or collection authorization. The UI retains original-listing links and source attribution for every result.

The app makes at most one public page request per integrated source for each search, in parallel, with bounded timeouts. It uses no login, cookies, private API, anti-bot workaround, automated paging, or invite extraction. HTML/access policies may change, and results may be incomplete. Search terms are sent to integrated directory sites. Respect their current terms and policies.

## Interface and expanded possibilities

The redesigned Explore screen includes prominent search, quick-start topics, live result count, source menu, topic chips, relevance/name sort, accessible server cards and detail sheets, retry and partial-error messaging, empty-state filter reset, plus a source browser distinguishing live integrations from external destinations. Future options—only after verifying public access and permission—include source-specific query links, official feeds, additional read-only adapters with fixture tests, language/category/member-count facets where the source actually provides those fields, and reporting inappropriate or broken listings. Never imply aggregation until an adapter is implemented and tested.

## Build and tests

SwiftUI, iOS 16 minimum; XcodeGen project. `brew install xcodegen && xcodegen generate`. GitHub Actions tests and builds an **unsigned** device IPA on pushes to `main` or manual dispatch; artifact `DiscordScout-unsigned-IPA` is retained for 30 days. An unsigned IPA requires an appropriate signing/install method. Unit tests cover source URL selection, HTML parser normalization and malformed input, bounded descriptions, plus deterministic source/topic filtering and sorting.

Discord Scout is independent and not affiliated with Discord. Directory entries and descriptions are third-party submitted content. Review the source, invite, age requirements, and rules before joining.
