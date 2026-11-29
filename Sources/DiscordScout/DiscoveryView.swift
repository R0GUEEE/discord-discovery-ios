import SwiftUI

private let ink = Color(red: 0.08, green: 0.10, blue: 0.17)
private let violet = Color(red: 0.39, green: 0.29, blue: 0.91)
private let canvas = Color(red: 0.96, green: 0.955, blue: 0.98)

private struct DirectoryLink: Identifiable {
    let name: String; let url: URL; let mode: String
    var id: String { name }
    static let all: [DirectoryLink] = [
        .init(name: "DISBOARD", url: URL(string: "https://disboard.org/en/search")!, mode: "Live listings"),
        .init(name: "DiscordServers.com", url: URL(string: "https://discordservers.com/")!, mode: "Open directory"),
        .init(name: "CommunityOne", url: URL(string: "https://communityone.io/servers/")!, mode: "Open directory"),
        .init(name: "Discadia", url: URL(string: "https://discadia.com/")!, mode: "Open directory"),
        .init(name: "The Hive Index", url: URL(string: "https://thehiveindex.com/platforms/discord/")!, mode: "Open directory"),
        .init(name: "Top.gg", url: URL(string: "https://top.gg/discord/servers")!, mode: "Open directory"),
        .init(name: "Discord.me", url: URL(string: "https://discord.me/explore")!, mode: "Live listings")
    ]
}

struct DiscoveryView: View {
    @StateObject private var directory = MultiSourceDirectory()
    @State private var query = ""
    @State private var selectedSource = "All listings"
    @State private var selected: ListingRecord?
    private var visible: [ListingRecord] { directory.records.filter { selectedSource == "All listings" || $0.source == selectedSource } }
    var body: some View {
        NavigationStack {
            ZStack {
                canvas.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        header
                        searchBox
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Browse servers").font(.system(size: 22, weight: .bold, design: .rounded)).foregroundStyle(ink)
                                Text("Public communities from independent directories").font(.system(size: 12)).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Menu {
                                Button("All listings") { selectedSource = "All listings" }
                                ForEach(DirectorySource.all, id: \.id) { source in Button(source.name) { selectedSource = source.name } }
                            } label: {
                                Image(systemName: "slider.horizontal.3").font(.system(size: 16, weight: .semibold)).foregroundStyle(violet).frame(width: 43, height: 43).background(.white, in: RoundedRectangle(cornerRadius: 14))
                            }
                        }
                        if directory.isLoading { HStack(spacing: 10) { ProgressView().tint(violet); Text("Checking public listings…").font(.system(size: 13)).foregroundStyle(.secondary) }.padding(14).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 15)) }
                        if !directory.failures.isEmpty {
                            VStack(alignment: .leading, spacing: 7) {
                                Label("Live sources may be unavailable", systemImage: "wifi.exclamationmark").font(.system(size: 13, weight: .bold)).foregroundStyle(ink)
                                ForEach(directory.failures, id: \.self) { Text($0).font(.system(size: 11)).foregroundStyle(.secondary) }
                            }.padding(14).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 16))
                        }
                        if visible.isEmpty && !directory.isLoading {
                            VStack(spacing: 9) { Image(systemName: "sparkle.magnifyingglass").font(.system(size: 27)).foregroundStyle(violet); Text("No matching listings yet").font(.system(size: 16, weight: .bold)).foregroundStyle(ink); Text("Try another topic or open one of the directories below.").font(.system(size: 12)).foregroundStyle(.secondary).multilineTextAlignment(.center) }.frame(maxWidth: .infinity).padding(23).background(.white, in: RoundedRectangle(cornerRadius: 18))
                        }
                        LazyVStack(spacing: 12) {
                            ForEach(visible) { record in
                                Button { selected = record } label: {
                                    VStack(alignment: .leading, spacing: 11) {
                                        HStack(alignment: .top) {
                                            Text(record.name).font(.system(size: 16, weight: .bold, design: .rounded)).foregroundStyle(ink).lineLimit(2)
                                            Spacer(minLength: 8)
                                            Image(systemName: "arrow.up.right").font(.system(size: 12, weight: .bold)).foregroundStyle(violet).padding(8).background(canvas, in: Circle())
                                        }
                                        Text(record.blurb).font(.system(size: 13)).foregroundStyle(.secondary).lineLimit(3).multilineTextAlignment(.leading)
                                        HStack(spacing: 6) { Image(systemName: "globe"); Text(record.source); Spacer(); Text("VIEW SOURCE").font(.system(size: 9, weight: .heavy)).tracking(0.7); Image(systemName: "chevron.right").font(.system(size: 9, weight: .bold)) }.font(.system(size: 10, weight: .medium)).foregroundStyle(violet)
                                    }.padding(16).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 19)).overlay(RoundedRectangle(cornerRadius: 19).stroke(violet.opacity(0.07), lineWidth: 1))
                                }.buttonStyle(.plain)
                            }
                        }
                        directories
                        HStack(alignment: .top, spacing: 9) { Image(systemName: "info.circle.fill").foregroundStyle(violet); Text("Only DISBOARD and Discord.me currently provide in-app listing results. Other directories open directly in their own sites; they are not included in the results above. Listings are third-party content and are not reviewed or verified by Scout.").font(.system(size: 11)).foregroundStyle(.secondary) }.padding(14).background(.white, in: RoundedRectangle(cornerRadius: 15))
                    }.padding(.horizontal, 18).padding(.top, 14).padding(.bottom, 30)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $selected) { record in
                NavigationStack {
                    VStack(alignment: .leading, spacing: 17) {
                        Text(record.name).font(.system(size: 25, weight: .bold, design: .rounded)).foregroundStyle(ink)
                        Text(record.blurb).font(.system(size: 15)).foregroundStyle(.secondary)
                        Label("Listed on \(record.source)", systemImage: "globe").font(.system(size: 13, weight: .semibold)).foregroundStyle(violet)
                        Link(destination: record.sourceURL) { Label("Open original listing", systemImage: "arrow.up.right.square").font(.system(size: 16, weight: .bold)).frame(maxWidth: .infinity).padding(15) }.buttonStyle(.borderedProminent).tint(violet)
                        Text("The directory controls this listing. Review its description, invite, age requirements, and rules before joining. Scout does not verify safety or availability.").font(.system(size: 12)).foregroundStyle(.secondary)
                        Spacer()
                    }.padding(22).background(canvas).toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { selected = nil } } }
                }
            }
            .task { directory.search(query) }
            .onChange(of: query) { value in Task { try? await Task.sleep(nanoseconds: 450_000_000); guard value == query else { return }; directory.search(value) } }
        }
    }
    private var header: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                VStack(alignment: .leading, spacing: 4) { Text("SCOUT  /  DISCOVER").font(.system(size: 10, weight: .heavy, design: .rounded)).tracking(1.7).foregroundStyle(violet); Text("Find your people.").font(.system(size: 30, weight: .bold, design: .rounded)).foregroundStyle(ink) }
                Spacer()
                Image(systemName: "person.3.fill").font(.system(size: 18, weight: .semibold)).foregroundStyle(.white).frame(width: 48, height: 48).background(LinearGradient(colors: [violet, Color(red: 0.60, green: 0.38, blue: 0.95)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 16))
            }
            Text("A calmer way to explore public Discord communities.").font(.system(size: 13)).foregroundStyle(.secondary)
        }
    }
    private var searchBox: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").font(.system(size: 16, weight: .semibold)).foregroundStyle(violet)
            TextField("Search a topic, game, or interest", text: $query).autocorrectionDisabled().textInputAutocapitalization(.never)
            if !query.isEmpty { Button { query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary) } }
            if directory.isLoading { ProgressView().tint(violet) }
        }.padding(15).background(.white, in: RoundedRectangle(cornerRadius: 17)).overlay(RoundedRectangle(cornerRadius: 17).stroke(violet.opacity(0.1), lineWidth: 1))
    }
    private var directories: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack { VStack(alignment: .leading, spacing: 3) { Text("Explore directories").font(.system(size: 19, weight: .bold, design: .rounded)).foregroundStyle(ink); Text("Choose a source to browse directly").font(.system(size: 12)).foregroundStyle(.secondary) }; Spacer(); Text("\(DirectoryLink.all.count) SOURCES").font(.system(size: 9, weight: .heavy)).tracking(0.7).foregroundStyle(violet) }
            ForEach(DirectoryLink.all) { item in
                Link(destination: item.url) {
                    HStack(spacing: 12) {
                        Image(systemName: item.mode == "Live listings" ? "dot.radiowaves.left.and.right" : "safari").font(.system(size: 15, weight: .semibold)).foregroundStyle(violet).frame(width: 38, height: 38).background(canvas, in: RoundedRectangle(cornerRadius: 12))
                        VStack(alignment: .leading, spacing: 3) { Text(item.name).font(.system(size: 14, weight: .semibold)).foregroundStyle(ink); Text(item.mode == "Live listings" ? "Search results available above" : "Open original site · not aggregated").font(.system(size: 10)).foregroundStyle(.secondary) }
                        Spacer(); Image(systemName: "arrow.up.right").font(.system(size: 11, weight: .bold)).foregroundStyle(violet)
                    }.padding(11).background(.white, in: RoundedRectangle(cornerRadius: 15))
                }
            }
        }
    }
}
