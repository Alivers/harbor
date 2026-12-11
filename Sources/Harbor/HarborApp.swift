import SwiftUI
import AppKit
import HarborCore

// Explicit alias selects the property-wrapper type on SDKs that also export a State macro.
typealias ViewState<Value> = SwiftUI.State<Value>

@main struct HarborApp: App {
    @ViewState<Store> private var store = Store()
    @AppStorage(Preference.menuBarExtra) private var showMenuBarExtra = true

    var body: some Scene {
        Window("Harbor", id: "main") {
            RootView()
                .environment(store)
                .frame(minWidth: 1120, minHeight: 700)
                .tint(.sbAccent)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1440, height: 900)
        .commands { HarborCommands(store: store) }

        MenuBarExtra(isInserted: $showMenuBarExtra) {
            MenuBarContent().environment(store)
        } label: {
            Label("Harbor", systemImage: "shippingbox.fill")
        }
    }
}

struct HarborCommands: Commands {
    @Environment(\.openWindow) private var openWindow
    let store: Store

    var body: some Commands {
        CommandGroup(replacing: .appSettings) {
            Button("Settings…") {
                openWindow(id: "main")
                NSApplication.shared.activate()
                store.present(.settings)
            }
            .keyboardShortcut(",")
        }
        CommandGroup(replacing: .newItem) {
            Button("New Container / Image") { store.openCreate(mode: .run) }.keyboardShortcut("n")
            Button("Run Container (Advanced)…") { store.present(.run(RunOptions())) }.keyboardShortcut("n", modifiers: [.command, .shift])
            Button("Pull Image") { store.openCreate(mode: .pull) }.keyboardShortcut("p", modifiers: [.command, .shift])
            Button("Build Image") { store.openCreate(mode: .build) }.keyboardShortcut("b", modifiers: [.command, .shift])
            Divider()
            Button("Load Image Archive…") { store.loadImages() }.keyboardShortcut("o")
        }
        CommandGroup(after: .toolbar) {
            Button("Find or Run Command") { store.focusCommandBar() }.keyboardShortcut("k")
            Button("Copy Context JSON") {
                if case .container(let id) = store.activeTarget {
                    store.copyAgentContext(for: id)
                } else {
                    store.copyAgentContext(for: nil)
                }
            }
            .keyboardShortcut("c", modifiers: [.command, .shift])
            Divider()
            Button("Refresh") { Task { await store.refresh(slowScope: .all) } }.keyboardShortcut("r")
        }
        CommandMenu("Switchboard") {
            Button("Toggle Column 01 · Networks & Containers") { store.toggleColumn(1) }.keyboardShortcut("1")
            Button("Toggle Column 02 · Clusters & VMs") { store.toggleColumn(2) }.keyboardShortcut("2")
            Button("Toggle Column 03 · Volumes & Images") { store.toggleColumn(3) }.keyboardShortcut("3")
            Divider()
            Button("Changes Since Last Visit") { store.openUtility(.changes) }.keyboardShortcut("4")
            Button("Disk Usage & Cleanup") { store.openUtility(.disk) }.keyboardShortcut("5")
            Divider()
            Button("Host Runtime Fabric") { store.hostPopoverOpen.toggle() }.keyboardShortcut("e", modifiers: [.command, .shift])
            Button("Engine & DNS Defaults…") { store.present(.engine) }
            Button("All \(NativeOperation.all.count) Native Commands…") { store.present(.catalog) }.keyboardShortcut("l")
        }
    }
}
