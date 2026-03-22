import SwiftUI

@main
struct tzmateApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Settings {
            SettingsView()
                .environmentObject(appDelegate.timezoneViewModel)
        }
    }
}
