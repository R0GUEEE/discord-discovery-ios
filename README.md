# Discord Scout — library-first server directory

Discord Scout is an independent iOS app for building a private, device-local library of Discord server invites. Browse a bundled, attributed catalog of public invite listings, search by name/description, filter by topic, inspect the source and invite status, open or copy an invite, and save servers to a local library. Live Discord discovery remains a separate optional browse section.

## Curated catalog

The initial catalog contains **11** unique invites found in public GitHub repository documentation. On **2026-05-14**, each invite was checked once using Discord's unauthenticated public invite endpoint (`GET https://discord.com/api/v10/invites/{code}?with_counts=true`): **9 returned HTTP 200**, **2 returned HTTP 404**. The two 404 links (ColabCode `YeeEAYj` and Docsify `docsi`) are excluded from the shipped catalog. Included codes: `gQucNhf`, `infosec`, `python`, `hackthebox`, `rGwYUF9`, `t5V9ecpJWZ`, `PRuAKvY`, `gCRAFhc`, `QewZMZa`, `Napn9mhd43`, `FcaEeaE6WN`.

Public source documents (linked per catalog record in-app):
- [CyberDiscovery/meta rules](https://github.com/CyberDiscovery/meta/blob/master/RULES.md) — CyberDiscovery, The Many Hats Club, Python, Hack The Box, Google Code-in.
- [AffinityOnLinux FAQ](https://github.com/seapear/AffinityOnLinux/blob/master/FAQ.md) — Affinity on Linux.
- [TerraFirmaCraft documentation](https://github.com/TerraFirmaCraft/Documentation/blob/master/index.md) — TerraFirmaCraft.
- [Links-uteis](https://github.com/elainemattos/Links-uteis/blob/master/LINKS.md) — Rocketseat.
- [Pharo MOOC plan](https://github.com/pharo-mooc/PharoMooc-website/blob/master/PLAN.md) — Pharo MOOC.
- [OpenLab home page](https://github.com/davidmalawey/openLab/blob/master/home.md) — Open Lab.
- [Fachschaft Planning links](https://github.com/fs-linguistics/Fachschaft-Planning/blob/master/links.md) — Fachschaft Planning.

A successful check means only that Discord returned invite metadata at that time. It does not establish server safety, endorsement, current joinability, or continued validity. Invites can expire or be revoked; users should review destinations and server rules before joining. The catalog is a small manually attributed seed, not a comprehensive sweep of GitHub or third-party listing sites. It uses no authenticated scraping or private APIs.

## Library and privacy

- Curated servers and live-directory entries can be favorited into the local library. Favorites and collection assignments are stored in `UserDefaults`; custom collections are local. Curated catalog records persist in the app bundle, so favorites resolve after app restart.
- A saved server is a bookmark, not proof of Discord membership. No Discord account, token, membership sync, automated joining, or cloud sync is used.
- Optional live discovery requests use Discord's unauthenticated public guild-discovery endpoint over HTTPS. Search text is sent to Discord to perform the requested search. Results depend on endpoint availability.

## Build and test

- SwiftUI; minimum iOS 16.
- XcodeGen project: `project.yml` (`brew install xcodegen && xcodegen generate`).
- GitHub Actions workflow `.github/workflows/ios.yml` runs unit tests and packages an unsigned device IPA on macOS 15, on pushes to `main` or manual dispatch.
- IPA artifact: `DiscordScout-unsigned-IPA` (30-day retention); build/test logs are uploaded separately.

The IPA is unsigned and is not directly installable on ordinary iOS. Re-sign with an appropriate certificate or use a compatible signing/install method. CI requires no signing secrets.

## Expanded feature options

Potential next steps: report broken/outdated invites, periodic revalidation through Discord's documented public invite endpoint, import a user-provided invite, share/export library backups, editable tags and collection sorting, locale/language filters, and opt-in reviewed submissions with source provenance. Any future data refresh should preserve source attribution and distinguish unchecked from checked invites.

## Disclaimer

Discord Scout is not affiliated with Discord. Discord and its logo are trademarks of Discord Inc. Community details and invite status change; use care when joining servers.
