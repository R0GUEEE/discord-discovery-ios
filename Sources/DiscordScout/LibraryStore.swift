import Foundation

/// Local-only library state. Never represents verified Discord membership.
struct LibraryStore {
    private let defaults: UserDefaults
    private let key = "scout.library.v1"
    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    func load() -> [String: String] {
        guard let data = defaults.data(forKey: key),
              let value = try? JSONDecoder().decode([String: String].self, from: data) else { return [:] }
        return value
    }
    func save(_ value: [String: String]) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        defaults.set(data, forKey: key)
    }
}

extension Community {
    var libraryCategory: String {
        categories?.first?.name.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty ?? "Uncategorized"
    }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
