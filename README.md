# Scout — Discord community discovery

Scout is an independent native iOS client for discovering public Discord communities. Search the public directory, browse topic chips, inspect member/presence counts and descriptions, save a local shortlist, and open a Discord invite. No Discord account connection or user token is required.

## Data source and privacy

Search requests use only Discord's public, documented guild discovery endpoint at `https://discord.com/api/v10/discovery/guilds` over HTTPS. There is no HTML scraping, private endpoint access, automated joining, or authentication. Search text is sent to Discord to perform the requested directory search; favorites are stored locally in `UserDefaults`. Discord may limit discovery endpoint availability or shape; errors are shown with a retry control. Invites are opened externally in Discord/the browser.

## Build

- SwiftUI / iOS 16 minimum
- XcodeGen project: `project.yml`
- Generate: `brew install xcodegen && xcodegen generate`
- Build unsigned IPA: see `.github/workflows/ios.yml` (GitHub Actions, macOS 15)
- CI runs model tests and uploads `DiscordScout-unsigned-IPA` for 30 days.

Unsigned IPA is not directly installable on ordinary iOS. Re-sign with a development/distribution certificate, or use a compatible signing/install method such as SideStore, AltStore, or TrollStore. No signing secrets are needed in CI.

## Product notes / expanded options

This initial release focuses on public discovery. Possible follow-up features: curated editorial collections, language/region filters, more/less active controls, locally managed custom lists, shareable server cards, and accessibility/contrast preferences. Only add integrations that use documented public sources and keep account linking optional.

## Disclaimer

Scout is not affiliated with Discord. Discord and its logo are trademarks of Discord Inc. Community information and invite availability may change; follow each server's rules and Discord's terms.
