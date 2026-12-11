import SwiftUI
import AppKit

/// Inert verification hook: only active when `HARBOR_SNAPSHOT_DIR` is set in the environment.
/// Sizes the main window to 1280x800 and 1440x900 in light and dark appearances, waits for the first
/// live refresh, captures the window's content view as PNGs, and exits cleanly.
private struct SnapshotHookModifier: ViewModifier {
    let store: Store
    @ViewState<Bool> private var started = false

    func body(content: Content) -> some View {
        content.task {
            guard !started,
                  let dir = ProcessInfo.processInfo.environment["HARBOR_SNAPSHOT_DIR"],
                  !dir.isEmpty else { return }
            started = true
            await runSnapshots(directory: dir)
        }
    }

    @MainActor
    private func runSnapshots(directory: String) async {
        // Wait for the first live refresh to populate real Apple Container data.
        for _ in 0..<100 {
            if store.initialRefreshCompleted { break }
            try? await Task.sleep(for: .milliseconds(100))
        }
        try? await Task.sleep(for: .milliseconds(500))

        guard let window = NSApp.windows.first(where: { $0.isVisible && $0.contentView != nil })
                ?? NSApp.mainWindow
                ?? NSApp.windows.first else {
            NSApp.terminate(nil)
            return
        }

        let dirURL = URL(fileURLWithPath: directory, isDirectory: true)
        try? FileManager.default.createDirectory(at: dirURL, withIntermediateDirectories: true)

        let specs: [(width: CGFloat, height: CGFloat, appearance: NSAppearance.Name, file: String)] = [
            (1280, 800, .aqua, "switchboard-1280x800-light.png"),
            (1280, 800, .darkAqua, "switchboard-1280x800-dark.png"),
            (1440, 900, .aqua, "switchboard-1440x900-light.png"),
            (1440, 900, .darkAqua, "switchboard-1440x900-dark.png")
        ]

        for spec in specs {
            let appearance = NSAppearance(named: spec.appearance)
            NSApp.appearance = appearance
            window.appearance = appearance
            window.setContentSize(NSSize(width: spec.width, height: spec.height))
            window.center()
            window.makeKeyAndOrderFront(nil)

            // Allow SwiftUI layout, color scheme resolution, and TextKit 2 log rendering to settle.
            try? await Task.sleep(for: .milliseconds(450))
            if let contentView = window.contentView {
                contentView.layoutSubtreeIfNeeded()
                window.displayIfNeeded()
                try? await Task.sleep(for: .milliseconds(150))

                let bounds = contentView.bounds
                if let rep = contentView.bitmapImageRepForCachingDisplay(in: bounds) {
                    contentView.cacheDisplay(in: bounds, to: rep)
                    if let png = rep.representation(using: .png, properties: [:]) {
                        try? png.write(to: dirURL.appendingPathComponent(spec.file))
                    }
                }
            }
        }

        NSApp.terminate(nil)
    }
}

extension View {
    func snapshotHook(store: Store) -> some View {
        modifier(SnapshotHookModifier(store: store))
    }
}
