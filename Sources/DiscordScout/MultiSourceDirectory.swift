import Foundation

struct DirectorySource: Identifiable, Hashable {
    let id: String; let name: String; let baseURL: URL; let format: Format
    enum Format: Hashable { case disboard, discordMe }
    static let all: [DirectorySource] = [
        .init(id: "disboard", name: "DISBOARD", baseURL: URL(string: "https://disboard.org/servers")!, format: .disboard),
        .init(id: "discordme", name: "Discord Me", baseURL: URL(string: "https://discord.me/explore")!, format: .discordMe)
    ]
    func searchURL(_ query: String) -> URL {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return baseURL }
        switch format {
        case .disboard: return URL(string: "https://disboard.org/servers/tag/\(q.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? q)") ?? baseURL
        case .discordMe: return URL(string: "https://discord.me/servers/tag/\(q.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? q)") ?? baseURL
        }
    }
}

/// Conservative, public-page-only HTML adapters. No login, private endpoints,
/// automated pagination, join links, or anti-bot workarounds.
enum ListingHTMLParser {
    static func text(_ html: String) -> String {
        let noScripts = html.replacingOccurrences(of: "(?is)<(script|style)[^>]*>.*?</\\1>", with: " ", options: .regularExpression)
        let tags = noScripts.replacingOccurrences(of: "(?s)<[^>]+>", with: " ", options: .regularExpression)
        return tags.replacingOccurrences(of: "&amp;", with: "&").replacingOccurrences(of: "&quot;", with: "\"").replacingOccurrences(of: "&#39;", with: "'").replacingOccurrences(of: "&lt;", with: "<").replacingOccurrences(of: "&gt;", with: ">").replacingOccurrences(of: "&#x([0-9a-fA-F]+);", with: "", options: .regularExpression).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }
    static func attr(_ name: String, in tag: String) -> String? {
        let pattern = "(?i)\\b\(NSRegularExpression.escapedPattern(for: name))\\s*=\\s*['\\\"]([^'\\\"]+)['\\\"]"
        guard let r = try? NSRegularExpression(pattern: pattern), let m = r.firstMatch(in: tag, range: NSRange(tag.startIndex..., in: tag)), let range = Range(m.range(at: 1), in: tag) else { return nil }
        return String(tag[range]).replacingOccurrences(of: "&amp;", with: "&")
    }
    static func parse(_ html: String, source: DirectorySource) -> [ListingRecord] {
        switch source.format { case .disboard: parseDisboard(html); case .discordMe: parseDiscordMe(html) }
    }
    private static func parseDisboard(_ html: String) -> [ListingRecord] {
        let pattern = "(?is)<div[^>]*class=['\\\"][^'\\\"]*\\blisting-card\\b[^'\\\"]*['\\\"][^>]*>(.*?)</div>\\s*</div>"
        return blocks(html, pattern: pattern).compactMap { block in
            guard let match = block.range(of: "(?is)<a[^>]+href=['\\\"](/server/[0-9]+)['\\\"][^>]*>(.*?)</a>", options: .regularExpression), let href = block[match].range(of: "/server/[0-9]+", options: .regularExpression) else { return nil }
            let id = String(block[href]); let anchor = String(block[match]); var name = text(anchor).trimmingCharacters(in: .whitespacesAndNewlines)
            if name.isEmpty { name = attr("title", in: anchor) ?? attr("alt", in: anchor) ?? "" }
            guard !name.isEmpty else { return nil }
            let desc = block.range(of: "(?is)<div[^>]*class=['\\\"][^'\\\"]*\\bserver-description\\b[^'\\\"]*['\\\"][^>]*>(.*?)</div>", options: .regularExpression).map { text(String(block[$0])) }
            return ListingRecord(id: "disboard:" + id, name: name, description: desc, source: "DISBOARD", sourceURL: URL(string: "https://disboard.org\(id)")!)
        }
    }
    private static func parseDiscordMe(_ html: String) -> [ListingRecord] {
        let pattern = "(?is)<section[^>]*class=['\\\"][^'\\\"]*\\bsc-block\\b[^'\\\"]*['\\\"][^>]*>(.*?)</section>"
        return blocks(html, pattern: pattern).compactMap { block in
            guard let range = block.range(of: "(?is)<a[^>]*class=['\\\"]sc-link['\\\"][^>]*>.*?</a>", options: .regularExpression), let href = attr("href", in: String(block[range])), let url = URL(string: href, relativeTo: URL(string: "https://discord.me")!), url.host == "discord.me" else { return nil }
            let name = text(String(block[range])); guard !name.isEmpty else { return nil }
            return ListingRecord(id: "discordme:" + url.path, name: name, description: text(String(block)), source: "Discord Me", sourceURL: url)
        }
    }
    private static func blocks(_ html: String, pattern: String) -> [Substring] {
        guard let r = try? NSRegularExpression(pattern: pattern) else { return [] }
        return r.matches(in: html, range: NSRange(html.startIndex..., in: html)).compactMap { m in Range(m.range, in: html).map { html[$0] } }
    }
}

struct ListingRecord: Identifiable, Hashable {
    let id: String; let name: String; let description: String?; let source: String; let sourceURL: URL
    var blurb: String { let s = (description ?? "").trimmingCharacters(in: .whitespacesAndNewlines); return s.isEmpty ? "Open the original listing for details." : String(s.prefix(240)) }
}

@MainActor final class MultiSourceDirectory: ObservableObject {
    @Published private(set) var records: [ListingRecord] = []
    @Published private(set) var failures: [String] = []
    @Published var isLoading = false
    private var task: Task<Void, Never>?
    func search(_ query: String) {
        task?.cancel()
        task = Task {
            isLoading = true; failures = []; records = []
            defer { isLoading = false }
            let sources = DirectorySource.all
            await withTaskGroup(of: (String, [ListingRecord]?, String?).self) { group in
                for source in sources { group.addTask {
                    do {
                        var request = URLRequest(url: source.searchURL(query), timeoutInterval: 18)
                        request.setValue("text/html,application/xhtml+xml", forHTTPHeaderField: "Accept")
                        request.setValue("DiscordScout/2.0 (public directory browser; contact: project repository)", forHTTPHeaderField: "User-Agent")
                        let (data, response) = try await URLSession.shared.data(for: request)
                        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { return (source.id, nil, "HTTP response unavailable") }
                        guard let html = String(data: data, encoding: .utf8) else { return (source.id, nil, "Page was not UTF-8 HTML") }
                        return (source.id, ListingHTMLParser.parse(html, source: source), nil)
                    } catch { return (source.id, nil, error.localizedDescription) }
                } }
                for await (sourceID, parsed, failure) in group {
                    if Task.isCancelled { return }
                    if let parsed { records += parsed } else { failures.append("\(sources.first(where: {$0.id == sourceID})?.name ?? sourceID): \(failure ?? "Unavailable")") }
                }
            }
            var seen = Set<String>(); records = records.filter { seen.insert($0.id).inserted }
        }
    }
}


enum ListingSort: Equatable { case relevance, name }
enum DiscoveryFiltering {
    static func apply(_ records: [ListingRecord], source: String, topic: String, sort: ListingSort) -> [ListingRecord] {
        var result = records.filter { record in
            (source == "All sources" || record.source == source) &&
            (topic == "All topics" || record.name.localizedCaseInsensitiveContains(topic) || (record.description ?? "").localizedCaseInsensitiveContains(topic))
        }
        if sort == .name { result.sort { $0.name.localizedStandardCompare($1.name) == .orderedAscending } }
        return result
    }
}
