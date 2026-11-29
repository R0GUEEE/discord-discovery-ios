import SwiftUI

private let ink = Color(red: 0.09, green: 0.10, blue: 0.16)
private let violet = Color(red: 0.48, green: 0.38, blue: 0.98)

struct DiscoveryView: View {
    @StateObject private var directory = MultiSourceDirectory()
    @State private var query = ""
    @State private var selectedSource = "All sources"
    @State private var selected: ListingRecord?
    private var sourceNames: [String] { ["All sources"] + DirectorySource.all.map(\.name) }
    private var visible: [ListingRecord] { directory.records.filter { selectedSource == "All sources" || $0.source == selectedSource } }
    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.965, green: 0.96, blue: 0.99).ignoresSafeArea()
                VStack(spacing: 0) {
                    header
                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Public server listings").font(.system(size: 21, weight: .bold, design: .rounded)).foregroundStyle(ink)
                                    Text("Browse public pages from independent directories.").font(.system(size: 12)).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Menu {
                                    ForEach(sourceNames, id: \.self) { source in Button(source) { selectedSource = source } }
                                } label: { Label(selectedSource, systemImage: "line.3.horizontal.decrease").font(.system(size: 12, weight: .semibold)).foregroundStyle(violet).padding(10).background(.white, in: Capsule()) }
                            }
                            HStack(spacing: 8) { Image(systemName: "info.circle").foregroundStyle(violet); Text("Listings and descriptions are shown as provided by each site. Scout does not join servers or endorse listings.").font(.system(size: 11)).foregroundStyle(.secondary) }.padding(12).background(.white, in: RoundedRectangle(cornerRadius: 13))
                            if directory.isLoading && visible.isEmpty { ProgressView("Loading public directories…").frame(maxWidth: .infinity).padding(24) }
                            if !directory.failures.isEmpty {
                                VStack(alignment: .leading, spacing: 5) {
                                    Label("Some sources could not load", systemImage: "exclamationmark.triangle.fill").font(.system(size: 13, weight: .bold)).foregroundStyle(violet)
                                    ForEach(directory.failures, id: \.self) { Text($0).font(.system(size: 11)).foregroundStyle(.secondary) }
                                }.padding(14).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 14))
                            }
                            if visible.isEmpty && !directory.isLoading && directory.failures.isEmpty { Text("No public listings found for this search.").font(.system(size: 14)).foregroundStyle(.secondary).frame(maxWidth: .infinity).padding(30) }
                            LazyVStack(spacing: 11) {
                                ForEach(visible) { record in
                                    Button { selected = record } label: {
                                        VStack(alignment: .leading, spacing: 9) {
                                            HStack(alignment: .firstTextBaseline) { Text(record.name).font(.system(size: 16, weight: .bold, design: .rounded)).foregroundStyle(ink).lineLimit(2); Spacer(minLength: 6); Image(systemName: "arrow.up.right").font(.system(size: 12, weight: .bold)).foregroundStyle(violet) }
                                            Text(record.blurb).font(.system(size: 12)).foregroundStyle(.secondary).lineLimit(3).multilineTextAlignment(.leading)
                                            HStack { Label(record.source, systemImage: "globe"); Spacer(); Text("ORIGINAL LISTING ›").fontWeight(.heavy).tracking(0.5).foregroundStyle(violet) }.font(.system(size: 10)).foregroundStyle(.secondary)
                                        }.padding(15).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 17)).overlay(RoundedRectangle(cornerRadius: 17).stroke(violet.opacity(0.08), lineWidth: 1))
                                    }.buttonStyle(.plain)
                                }
                            }
                            Text("Coverage is limited to the sources listed above. Results are current page snapshots, may be incomplete, and are not independently reviewed.").font(.system(size: 10)).foregroundStyle(.secondary).padding(.top, 4)
                        }.padding(18)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $selected) { record in
                NavigationStack {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(record.name).font(.system(size: 24, weight: .bold, design: .rounded)).foregroundStyle(ink)
                        Text(record.blurb).font(.system(size: 15)).foregroundStyle(.secondary)
                        Label("Listed on \(record.source)", systemImage: "globe").font(.system(size: 13, weight: .semibold)).foregroundStyle(violet)
                        Link(destination: record.sourceURL) { Label("Open original listing", systemImage: "arrow.up.right.square").font(.system(size: 16, weight: .bold)).frame(maxWidth: .infinity).padding(15) }.buttonStyle(.borderedProminent).tint(violet)
                        Text("The source site controls this listing and its invite. Review its details and server rules before joining. Discord Scout is independent and does not verify safety or availability.").font(.system(size: 12)).foregroundStyle(.secondary)
                        Spacer()
                    }.padding(22).background(Color(red: 0.965, green: 0.96, blue: 0.99)).toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { selected = nil } } }
                }
            }
            .task { directory.search(query) }
            .onChange(of: query) { value in Task { try? await Task.sleep(nanoseconds: 450_000_000); guard value == query else { return }; directory.search(value) } }
        }
    }
    private var header: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack { VStack(alignment: .leading, spacing: 3) { Text("SCOUT · SERVER BROWSER").font(.system(size: 11, weight: .heavy, design: .rounded)).tracking(1.6).foregroundStyle(violet); Text("Explore communities").font(.system(size: 27, weight: .bold, design: .rounded)).foregroundStyle(ink) }; Spacer(); Image(systemName: "safari.fill").font(.system(size: 19, weight: .semibold)).foregroundStyle(violet).frame(width: 44, height: 44).background(.white, in: Circle()) }
            HStack(spacing: 10) { Image(systemName: "magnifyingglass").foregroundStyle(violet); TextField("Search by topic or tag (e.g. gaming)", text: $query).autocorrectionDisabled().textInputAutocapitalization(.never); if !query.isEmpty { Button { query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary) } } }.padding(14).background(.white, in: RoundedRectangle(cornerRadius: 15))
            HStack { Text("\(visible.count) listings").font(.system(size: 12, weight: .semibold)).foregroundStyle(.secondary); Spacer(); Button { directory.search(query) } label: { Label("Refresh", systemImage: "arrow.clockwise").font(.system(size: 12, weight: .semibold)).foregroundStyle(violet) } }
        }.padding(.horizontal, 18).padding(.top, 10).padding(.bottom, 12)
    }
}
