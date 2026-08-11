import SwiftUI
import SwiftData

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var searchVM = SearchViewModel()
    @StateObject private var galleryVM = GalleryViewModel()
    @StateObject private var groupVM = GroupViewModel()
    @StateObject private var collectionVM = CollectionViewModel()
    @StateObject private var settingsVM = SettingsViewModel()

    @Environment(\.modelContext) private var modelContext

    var body: some View {
        VStack(spacing: 0) {
            // Top tab bar
            tabBar

            Divider()

            // Content area
            Group {
                switch appState.selectedTab {
                case .movie:
                    HomeView(searchType: .movie)
                        .environmentObject(searchVM)
                        .environmentObject(galleryVM)
                        .environmentObject(appState)
                case .bilibili:
                    HomeView(searchType: .bilibili)
                        .environmentObject(searchVM)
                        .environmentObject(galleryVM)
                        .environmentObject(appState)
                case .groups:
                    GroupListView()
                        .environmentObject(groupVM)
                case .collection:
                    CollectionView()
                        .environmentObject(collectionVM)
                }
            }

            // Settings button in bottom bar
            Divider()
            bottomBar
        }
        .frame(minWidth: 900, minHeight: 600)
    }

    // MARK: - Tab Bar

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                tabButton(tab)
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.regularMaterial)
    }

    private func tabButton(_ tab: AppTab) -> some View {
        Button {
            appState.selectedTab = tab
            if tab == .groups { groupVM.loadGroups(context: modelContext) }
            if tab == .collection { collectionVM.loadCollection(context: modelContext) }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: tab.icon)
                Text(tab.rawValue)
            }
            .font(.system(size: 14, weight: appState.selectedTab == tab ? .semibold : .regular))
            .foregroundColor(appState.selectedTab == tab ? .accentColor : .secondary)
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .background {
                if appState.selectedTab == tab {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.accentColor.opacity(0.1))
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Bottom Bar

    private var bottomBar: some View {
        HStack {
            Text("FrameWall")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.secondary)
            Spacer()
            Button {
                showSettings()
            } label: {
                Image(systemName: "gear")
                    .font(.system(size: 14))
            }
            .buttonStyle(.plain)
            .help("设置")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .background(.regularMaterial)
    }

    private func showSettings() {
        // Open settings as sheet
        if let window = NSApp.keyWindow {
            let settingsView = SettingsView()
                .environmentObject(settingsVM)
            let hostingController = NSHostingController(rootView: settingsView)
            let panel = NSPanel(
                contentRect: NSRect(x: 0, y: 0, width: 400, height: 350),
                styleMask: [.titled, .closable, .modalPanel],
                backing: .buffered,
                defer: false
            )
            panel.title = "设置"
            panel.contentViewController = hostingController
            panel.makeKeyAndOrderFront(nil)
            panel.center()
        }
    }
}
