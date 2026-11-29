import SwiftUI

private let ink = Color(red: 0.09, green: 0.10, blue: 0.16)
private let violet = Color(red: 0.48, green: 0.38, blue: 0.98)

struct DiscoveryView: View {
    @StateObject private var model = DiscoveryModel()
    @State private var search = ""
    @State private var category = "For you"
    @State private var tab = 0
    @State private var selected: Community?
    @FocusState private var focused: Bool
    private let categories = ["For you", "Gaming", "Technology", "Music", "Art", "Education", "Anime", "Science"]
    private var shown: [Community] { (tab == 1 ? model.communities.filter { model.favorites.contains($0.id) } : model.communities) }
    var body: some View {
        ZStack {
            Color(red: 0.965, green: 0.96, blue: 0.99).ignoresSafeArea()
            VStack(spacing: 0) {
                header
                if tab == 0 { content } else { favoritesContent }
                tabBar
            }
        }
        .preferredColorScheme(.light)
        .task { model.load("") }
        .onChange(of: search) { value in
            Task { try? await Task.sleep(nanoseconds: 350_000_000); guard value == search else { return }; model.load(value) }
        }
        .sheet(item: $selected) { community in CommunityDetail(community: community, isFavorite: model.favorites.contains(community.id)) { model.toggle(community) } }
    }
    private var header: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("SCOUT").font(.system(size: 12, weight: .heavy, design: .rounded)).tracking(2.4).foregroundStyle(violet)
                    Text("Find your people.").font(.system(size: 29, weight: .bold, design: .rounded)).foregroundStyle(ink)
                }
                Spacer()
                Image(systemName: "sparkles").font(.system(size: 20, weight: .semibold)).foregroundStyle(violet).frame(width: 46, height: 46).background(.white, in: Circle())
            }
            HStack(spacing: 11) {
                Image(systemName: "magnifyingglass").foregroundStyle(violet)
                TextField("Search communities", text: $search).focused($focused).submitLabel(.search).autocorrectionDisabled()
                if !search.isEmpty { Button { search = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary) } }
            }.padding(15).background(.white, in: RoundedRectangle(cornerRadius: 16)).overlay(RoundedRectangle(cornerRadius: 16).stroke(violet.opacity(0.12), lineWidth: 1))
            if tab == 0 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 9) { ForEach(categories, id: \.self) { item in Button { category = item; if item != "For you" { search = item } else { search = "" } } label: { Text(item).font(.system(size: 13, weight: .semibold)).padding(.horizontal, 14).padding(.vertical, 9).foregroundStyle(category == item ? .white : ink.opacity(0.7)).background(category == item ? violet : .white, in: Capsule()) } } }
                }
            }
        }.padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 15)
    }
    private var content: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 4) { Text(search.isEmpty ? "Explore communities" : "Search results").font(.system(size: 21, weight: .bold, design: .rounded)).foregroundStyle(ink); Text(search.isEmpty ? "A good place to start." : "Public servers matching ‘\(search)’").font(.system(size: 13)).foregroundStyle(.secondary) }
                    Spacer(); if !model.communities.isEmpty { Text("\(model.communities.count) found").font(.system(size: 12, weight: .medium)).foregroundStyle(.secondary) }
                }.padding(.top, 4)
                if model.isLoading && model.communities.isEmpty { ProgressView("Finding your next community…").frame(maxWidth: .infinity).padding(.vertical, 50) }
                else if let error = model.error { errorCard(error) }
                else if model.communities.isEmpty { emptyState("No communities found", detail: "Try a different search or category.", icon: "sparkle.magnifyingglass") }
                else { LazyVStack(spacing: 12) { ForEach(Array(shown.enumerated()), id: \.element.id) { index, community in CommunityCard(community: community, favorite: model.favorites.contains(community.id), featured: index == 0, onFavorite: { model.toggle(community) }, onTap: { selected = community }) } } }
                Text("Directory results are provided by Discord. Community availability and invite rules can change.").font(.system(size: 11)).foregroundStyle(.secondary).padding(.top, 4).padding(.bottom, 16)
            }.padding(.horizontal, 20)
        }
    }
    private var favoritesContent: some View {
        ScrollView { VStack(alignment: .leading, spacing: 16) { Text("Your saved servers").font(.system(size: 22, weight: .bold, design: .rounded)).foregroundStyle(ink).padding(.top, 8)
            let saved = model.communities.filter { model.favorites.contains($0.id) }
            if saved.isEmpty { emptyState("Your shortlist starts here", detail: "Tap the heart on any community to save it.", icon: "heart") }
            else { ForEach(saved) { community in CommunityCard(community: community, favorite: true, featured: false, onFavorite: { model.toggle(community) }, onTap: { selected = community }) } }
        }.padding(.horizontal, 20) }.frame(maxWidth: .infinity, alignment: .topLeading)
    }
    private var tabBar: some View {
        HStack {
            tabButton("Discover", icon: "safari", index: 0)
            Spacer()
            tabButton("Saved", icon: "heart", index: 1)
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
    let community: Community; let isFavorite: Bool; let onFavorite: () -> Void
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
                    Button { if let url = community.inviteURL { UIApplication.shared.open(url) } } label: { Label("Open Discord invite", systemImage: "arrow.up.right").font(.system(size: 16, weight: .bold)).frame(maxWidth: .infinity).padding(16) }.buttonStyle(.borderedProminent).tint(violet)
                    Button(action: onFavorite) { Label(isFavorite ? "Saved to shortlist" : "Save for later", systemImage: isFavorite ? "heart.fill" : "heart").font(.system(size: 14, weight: .semibold)).frame(maxWidth: .infinity).padding(12) }.buttonStyle(.bordered).tint(violet)
                    Text("Scout is an independent discovery tool and is not affiliated with Discord. Always review a community's rules before participating.").font(.system(size: 11)).foregroundStyle(.secondary)
                }.padding(20)
            }.background(Color(red: 0.965, green: 0.96, blue: 0.99)).toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() }.foregroundStyle(violet) } }
        }
    }
    private func stat(_ title: String, value: Int) -> some View { VStack(alignment: .leading, spacing: 4) { Text(value.formatted()).font(.system(size: 22, weight: .bold, design: .rounded)).foregroundStyle(ink); Text(title).font(.system(size: 12)).foregroundStyle(.secondary) }.frame(maxWidth: .infinity, alignment: .leading).padding(16).background(.white, in: RoundedRectangle(cornerRadius: 18)) }
}
