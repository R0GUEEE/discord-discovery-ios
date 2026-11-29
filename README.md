# Scout — Discord server browser & personal library

Scout is an independent native iOS app for browsing public Discord communities and keeping a personal, device-local server library. Search the public directory, filter by topic, inspect community details and counts, save servers, sort them into collections, and open invite links with Discord or your browser. A saved server is a bookmark only: Scout does not join servers, connect a Discord account, or verify membership.

## Browse and library

- Browse searchable public communities and topic chips; loading, empty, and retryable error states are provided.
- Open a server detail view for its description, topics, member/presence estimates, and invite link.
- Save or remove a server from the local library. Library records are organized by their directory topic or an assigned collection; make additional named collections on-device.
- The local library uses `UserDefaults` only and is not synced to Discord or a cloud account. Discord's discovery endpoint supplies results, not a complete list of joined servers. A saved server not in the current directory response will reappear when found in a later browse/search.

## Data source and privacy

Search requests use only Discord's public, documented guild discovery endpoint at `https://discord.com/api/v10/discovery/guilds` over HTTPS. No HTML scraping, private endpoint access, automated joining, authentication, or user token is used. Search text is sent to Discord to perform the requested directory search; saved server IDs, collection assignments, and collection names are stored locally in `UserDefaults`. Discord may limit endpoint availability or shape; errors have a retry control. Invite links are opened externally by the user in Discord or a browser.

## Build and test

- SwiftUI / iOS 16 minimum
- XcodeGen project: `project.yml`; generate with `brew install xcodegen && xcodegen generate`
- GitHub Actions workflow: `.github/workflows/ios.yml` runs unit tests and packages an unsigned device IPA on macOS 15.
- Artifact: `DiscordScout-unsigned-IPA` (30-day retention); test/build logs are a separate artifact.

Unsigned IPA is not directly installable on ordinary iOS. Re-sign with a development/distribution certificate, or use a compatible signing/install method such as SideStore, AltStore, or TrollStore. The CI workflow needs no signing secrets.

## Expanded feature options

Potential next steps: language/region filters; sort by size or activity; user-defined labels and drag-to-reorder; shareable server cards; custom discovery editorial lists; accessibility/contrast preferences; and optional account-linked joined-server sync only if supported by an official, permissioned Discord API. Keep public discovery useful without account linking.

## Disclaimer

Scout is not affiliated with Discord. Discord and its logo are trademarks of Discord Inc. Community information and invite availability may change; follow each server's rules and Discord's terms.
