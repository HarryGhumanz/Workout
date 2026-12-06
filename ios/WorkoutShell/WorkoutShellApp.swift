import SwiftUI

/// A thin native shell around the Workout web app.
///
/// Why it exists: a web page cannot read HealthKit. This app opens the
/// live site full screen (portrait only), reads Health data on the
/// phone, and hands it straight to the page. Nothing is uploaded: the
/// data goes from HealthKit to the page in memory and nowhere else.
@main
struct WorkoutShellApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var bridge = HealthBridge()

    var body: some Scene {
        WindowGroup {
            ShellWebView(bridge: bridge)
                .ignoresSafeArea()
                .background(Color(red: 5 / 255, green: 11 / 255, blue: 22 / 255))
                .preferredColorScheme(.dark)
                .statusBarHidden(false)
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active: bridge.appBecameActive()
            case .background: bridge.appWentToBackground()
            default: break
            }
        }
    }
}
