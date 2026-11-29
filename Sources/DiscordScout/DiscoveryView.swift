import SwiftUI

private let ink = Color(red: 0.09, green: 0.10, blue: 0.16)
private let violet = Color(red: 0.48, green: 0.38, blue: 0.98)

struct DiscoveryView: View {
    @StateObject private var model = DiscoveryModel()
    @State private var search = ""
    @State private var category = "For you"
    @State private var tab = 0
    @State private var selected: Community?
    @State private var selectedCurated: CuratedServer?
    @State private var catalogQuery = ""
    @State private var catalogCategory = "All"
    @State private var collectionDraft = ""
    @State private var showingCollectionPrompt = false
    @FocusState private var focused: Bool
    private var catalogCategories: [String] { ["All"] + Array(Set(CuratedCatalog.servers.map(\.category))).sorted() }
    private var filteredCatalog: [CuratedServer] { CuratedCatalog.servers.filter { (catalogCategory == "All" || $0.category == catalogCategory) && (catalogQuery.isEmpty || "\($0.name) \($0.description) \($0.category)".localizedCaseInsensitiveContains(catalogQuery)) } }
    private var savedCurated: [CuratedServer] { CuratedCatalog.servers.filter { model.favorites.contains("catalog:" + $0.id) } }
    private let categories = ["For you", "Gaming", "Technology", "Music", "Art", "Education", "Anime", "Science"]
    private var saved: [Community] { model.communities.filter { model.favorites.contains($0.id) } }
    private var libraryGroups: [String] { Array(Set(saved.map { model.collections[$0.id] ?? $0.libraryCategory })).sorted() }
    var body: some View {
        ZStack {
            Color(red: 0.965, green: 0.96, blue: 0.99).ignoresSafeArea()
            VStack(spacing: 0) {
                header
                if tab == 0 { content } else { libraryContent }
                tabBar
            }
        }
        .preferredColorScheme(.light)
        .task { model.load("") }
        .onChange(of: search) { value in
            Task { try? await Task.sleep(nanoseconds: 350_000_000); guard value == search else { return }; model.load(value) }
        }
        .sheet(item: $selectedCurated) { server in CuratedDetail(server: server, isSaved: model.favorites.contains("catalog:" + server.id), onSave: { model.toggleCurated(server) }) }
        .sheet(item: $selected) { community in
            CommunityDetail(community: community, isFavorite: model.favorites.contains(community.id), collection: model.collections[community.id] ?? community.libraryCategory, onFavorite: { model.toggle(community) }, onCollection: { collectionDraft = $0; model.assign(community, collection: $0) })
        }
        .alert("Organize in a collection", isPresented: $showingCollectionPrompt) {
            TextField("Collection name", text: $collectionDraft)
            Button("Save") { model.createCollection(collectionDraft); collectionDraft = "" }
            Button("Cancel", role: .cancel) { collectionDraft = "" }
        } message: { Text("Collections are private to this device.") }
    }
    private var header: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("SCOUT").font(.system(size: 12, weight: .heavy, design: .rounded)).tracking(2.4).foregroundStyle(violet)
                    Text(tab == 0 ? "Find your people." : "Your server library.").font(.system(size: 29, weight: .bold, design: .rounded)).foregroundStyle(ink)
                }
                Spacer()
                Image(systemName: tab == 0 ? "sparkles" : "books.vertical.fill").font(.system(size: 20, weight: .semibold)).foregroundStyle(violet).frame(width: 46, height: 46).background(.white, in: Circle())
            }
            if tab == 0 {
                HStack(spacing: 11) {
                    Image(systemName: "magnifyingglass").foregroundStyle(violet)
                    TextField("Search public communities", text: $search).focused($focused).submitLabel(.search).autocorrectionDisabled()
                    if !search.isEmpty { Button { search = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary) } }
                }.padding(15).background(.white, in: RoundedRectangle(cornerRadius: 16)).overlay(RoundedRectangle(cornerRadius: 16).stroke(violet.opacity(0.12), lineWidth: 1))
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 9) { ForEach(categories, id: \.self) { item in Button { category = item; search = item == "For you" ? "" : item } label: { Text(item).font(.system(size: 13, weight: .semibold)).padding(.horizontal, 14).padding(.vertical, 9).foregroundStyle(category == item ? .white : ink.opacity(0.7)).background(category == item ? violet : .white, in: Capsule()) } } }
                }
            } else {
                Text("Saved servers stay on this device. Membership is not synced or verified.").font(.system(size: 13)).foregroundStyle(.secondary)
            }
        }.padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 15)
    }
    private var content: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .firstTextBaseline) { VStack(alignment: .leading, spacing: 4) { Text("Public invite library").font(.system(size: 21, weight: .bold, design: .rounded)).foregroundStyle(ink); Text("Curated from public project documentation · \(filteredCatalog.count) servers").font(.system(size: 12)).foregroundStyle(.secondary) }; Spacer() }
                HStack(spacing: 10) { Image(systemName: "magnifyingglass").foregroundStyle(violet); TextField("Search curated servers", text: $catalogQuery).autocorrectionDisabled() }.padding(13).background(.white, in: RoundedRectangle(cornerRadius: 14))
                ScrollView(.horizontal, showsIndicators: false) { HStack(spacing: 8) { ForEach(catalogCategories, id: \.self) { item in Button { catalogCategory = item } label: { Text(item).font(.system(size: 12, weight: .semibold)).padding(.horizontal, 13).padding(.vertical, 8).foregroundStyle(catalogCategory == item ? .white : ink.opacity(0.7)).background(catalogCategory == item ? violet : .white, in: Capsule()) } } } }
                LazyVStack(spacing: 12) { ForEach(filteredCatalog) { server in CuratedCard(server: server, favorite: model.favorites.contains("catalog:" + server.id), onFavorite: { model.toggleCurated(server) }, onTap: { selectedCurated = server }) } }
                Text("Source and invite checked May 14, 2026. HTTP 200 only indicates Discord returned invite data then; it does not guarantee safety, current access, or server quality. Links are from public GitHub documentation and may change.").font(.system(size: 11)).foregroundStyle(.secondary).padding(.vertical, 10)
                HStack(alignment: .firstTextBaseline) { VStack(alignment: .leading, spacing: 4) { Text(search.isEmpty ? "Live Discord discovery" : "Search results").font(.system(size: 21, weight: .bold, design: .rounded)).foregroundStyle(ink); Text("Separate, live public discovery results from Discord.").font(.system(size: 12)).foregroundStyle(.secondary) }; Spacer(); if !model.communities.isEmpty { Text("\(model.communities.count) found").font(.system(size: 12, weight: .medium)).foregroundStyle(.secondary) } }.padding(.top, 8)
                if model.isLoading && model.communities.isEmpty { ProgressView("Finding public communities…").frame(maxWidth: .infinity).padding(.vertical, 25) }
                else if let error = model.error { errorCard(error) }
                else if !model.communities.isEmpty { LazyVStack(spacing: 12) { ForEach(Array(model.communities.enumerated()), id: \.element.id) { index, community in CommunityCard(community: community, favorite: model.favorites.contains(community.id), featured: index == 0, onFavorite: { model.toggle(community) }, onTap: { selected = community }) } } }
                Text("Live results provided by Discord. Directory availability may vary.").font(.system(size: 11)).foregroundStyle(.secondary).padding(.top, 4).padding(.bottom, 16)
            }.padding(.horizontal, 20)
        }
    }
    private var libraryContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                HStack { Text("Saved servers").font(.system(size: 22, weight: .bold, design: .rounded)).foregroundStyle(ink); Spacer(); Button { collectionDraft = ""; showingCollectionPrompt = true } label: { Label("New collection", systemImage: "plus").font(.system(size: 12, weight: .semibold)).foregroundStyle(violet) } }
                if !savedCurated.isEmpty {
                    VStack(alignment: .leading, spacing: 11) {
                        HStack { Image(systemName: "checkmark.seal.fill").foregroundStyle(violet); Text("Curated public servers").font(.system(size: 16, weight: .bold, design: .rounded)).foregroundStyle(ink); Spacer(); Text("\(savedCurated.count)").font(.system(size: 12, weight: .semibold)).foregroundStyle(.secondary) }
                        ForEach(savedCurated) { server in CuratedCard(server: server, favorite: true, onFavorite: { model.toggleCurated(server) }, onTap: { selectedCurated = server }) }
                    }
                }
                if saved.isEmpty && savedCurated.isEmpty {
                    emptyState("Your library starts here", detail: "Save curated public servers or live discovery results. Organize your personal library into collections.", icon: "books.vertical")
                } else {
                    ForEach(libraryGroups, id: \.self) { group in
                        VStack(alignment: .leading, spacing: 11) {
                            HStack { Image(systemName: "folder.fill").foregroundStyle(violet); Text(group).font(.system(size: 16, weight: .bold, design: .rounded)).foregroundStyle(ink); Spacer(); Text("\(saved.filter { (model.collections[$0.id] ?? $0.libraryCategory) == group }.count)").font(.system(size: 12, weight: .semibold)).foregroundStyle(.secondary) }
                            ForEach(saved.filter { (model.collections[$0.id] ?? $0.libraryCategory) == group }) { community in
                                CommunityCard(community: community, favorite: true, featured: false, onFavorite: { model.toggle(community) }, onTap: { selected = community })
                            }
                        }
                    }
                }
                if !model.customCollections.isEmpty {
                    VStack(alignment: .leading, spacing: 8) { Text("Your collections").font(.system(size: 15, weight: .bold, design: .rounded)); ForEach(model.customCollections, id: \.self) { name in HStack { Image(systemName: "folder").foregroundStyle(violet); Text(name); Spacer() }.font(.system(size: 13)).padding(12).background(.white, in: RoundedRectangle(cornerRadius: 12)) } }
                }
            }.padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 20)
        }.frame(maxWidth: .infinity, alignment: .topLeading)
    }
    private var tabBar: some View {
        HStack {
            tabButton("Browse", icon: "safari", index: 0)
            Spacer()
            tabButton("Library", icon: "books.vertical", index: 1)
            Spacer()
            Button { if let url = URL(string: "https://discord.com/servers") { UIApplication.shared.open(url) } } label: { VStack(spacing: 5) { Image(systemName: "arrow.up.right.square"); Text("Discord") }.font(.system(size: 11, weight: .semibold)).foregroundStyle(.secondary).frame(width: 72) }
        }.padding(.horizontal, 32).padding(.top, 12).padding(.bottom, 8).background(.white.shadow(.drop(color: .black.opacity(0.04), radius: 8, y: -3)))
    }
    private func tabButton(_ title: String, icon: String, index: Int) -> some View { Button { tab = index } label: { VStack(spacing: 5) { Image(systemName: icon); Text(title) }.font(.system(size: 11, weight: .semibold)).foregroundStyle(tab == index ? violet : .secondary).frame(width: 72) } }
    private func emptyState(_ title: String, detail: String, icon: String) -> some View { VStack(spacing: 10) { Image(systemName: icon).font(.system(size: 30)).foregroundStyle(violet); Text(title).font(.system(size: 17, weight: .bold, design: .rounded)).foregroundStyle(ink); Text(detail).font(.system(size: 13)).foregroundStyle(.secondary).multilineTextAlignment(.center) }.frame(maxWidth: .infinity).padding(36).background(.white, in: RoundedRectangle(cornerRadius: 22)) }
    private func errorCard(_ message: String) -> some View { VStack(spacing: 12) { Image(systemName: "wifi.exclamationmark").font(.system(size: 28)).foregroundStyle(violet); Text(message).multilineTextAlignment(.center).font(.system(size: 14)); Button("Try again") { model.load(search) }.buttonStyle(.borderedProminent).tint(violet) }.frame(maxWidth: .infinity).padding(28).background(.white, in: RoundedRectangle(cornerRadius: 20)) }
}

private struct CommunityCard: View {
    let community: Community; let favorite: Bool; let featured: Bool; let onFavorite: () -> Void; let onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                if featured { HStack(spacing: 5) { Image(systemName: "sparkles"); Text("TRENDING DISCOVERY") }.font(.system(size: 10, weight: .heavy)).tracking(1).foregroundStyle(violet) }
                HStack(alignment: .top, spacing: 13) {
                    AsyncImage(url: community.iconURL) { image in image.resizable().scaledToFill() } placeholder: { ZStack { RoundedRectangle(cornerRadius: 16).fill(Color(hue: Double(abs(community.id.hashValue % 100)) / 100, saturation: 0.3, brightness: 0.98)); Image(systemName: "person.3.fill").foregroundStyle(violet) } }.frame(width: 58, height: 58).clipShape(RoundedRectangle(cornerRadius: 16))
                    VStack(alignment: .leading, spacing: 5) { Text(community.name).font(.system(size: 16, weight: .bold, design: .rounded)).foregroundStyle(ink).lineLimit(1); Text(community.blurb).font(.system(size: 12)).foregroundStyle(.secondary).lineLimit(2) }
                    Spacer(minLength: 0)
                    Button(action: onFavorite) { Image(systemName: favorite ? "heart.fill" : "heart").font(.system(size: 16, weight: .semibold)).foregroundStyle(favorite ? .pink : .secondary).padding(4) }.buttonStyle(.plain)
                }
                HStack(spacing: 12) { Label(compact(community.memberCount), systemImage: "person.2.fill"); Label("\(compact(community.presenceCount)) online", systemImage: "circle.fill").labelStyle(CompactLabelStyle()); Spacer(); Text("VIEW SERVER  ›").font(.system(size: 9, weight: .heavy)).tracking(0.7).foregroundStyle(violet) }.font(.system(size: 11, weight: .medium)).foregroundStyle(.secondary)
            }.padding(15).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 20)).overlay(RoundedRectangle(cornerRadius: 20).stroke(featured ? violet.opacity(0.2) : Color.black.opacity(0.035), lineWidth: 1))
        }.buttonStyle(.plain)
    }
    private func compact(_ count: Int) -> String { count >= 1_000_000 ? String(format: "%.1fM", Double(count) / 1_000_000) : count >= 1_000 ? String(format: "%.1fK", Double(count) / 1_000) : "\(count)" }
}
private struct CompactLabelStyle: LabelStyle { func makeBody(configuration: Configuration) -> some View { HStack(spacing: 5) { configuration.icon.font(.system(size: 6)).foregroundStyle(.green); configuration.title } } }

private struct CommunityDetail: View {
    let community: Community; let isFavorite: Bool; let collection: String
    let onFavorite: () -> Void; let onCollection: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ZStack(alignment: .bottomLeading) {
                        RoundedRectangle(cornerRadius: 24).fill(LinearGradient(colors: [violet, Color(red: 0.72, green: 0.52, blue: 0.95)], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(height: 175)
                        HStack(spacing: 14) { AsyncImage(url: community.iconURL) { $0.resizable().scaledToFill() } placeholder: { Image(systemName: "person.3.fill").foregroundStyle(violet).frame(maxWidth: .infinity, maxHeight: .infinity).background(.white) }.frame(width: 76, height: 76).clipShape(RoundedRectangle(cornerRadius: 19)).overlay(RoundedRectangle(cornerRadius: 19).stroke(.white, lineWidth: 3)); VStack(alignment: .leading, spacing: 4) { Text(community.name).font(.system(size: 20, weight: .bold, design: .rounded)).foregroundStyle(.white).lineLimit(2); Text("PUBLIC COMMUNITY").font(.system(size: 10, weight: .heavy)).tracking(1.1).foregroundStyle(.white.opacity(0.8)) } }.padding(18)
                    }
                    HStack(spacing: 12) { stat("Members", value: community.memberCount); stat("Online now", value: community.presenceCount) }
                    VStack(alignment: .leading, spacing: 8) { Text("About this community").font(.system(size: 18, weight: .bold, design: .rounded)); Text(community.blurb).font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4) }
                    if let categories = community.categories, !categories.isEmpty { VStack(alignment: .leading, spacing: 10) { Text("Topics").font(.system(size: 18, weight: .bold, design: .rounded)); ScrollView(.horizontal, showsIndicators: false) { HStack { ForEach(categories, id: \.self) { Text($0.name).font(.system(size: 12, weight: .semibold)).padding(.horizontal, 12).padding(.vertical, 8).background(violet.opacity(0.1), in: Capsule()).foregroundStyle(violet) } } } } }
                    HStack { Text("Library collection").font(.system(size: 14, weight: .semibold)); Spacer(); Menu { ForEach([community.libraryCategory] + CommunityDirectory.defaultCollections, id: \.self) { name in Button(name) { onCollection(name) } }; Button("Custom collection…") { onCollection("My collection") } } label: { Label(collection, systemImage: "folder").font(.system(size: 13, weight: .semibold)).foregroundStyle(violet) } }.padding(14).background(.white, in: RoundedRectangle(cornerRadius: 14))
                    Button { if let url = community.inviteURL { UIApplication.shared.open(url) } } label: { Label("Open Discord invite", systemImage: "arrow.up.right").font(.system(size: 16, weight: .bold)).frame(maxWidth: .infinity).padding(16) }.buttonStyle(.borderedProminent).tint(violet)
                    Button(action: onFavorite) { Label(isFavorite ? "Saved in your library" : "Save to library", systemImage: isFavorite ? "heart.fill" : "heart").font(.system(size: 14, weight: .semibold)).frame(maxWidth: .infinity).padding(12) }.buttonStyle(.bordered).tint(violet)
                    Text("Opening the invite hands off to Discord or your browser. Scout does not join servers or verify membership. This independent app is not affiliated with Discord.").font(.system(size: 11)).foregroundStyle(.secondary)
                }.padding(20)
            }.background(Color(red: 0.965, green: 0.96, blue: 0.99)).toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() }.foregroundStyle(violet) } }
        }
    }
    private func stat(_ title: String, value: Int) -> some View { VStack(alignment: .leading, spacing: 4) { Text(value.formatted()).font(.system(size: 22, weight: .bold, design: .rounded)).foregroundStyle(ink); Text(title).font(.system(size: 12)).foregroundStyle(.secondary) }.frame(maxWidth: .infinity, alignment: .leading).padding(16).background(.white, in: RoundedRectangle(cornerRadius: 18)) }
}

private struct CuratedCard: View {
    let server: CuratedServer; let favorite: Bool; let onFavorite: () -> Void; let onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "person.3.fill").font(.system(size: 19)).foregroundStyle(violet).frame(width: 48, height: 48).background(violet.opacity(0.09), in: RoundedRectangle(cornerRadius: 14))
                VStack(alignment: .leading, spacing: 5) {
                    HStack { Text(server.name).font(.system(size: 15, weight: .bold, design: .rounded)).foregroundStyle(ink).lineLimit(1); Spacer(minLength: 4); Button(action: onFavorite) { Image(systemName: favorite ? "heart.fill" : "heart").foregroundStyle(favorite ? .pink : .secondary) }.buttonStyle(.plain) }
                    Text(server.description).font(.system(size: 12)).foregroundStyle(.secondary).lineLimit(2)
                    HStack { Text(server.category).foregroundStyle(violet); Text("·"); Text(server.sourceLabel); Spacer(); Text("DETAILS ›").fontWeight(.bold).foregroundStyle(violet) }.font(.system(size: 10))
                }
            }.padding(14).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 18)).overlay(RoundedRectangle(cornerRadius: 18).stroke(violet.opacity(0.1), lineWidth: 1))
        }.buttonStyle(.plain)
    }
}

private struct CuratedDetail: View {
    let server: CuratedServer; let isSaved: Bool; let onSave: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var copied = false
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 19) {
                    HStack(spacing: 14) { Image(systemName: "person.3.fill").font(.system(size: 29)).foregroundStyle(.white).frame(width: 70, height: 70).background(violet.gradient, in: RoundedRectangle(cornerRadius: 20)); VStack(alignment: .leading, spacing: 5) { Text(server.name).font(.system(size: 22, weight: .bold, design: .rounded)); Text(server.category.uppercased()).font(.system(size: 10, weight: .heavy)).tracking(1).foregroundStyle(violet) } }
                    Text(server.description).font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(3)
                    VStack(alignment: .leading, spacing: 7) { Label("Public source", systemImage: "link").font(.system(size: 13, weight: .bold)); Link(server.sourceURL.absoluteString, destination: server.sourceURL).font(.system(size: 12)).textSelection(.enabled) }.padding(14).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 14))
                    VStack(alignment: .leading, spacing: 6) { Text("Invite link").font(.system(size: 13, weight: .bold)); Text(server.inviteURL.absoluteString).font(.system(size: 12, design: .monospaced)).foregroundStyle(.secondary).textSelection(.enabled); Text("Last checked May 14, 2026: Discord invite endpoint responded HTTP 200. Invites can expire or change; this is not a safety or availability guarantee.").font(.system(size: 11)).foregroundStyle(.secondary) }.padding(14).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 14))
                    Button { UIApplication.shared.open(server.inviteURL) } label: { Label("Open invite", systemImage: "arrow.up.right").font(.system(size: 15, weight: .bold)).frame(maxWidth: .infinity).padding(15) }.buttonStyle(.borderedProminent).tint(violet)
                    Button { UIPasteboard.general.url = server.inviteURL; copied = true } label: { Label(copied ? "Invite copied" : "Copy invite", systemImage: copied ? "checkmark" : "doc.on.doc").frame(maxWidth: .infinity).padding(12) }.buttonStyle(.bordered).tint(violet)
                    Button(action: onSave) { Label(isSaved ? "Saved in your library" : "Save to library", systemImage: isSaved ? "heart.fill" : "heart").frame(maxWidth: .infinity).padding(12) }.buttonStyle(.bordered).tint(violet)
                    Text("Scout is independent and does not join servers, verify membership, or guarantee invite safety. Review a server carefully before joining.").font(.system(size: 11)).foregroundStyle(.secondary)
                }.padding(20)
            }.background(Color(red: 0.965, green: 0.96, blue: 0.99)).toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() }.foregroundStyle(violet) } }
        }
    }
}
