import XCTest
@testable import DiscordScout

final class CommunityModelTests: XCTestCase {
    func testInviteURLUsesVanityCodeWhenAvailable() {
        let community = try! JSONDecoder().decode(Community.self, from: #"{"id":"123","name":"Test","vanity_url_code":"cool-place"}"#.data(using: .utf8)!)
        XCTAssertEqual(community.inviteURL?.absoluteString, "https://discord.gg/cool-place")
    }
    func testInviteURLFallsBackToGuildID() {
        let community = try! JSONDecoder().decode(Community.self, from: #"{"id":"123456","name":"Test"}"#.data(using: .utf8)!)
        XCTAssertEqual(community.inviteURL?.absoluteString, "https://discord.gg/123456")
    }
    func testMissingDescriptionHasHelpfulFallback() {
        let community = try! JSONDecoder().decode(Community.self, from: #"{"id":"123","name":"Test"}"#.data(using: .utf8)!)
        XCTAssertFalse(community.blurb.isEmpty)
    }
    func testLibraryCategoryUsesFirstTopicOrFallback() {
        let tagged = try! JSONDecoder().decode(Community.self, from: #"{"id":"1","name":"Test","categories":[{"id":3,"name":" Games "}]}"#.data(using: .utf8)!)
        let untagged = try! JSONDecoder().decode(Community.self, from: #"{"id":"2","name":"Test"}"#.data(using: .utf8)!)
        XCTAssertEqual(tagged.libraryCategory, "Games")
        XCTAssertEqual(untagged.libraryCategory, "Uncategorized")
    }
    func testLibraryStorePersistsAssignmentsLocally() {
        let suite = "DiscordScoutTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = LibraryStore(defaults: defaults)
        store.save(["guild-1": "Cozy games"])
        XCTAssertEqual(store.load(), ["guild-1": "Cozy games"])
    }
    func testDirectoryIsOfficialUnauthenticatedDiscordHTTPSDiscovery() {
        XCTAssertEqual(CommunityDirectory.endpoint.scheme, "https")
        XCTAssertEqual(CommunityDirectory.endpoint.host, "discord.com")
        XCTAssertEqual(CommunityDirectory.endpoint.path, "/api/v10/discovery/guilds")
    }
    func testCatalogIsPopulatedUniqueAndAttributed() {
        XCTAssertGreaterThanOrEqual(CuratedCatalog.servers.count, 10)
        XCTAssertEqual(Set(CuratedCatalog.servers.map(\.id)).count, CuratedCatalog.servers.count)
        for server in CuratedCatalog.servers {
            XCTAssertEqual(server.inviteURL.host, "discord.gg")
            XCTAssertTrue(server.sourceURL.host?.contains("github.com") == true)
            XCTAssertFalse(server.inviteCode.isEmpty)
        }
    }
    func testCuratedInviteURLsUseDiscordInviteDomain() {
        XCTAssertEqual(CuratedCatalog.servers.map(\.inviteURL.host).allSatisfy { $0 == "discord.gg" }, true)
        XCTAssertEqual(CuratedCatalog.servers.map(\.inviteCode).count, 11)
    }
}
