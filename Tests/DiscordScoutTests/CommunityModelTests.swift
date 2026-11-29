import XCTest
@testable import DiscordScout

final class CommunityModelTests: XCTestCase {
    func testInviteURLUsesVanityCodeWhenAvailable() {
        let data = #"{"id":"123","name":"Test","vanity_url_code":"cool-place"}"#.data(using: .utf8)!
        let community = try! JSONDecoder().decode(Community.self, from: data)
        XCTAssertEqual(community.inviteURL?.absoluteString, "https://discord.gg/cool-place")
    }
    func testInviteURLFallsBackToGuildID() {
        let data = #"{"id":"123456","name":"Test"}"#.data(using: .utf8)!
        let community = try! JSONDecoder().decode(Community.self, from: data)
        XCTAssertEqual(community.inviteURL?.absoluteString, "https://discord.gg/123456")
    }
    func testMissingDescriptionHasHelpfulFallback() {
        let data = #"{"id":"123","name":"Test"}"#.data(using: .utf8)!
        let community = try! JSONDecoder().decode(Community.self, from: data)
        XCTAssertFalse(community.blurb.isEmpty)
    }
    func testEndpointIsDiscordOfficialHTTPSDiscovery() {
        XCTAssertEqual(CommunityDirectory.endpoint.scheme, "https")
        XCTAssertEqual(CommunityDirectory.endpoint.host, "discord.com")
        XCTAssertTrue(CommunityDirectory.endpoint.path.contains("discovery/guilds"))
    }
}
