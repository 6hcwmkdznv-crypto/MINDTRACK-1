import SwiftUI
import Combine

final class AppPreferences: ObservableObject {
    private let defaults = UserDefaults.standard

    @Published var theme: AppTheme {
        didSet { defaults.set(theme.rawValue, forKey: "mindtrack.theme") }
    }
    @Published private(set) var accentName: String {
        didSet { defaults.set(accentName, forKey: "mindtrack.accent") }
    }
    @Published var showPrivacyBanner: Bool {
        didSet { defaults.set(showPrivacyBanner, forKey: "mindtrack.privacyBanner") }
    }
    @Published var selectedTab: AppTab = .home

    init() {
        theme = AppTheme(rawValue: defaults.string(forKey: "mindtrack.theme") ?? "system") ?? .system
        accentName = defaults.string(forKey: "mindtrack.accent") ?? "lavender"
        showPrivacyBanner = defaults.object(forKey: "mindtrack.privacyBanner") as? Bool ?? true
    }

    var colorScheme: ColorScheme? { theme.scheme }
    var accentColor: Color {
        switch accentName {
        case "blue": AppColors.blue
        case "sage": AppColors.sage
        case "peach": AppColors.peach
        case "plum": Color(red: 0.76, green: 0.61, blue: 0.76)
        default: AppColors.lavender
        }
    }

    func setAccent(_ name: String) { accentName = name }
}
