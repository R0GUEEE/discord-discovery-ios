import XCTest
@testable import DiscordScout

final class MultiSourceDirectoryTests: XCTestCase {
    func testSourceSearchURLsArePublicPagePaths() {
        let disboard = DirectorySource.all[0].searchURL("gaming")
        let discordMe = DirectorySource.all[1].searchURL("gaming")
        XCTAssertEqual(disboard.host, "disboard.org")
        XCTAssertEqual(disboard.path, "/servers/tag/gaming")
        XCTAssertEqual(discordMe.host, "discord.me")
        XCTAssertEqual(discordMe.path, "/servers/tag/gaming")
    }
    func testDisboardParsesPublicListingNamesAndSourceLinks() {
        let html = #"<div class="listing-card"><div class="listing-masthead"><a href="/server/123">Alpha &amp; Beta</a></div><div class="listing-content"><div class="listing-description">A <b>nice</b> server.</div></div></div></div>"#
        let rows = ListingHTMLParser.parse(html, source: DirectorySource.all[0])
        XCTAssertEqual(rows.count, 1)
        XCTAssertEqual(rows[0].name, "Alpha & Beta")
        XCTAssertEqual(rows[0].sourceURL.absoluteString, "https://disboard.org/server/123")
        XCTAssertEqual(rows[0].source, "DISBOARD")
    }
    func testDiscordMeParsesAttributedPublicCard() {
        let html = #"<section class="sc-block master-block"><a class="sc-link" href="/cool-server">Cool &amp; Calm</a><p>Gaming &amp; friends</p></section>"#
        let rows = ListingHTMLParser.parse(html, source: DirectorySource.all[1])
        XCTAssertEqual(rows.count, 1)
        XCTAssertEqual(rows[0].name, "Cool & Calm")
        XCTAssertEqual(rows[0].sourceURL.absoluteString, "https://discord.me/cool-server")
        XCTAssertTrue(rows[0].blurb.contains("Gaming & friends"))
    }
    func testMalformedMarkupGracefullyReturnsNoListings() {
        XCTAssertTrue(ListingHTMLParser.parse("<html><body>blocked</body></html>", source: DirectorySource.all[0]).isEmpty)
        XCTAssertTrue(ListingHTMLParser.parse("<html><body>blocked</body></html>", source: DirectorySource.all[1]).isEmpty)
    }
    func testListingDescriptionIsBoundedAndFallbackIsHelpful() {
        let empty = ListingRecord(id: "x", name: "X", description: nil, source: "Source", sourceURL: URL(string: "https://example.com/x")!)
        let long = ListingRecord(id: "y", name: "Y", description: String(repeating: "a", count: 500), source: "Source", sourceURL: URL(string: "https://example.com/y")!)
        XCTAssertFalse(empty.blurb.isEmpty)
        XCTAssertEqual(long.blurb.count, 240)
    }
    func testListingFilterAndSortLogic() {
        let rows = [
            ListingRecord(id: "1", name: "Zeta Gaming", description: "Cooperative play", source: "DISBOARD", sourceURL: URL(string: "https://disboard.org/server/1")!),
            ListingRecord(id: "2", name: "Alpha Study", description: "Quiet study room", source: "Discord Me", sourceURL: URL(string: "https://discord.me/alpha")!)
        ]
        XCTAssertEqual(DiscoveryFiltering.apply(rows, source: "DISBOARD", topic: "Gaming", sort: .name).map(\.id), ["1"])
        XCTAssertEqual(DiscoveryFiltering.apply(rows, source: "All sources", topic: "All topics", sort: .name).map(\.name), ["Alpha Study", "Zeta Gaming"])
        XCTAssertEqual(DiscoveryFiltering.apply(rows, source: "Discord Me", topic: "Gaming", sort: .relevance).count, 0)
    }
}
