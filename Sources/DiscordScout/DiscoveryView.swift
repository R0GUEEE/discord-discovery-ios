import SwiftUI

private enum ScoutStyle {
    static let ink = Color(red: 0.10, green: 0.12, blue: 0.19)
    static let violet = Color(red: 0.39, green: 0.30, blue: 0.91)
    static let canvas = Color(red: 0.955, green: 0.955, blue: 0.975)
}

private struct DirectoryLink: Identifiable {
    let name: String; let url: URL; let integrated: Bool
    var id: String { name }
    static let all: [DirectoryLink] = [
        .init(name: "DISBOARD", url: URL(string: "https://disboard.org/en/search")!, integrated: true),
        .init(name: "Discord.me", url: URL(string: "https://discord.me/explore")!, integrated: true),
        .init(name: "DiscordServers.com", url: URL(string: "https://discordservers.com/")!, integrated: false),
        .init(name: "CommunityOne", url: URL(string: "https://communityone.io/servers/")!, integrated: false),
        .init(name: "Discadia", url: URL(string: "https://discadia.com/")!, integrated: false),
        .init(name: "The Hive Index", url: URL(string: "https://thehiveindex.com/platforms/discord/")!, integrated: false),
        .init(name: "Top.gg", url: URL(string: "https://top.gg/discord/servers")!, integrated: false)
    ]
}

/// Discovery-only presentation: query collection, local facet/sort, and source-attributed listing detail.
struct DiscoveryView: View {
    @StateObject private var directory = MultiSourceDirectory()
    @State private var query = ""
    @State private var selectedSource = "All sources"
    @State private var selectedTag = "All topics"
    @State private var sort: ListingSort = .relevance
    @State private var selected: ListingRecord?
    @State private var showSources = false

    private var topics: [String] {
        let values = Set(directory.records.flatMap { record in
            record.name.split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init) +
            (record.description ?? "").split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
        }.filter { $0.count >= 3 }.map { $0.capitalized })
        return ["All topics"] + values.sorted().prefix(12)
    }
    private var visible: [ListingRecord] {
        DiscoveryFiltering.apply(directory.records, source: selectedSource, topic: selectedTag, sort: sort)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ScoutStyle.canvas.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        masthead
                        searchField
                        if query.isEmpty { quickTopics }
                        resultsHeading
                        filters
                        statusContent
                        LazyVStack(spacing: 13) {
                            ForEach(visible) { record in
                                Button { selected = record } label: { ListingCard(record: record) }
                                    .buttonStyle(.plain).accessibilityLabel("\(record.name), listed on \(record.source). Open listing details")
                            }
                        }
                        sourceSection
                        attribution
                    }.padding(.horizontal, 18).padding(.top, 16).padding(.bottom, 36)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $selected) { record in ListingDetail(record: record) }
            .sheet(isPresented: $showSources) { SourcePicker(selectedSource: $selectedSource) }
            .task { directory.search(query) }
            .onChange(of: query) { value in
                Task { try? await Task.sleep(nanoseconds: 450_000_000); guard value == query else { return }; directory.search(value) }
            }
        }
    }

    private var masthead: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Label("SCOUT  ·  PUBLIC COMMUNITIES", systemImage: "sparkle.magnifyingglass")
                        .font(.system(size: 10, weight: .heavy, design: .rounded)).tracking(1).foregroundStyle(ScoutStyle.violet)
                    Text("Find your people.").font(.system(size: 31, weight: .bold, design: .rounded)).foregroundStyle(ScoutStyle.ink).minimumScaleFactor(0.8).lineLimit(1)
                }
                Spacer(minLength: 8)
                Image(systemName: "person.3.sequence.fill").font(.system(size: 20, weight: .semibold)).foregroundStyle(.white)
                    .frame(width: 50, height: 50).background(LinearGradient(colors: [ScoutStyle.violet, .purple], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 17))
                    .accessibilityHidden(true)
            }
            Text("Search independent directories for a community that feels like yours.")
                .font(.subheadline).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
    }
    private var searchField: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass").font(.system(size: 17, weight: .semibold)).foregroundStyle(ScoutStyle.violet)
            TextField("Game, interest, or community…", text: $query).autocorrectionDisabled().textInputAutocapitalization(.never)
                .submitLabel(.search).accessibilityLabel("Search public Discord listings")
            if !query.isEmpty { Button { query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary) }.accessibilityLabel("Clear search") }
            if directory.isLoading { ProgressView().tint(ScoutStyle.violet).accessibilityLabel("Searching directories") }
        }.padding(16).background(.white, in: RoundedRectangle(cornerRadius: 18)).overlay(RoundedRectangle(cornerRadius: 18).stroke(ScoutStyle.violet.opacity(0.13), lineWidth: 1)).shadow(color: .black.opacity(0.035), radius: 12, y: 5)
    }
    private var quickTopics: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("POPULAR STARTING POINTS").font(.system(size: 10, weight: .heavy)).tracking(1).foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(["Gaming", "Anime", "Music", "Art", "Technology", "Study"], id: \.self) { topic in
                        Button { query = topic } label: { Label(topic, systemImage: "number").font(.caption.weight(.semibold)).padding(.horizontal, 12).padding(.vertical, 9).background(.white, in: Capsule()) }
                            .buttonStyle(.plain).foregroundStyle(ScoutStyle.ink)
                    }
                }
            }
        }
    }
    private var resultsHeading: some View {
        HStack(alignment: .lastTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text(query.isEmpty ? "Explore servers" : "Search results").font(.system(size: 23, weight: .bold, design: .rounded)).foregroundStyle(ScoutStyle.ink)
                Text(query.isEmpty ? "Public listings · live from two directories" : "Searching DISBOARD and Discord.me") .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(visible.count) FOUND").font(.system(size: 10, weight: .heavy)).tracking(0.6).foregroundStyle(ScoutStyle.violet)
        }
    }
    private var filters: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 9) {
                Menu {
                    Button("All sources") { selectedSource = "All sources" }
                    ForEach(DirectorySource.all, id: \.id) { source in Button(source.name) { selectedSource = source.name } }
                } label: { filterLabel(selectedSource == "All sources" ? "Source" : selectedSource, icon: "globe") }
                Menu {
                    Button("Relevance") { sort = .relevance }
                    Button("Name A–Z") { sort = .name }
                } label: { filterLabel(sort == .relevance ? "Relevance" : "Name A–Z", icon: "arrow.up.arrow.down") }
                Spacer(minLength: 0)
                Button { showSources = true } label: { Image(systemName: "square.grid.2x2").font(.system(size: 14, weight: .semibold)).foregroundStyle(ScoutStyle.violet).frame(width: 39, height: 39).background(.white, in: RoundedRectangle(cornerRadius: 12)) }
                    .accessibilityLabel("Choose a directory source")
            }
            if topics.count > 1 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(topics, id: \.self) { topic in
                            Button { selectedTag = topic } label: { Text(topic).font(.caption.weight(.medium)).padding(.horizontal, 12).padding(.vertical, 8).foregroundStyle(selectedTag == topic ? .white : ScoutStyle.ink).background(selectedTag == topic ? ScoutStyle.violet : .white, in: Capsule()) }
                                .buttonStyle(.plain).accessibilityAddTraits(selectedTag == topic ? .isSelected : [])
                        }
                    }
                }
            }
        }
    }
    private func filterLabel(_ text: String, icon: String) -> some View {
        Label(text, systemImage: icon).font(.caption.weight(.semibold)).foregroundStyle(ScoutStyle.ink).padding(.horizontal, 12).frame(height: 39).background(.white, in: RoundedRectangle(cornerRadius: 12))
    }
    @ViewBuilder private var statusContent: some View {
        if directory.isLoading && directory.records.isEmpty {
            HStack(spacing: 12) { ProgressView().tint(ScoutStyle.violet); VStack(alignment: .leading, spacing: 3) { Text("Searching public directories").font(.subheadline.weight(.semibold)); Text("Fetching available listings…").font(.caption).foregroundStyle(.secondary) } }
                .padding(17).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 17)).accessibilityElement(children: .combine)
        }
        if !directory.failures.isEmpty {
            VStack(alignment: .leading, spacing: 7) {
                Label("Some sources didn’t respond", systemImage: "wifi.exclamationmark").font(.subheadline.weight(.semibold)).foregroundStyle(ScoutStyle.ink)
                ForEach(directory.failures, id: \.self) { Text($0).font(.caption).foregroundStyle(.secondary) }
                Button("Retry search") { directory.search(query) }.font(.caption.weight(.semibold)).foregroundStyle(ScoutStyle.violet)
            }.padding(15).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 16))
        }
        if visible.isEmpty && !directory.isLoading {
            VStack(spacing: 11) {
                Image(systemName: directory.failures.isEmpty ? "sparkle.magnifyingglass" : "wifi.slash").font(.system(size: 27)).foregroundStyle(ScoutStyle.violet)
                Text(directory.failures.isEmpty ? "No matching listings" : "Listings unavailable right now").font(.headline).foregroundStyle(ScoutStyle.ink)
                Text(directory.failures.isEmpty ? "Try a broader term, remove a filter, or browse a directory directly." : "Check your connection and try again, or open a directory below.").font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                if selectedTag != "All topics" || selectedSource != "All sources" { Button("Reset filters") { selectedTag = "All topics"; selectedSource = "All sources" }.font(.subheadline.weight(.semibold)).foregroundStyle(ScoutStyle.violet) }
            }.frame(maxWidth: .infinity).padding(23).background(.white, in: RoundedRectangle(cornerRadius: 18))
        }
    }
    private var sourceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack { VStack(alignment: .leading, spacing: 4) { Text("Browse directories").font(.title3.bold()).foregroundStyle(ScoutStyle.ink); Text("Live sources and direct-to-site options").font(.caption).foregroundStyle(.secondary) }; Spacer(); Text("7 SOURCES").font(.system(size: 9, weight: .heavy)).tracking(0.8).foregroundStyle(ScoutStyle.violet) }
            ForEach(DirectoryLink.all) { item in
                Link(destination: item.url) {
                    HStack(spacing: 13) {
                        Image(systemName: item.integrated ? "dot.radiowaves.left.and.right" : "safari").font(.system(size: 15, weight: .semibold)).foregroundStyle(ScoutStyle.violet).frame(width: 40, height: 40).background(ScoutStyle.canvas, in: RoundedRectangle(cornerRadius: 13)).accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 3) { Text(item.name).font(.subheadline.weight(.semibold)).foregroundStyle(ScoutStyle.ink); Text(item.integrated ? "Live results shown above" : "Opens directory website · not aggregated").font(.caption2).foregroundStyle(.secondary) }
                        Spacer(); Image(systemName: "arrow.up.right").font(.caption.weight(.bold)).foregroundStyle(ScoutStyle.violet)
                    }.padding(12).background(.white, in: RoundedRectangle(cornerRadius: 16))
                }.accessibilityLabel("Open \(item.name), \(item.integrated ? "live source" : "external directory")")
            }
        }
    }
    private var attribution: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle.fill").foregroundStyle(ScoutStyle.violet)
            Text("Only DISBOARD and Discord.me currently provide in-app listings. Other links open their own websites and are not aggregated here. Listings and descriptions come from third parties; Scout does not verify availability or safety. Review the original listing and community rules before joining.")
                .font(.caption2).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }.padding(15).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 16))
    }
}

private enum ListingSort { case relevance, name }

private struct ListingCard: View {
    let record: ListingRecord
    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(alignment: .top, spacing: 10) {
                ZStack { RoundedRectangle(cornerRadius: 13).fill(LinearGradient(colors: [ScoutStyle.violet.opacity(0.18), .purple.opacity(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing)); Image(systemName: "person.3.fill").font(.system(size: 17)).foregroundStyle(ScoutStyle.violet) }.frame(width: 47, height: 47).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) { Text(record.name).font(.system(size: 16, weight: .bold, design: .rounded)).foregroundStyle(ScoutStyle.ink).lineLimit(2).multilineTextAlignment(.leading); Text("PUBLIC COMMUNITY").font(.system(size: 9, weight: .heavy)).tracking(0.7).foregroundStyle(.secondary) }
                Spacer(minLength: 3)
                Image(systemName: "arrow.up.right").font(.caption.weight(.bold)).foregroundStyle(ScoutStyle.violet).padding(9).background(ScoutStyle.canvas, in: Circle()).accessibilityHidden(true)
            }
            Text(record.blurb).font(.subheadline).foregroundStyle(.secondary).lineLimit(3).multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 7) { Image(systemName: "globe"); Text(record.source); Spacer(); Text("ORIGINAL LISTING").font(.system(size: 9, weight: .heavy)).tracking(0.6); Image(systemName: "chevron.right").font(.system(size: 9, weight: .bold)) }.font(.caption.weight(.medium)).foregroundStyle(ScoutStyle.violet)
        }.padding(16).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 20)).overlay(RoundedRectangle(cornerRadius: 20).stroke(ScoutStyle.violet.opacity(0.08), lineWidth: 1)).shadow(color: .black.opacity(0.035), radius: 10, y: 4)
    }
}

private struct ListingDetail: View {
    let record: ListingRecord
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 19) {
                    Image(systemName: "person.3.fill").font(.system(size: 32)).foregroundStyle(ScoutStyle.violet).frame(width: 70, height: 70).background(.white, in: RoundedRectangle(cornerRadius: 22)).accessibilityHidden(true)
                    Text(record.name).font(.system(size: 28, weight: .bold, design: .rounded)).foregroundStyle(ScoutStyle.ink).fixedSize(horizontal: false, vertical: true)
                    Text(record.blurb).font(.body).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    Label("Listed on \(record.source)", systemImage: "globe").font(.subheadline.weight(.semibold)).foregroundStyle(ScoutStyle.violet)
                    Link(destination: record.sourceURL) { Label("Open original listing", systemImage: "arrow.up.right.square").font(.headline).frame(maxWidth: .infinity).padding(16) }.buttonStyle(.borderedProminent).tint(ScoutStyle.violet)
                    Label("Listing details are provided by the directory. Review its rules, invite, age requirements, and policies before joining.", systemImage: "info.circle").font(.footnote).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }.padding(22)
            }.background(ScoutStyle.canvas).navigationTitle("Server details").navigationBarTitleDisplayMode(.inline).toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } }
        }
    }
}

private struct SourcePicker: View {
    @Binding var selectedSource: String
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            List {
                Section("In-app search") {
                    ForEach(DirectoryLink.all.filter(\.integrated)) { item in
                        Button { selectedSource = item.name; dismiss() } label: { HStack { Label(item.name, systemImage: "dot.radiowaves.left.and.right"); Spacer(); if selectedSource == item.name { Image(systemName: "checkmark.circle.fill").foregroundStyle(ScoutStyle.violet) } } }.tint(ScoutStyle.ink)
                    }
                    Button { selectedSource = "All sources"; dismiss() } label: { HStack { Text("All live sources"); Spacer(); if selectedSource == "All sources" { Image(systemName: "checkmark.circle.fill").foregroundStyle(ScoutStyle.violet) } } }.tint(ScoutStyle.ink)
                }
                Section("Open externally (not aggregated)") {
                    ForEach(DirectoryLink.all.filter { !$0.integrated }) { item in Link(destination: item.url) { Label(item.name, systemImage: "arrow.up.right.square") } }
                }
            }.navigationTitle("Directory sources").navigationBarTitleDisplayMode(.inline).toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } }
        }
    }
}
