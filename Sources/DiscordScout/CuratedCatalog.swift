import Foundation

/// Hand-curated links found in public project documentation. HTTP 200 at
/// Discord's unauthenticated invite endpoint on 2026-05-14; this is not a
/// guarantee of future availability or community safety.
struct CuratedServer: Identifiable, Hashable {
    let id: String
    let name: String
    let description: String
    let category: String
    let inviteCode: String
    let sourceURL: URL
    var inviteURL: URL { URL(string: "https://discord.gg/\(inviteCode)")! }
    var sourceLabel: String { sourceURL.host ?? "Public source" }
}

enum CuratedCatalog {
    static let servers: [CuratedServer] = [
        .init(id: "cyberdiscovery", name: "CyberDiscovery", description: "Cybersecurity learning and community; listed as an authorised invite in the project rules.", category: "Cybersecurity", inviteCode: "gQucNhf", sourceURL: URL(string: "https://github.com/CyberDiscovery/meta/blob/master/RULES.md")!),
        .init(id: "many-hats", name: "The Many Hats Club", description: "Security community invite listed in CyberDiscovery's public rules.", category: "Cybersecurity", inviteCode: "infosec", sourceURL: URL(string: "https://github.com/CyberDiscovery/meta/blob/master/RULES.md")!),
        .init(id: "python", name: "Python", description: "Python community invite listed in CyberDiscovery's public rules.", category: "Programming", inviteCode: "python", sourceURL: URL(string: "https://github.com/CyberDiscovery/meta/blob/master/RULES.md")!),
        .init(id: "hack-the-box", name: "Hack The Box", description: "Security training community invite listed in CyberDiscovery's public rules.", category: "Cybersecurity", inviteCode: "hackthebox", sourceURL: URL(string: "https://github.com/CyberDiscovery/meta/blob/master/RULES.md")!),
        .init(id: "google-code-in", name: "Google Code-in", description: "Invite appearing in CyberDiscovery's public rules; historical listing, current invite response checked.", category: "Education", inviteCode: "rGwYUF9", sourceURL: URL(string: "https://github.com/CyberDiscovery/meta/blob/master/RULES.md")!),
        .init(id: "affinity-linux", name: "Affinity on Linux", description: "Project support community; linked by the public project FAQ.", category: "Technology", inviteCode: "t5V9ecpJWZ", sourceURL: URL(string: "https://github.com/seapear/AffinityOnLinux/blob/master/FAQ.md")!),
        .init(id: "terra-firmacraft", name: "TerraFirmaCraft", description: "Game community linked from the project's public documentation.", category: "Gaming", inviteCode: "PRuAKvY", sourceURL: URL(string: "https://github.com/TerraFirmaCraft/Documentation/blob/master/index.md")!),
        .init(id: "rocketseat", name: "Rocketseat", description: "Programming community listed in a public Portuguese link directory.", category: "Programming", inviteCode: "gCRAFhc", sourceURL: URL(string: "https://github.com/elainemattos/Links-uteis/blob/master/LINKS.md")!),
        .init(id: "pharo-mooc", name: "Pharo MOOC", description: "Learning community invite documented in the public course plan.", category: "Education", inviteCode: "QewZMZa", sourceURL: URL(string: "https://github.com/pharo-mooc/PharoMooc-website/blob/master/PLAN.md")!),
        .init(id: "openlab", name: "Open Lab", description: "Community link documented in a public project home page.", category: "Technology", inviteCode: "Napn9mhd43", sourceURL: URL(string: "https://github.com/davidmalawey/openLab/blob/master/home.md")!),
        .init(id: "fachschaft-planning", name: "Fachschaft Planning", description: "Student planning community invite listed in a public links document.", category: "Education", inviteCode: "FcaEeaE6WN", sourceURL: URL(string: "https://github.com/fs-linguistics/Fachschaft-Planning/blob/master/links.md")!)
    ]
}
