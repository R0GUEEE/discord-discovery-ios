import Foundation

struct Community: Identifiable, Decodable, Hashable {
    let id: String
    let name: String
    let description: String?
    let icon: String?
    let banner: String?
    let approximate_member_count: Int?
    let approximate_presence_count: Int?
    let preferred_locale: String?
    let categories: [Category]?
    let vanity_url_code: String?
    var memberCount: Int { approximate_member_count ?? 0 }
    var presenceCount: Int { approximate_presence_count ?? 0 }
    var blurb: String { description?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false ? description! : "A public Discord community ready to explore." }
    var inviteURL: URL? { URL(string: "https://discord.gg/\(vanity_url_code ?? id)") }
    var iconURL: URL? { icon.flatMap { URL(string: "https://cdn.discordapp.com/icons/\(id)/\($0).png?size=256") } }
}
struct Category: Decodable, Hashable { let id: Int?; let name: String }

struct DirectoryPage: Decodable { let guilds: [Community]; let total: Int? }

enum DirectoryError: LocalizedError {
    case badResponse, unavailable
    var errorDescription: String? { switch self { case .badResponse: return "The directory returned an unexpected response."; case .unavailable: return "Public discovery is temporarily unavailable. Try again shortly." } }
}

/// Uses Discord's documented unauthenticated guild discovery endpoint only.
/// No user token, private API, HTML scraping, or account connection is involved.
struct CommunityDirectory {
    static let defaultCollections = ["Gaming", "Technology", "Music", "Art", "Education", "Anime", "Science", "Uncategorized"]
    static let endpoint = URL(string: "https://discord.com/api/v10/discovery/guilds")!
    func search(_ query: String, limit: Int = 30) async throws -> [Community] {
        var components = URLComponents(url: Self.endpoint, resolvingAgainstBaseURL: false)!
        components.queryItems = [URLQueryItem(name: "query", value: query.isEmpty ? "" : query), URLQueryItem(name: "limit", value: String(min(max(limit, 1), 50)))]
        var request = URLRequest(url: components.url!, timeoutInterval: 20)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("DiscordScout/1.0 (public directory browser)", forHTTPHeaderField: "User-Agent")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { throw DirectoryError.unavailable }
        if let page = try? JSONDecoder().decode(DirectoryPage.self, from: data) { return page.guilds }
        if let list = try? JSONDecoder().decode([Community].self, from: data) { return list }
        throw DirectoryError.badResponse
    }
}

@MainActor final class DiscoveryModel: ObservableObject {
    @Published var communities: [Community] = []
    @Published var isLoading = false
    @Published var error: String?
    @Published var favorites: Set<String> = Set(UserDefaults.standard.stringArray(forKey: "favorites") ?? [])
    @Published var collections: [String: String] = LibraryStore().load()
    @Published var customCollections: [String] = UserDefaults.standard.stringArray(forKey: "scout.customCollections") ?? []
    private let directory = CommunityDirectory()
    private var request: Task<Void, Never>?
    func load(_ query: String) {
        request?.cancel()
        request = Task {
            isLoading = true; error = nil
            defer { isLoading = false }
            do { communities = try await directory.search(query) }
            catch is CancellationError { }
            catch { self.error = error.localizedDescription; communities = [] }
        }
    }
    func toggle(_ community: Community) {
        if favorites.contains(community.id) { favorites.remove(community.id); collections.removeValue(forKey: community.id) } else { favorites.insert(community.id); collections[community.id] = community.libraryCategory }
        UserDefaults.standard.set(Array(favorites), forKey: "favorites")
        LibraryStore().save(collections)
    }
    func toggleCurated(_ server: CuratedServer) {
        let key = "catalog:" + server.id
        if favorites.contains(key) { favorites.remove(key); collections.removeValue(forKey: key) }
        else { favorites.insert(key); collections[key] = server.category }
        UserDefaults.standard.set(Array(favorites), forKey: "favorites")
        LibraryStore().save(collections)
    }
    func assign(_ community: Community, collection: String) {
        if !favorites.contains(community.id) { favorites.insert(community.id); UserDefaults.standard.set(Array(favorites), forKey: "favorites") }
        collections[community.id] = collection
        if !CommunityDirectory.defaultCollections.contains(collection), !customCollections.contains(collection) { customCollections.append(collection); UserDefaults.standard.set(customCollections, forKey: "scout.customCollections") }
        LibraryStore().save(collections)
    }
    func createCollection(_ name: String) {
        let cleaned = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, !customCollections.contains(cleaned) else { return }
        customCollections.append(cleaned)
        UserDefaults.standard.set(customCollections, forKey: "scout.customCollections")
    }
}
