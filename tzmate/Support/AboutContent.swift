import Foundation

enum AboutContent {
    static let title = "tzmate"

    static var message: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
        return """
        Version \(version)

        A lightweight menu bar app to check your local time across curated timezones.

        Copyright © 2026. All rights reserved.
        """
    }
}
