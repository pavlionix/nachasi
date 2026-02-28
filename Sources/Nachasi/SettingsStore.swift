import Foundation

final class SettingsStore: ObservableObject {
    @Published var lineWidth: Double  { didSet { ud.set(lineWidth,  forKey: "lineWidth") } }
    @Published var arcOpacity: Double { didSet { ud.set(arcOpacity, forKey: "arcOpacity") } }
    @Published var colorKey: String   { didSet { ud.set(colorKey,   forKey: "colorKey") } }

    private let ud = UserDefaults.standard

    init() {
        lineWidth  = ud.object(forKey: "lineWidth")  as? Double ?? 1.5
        arcOpacity = ud.object(forKey: "arcOpacity") as? Double ?? 1.0
        colorKey   = ud.string(forKey: "colorKey")            ?? "auto"
    }
}
