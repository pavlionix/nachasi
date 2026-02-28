import SwiftUI
import ServiceManagement
import NachasiCore

// MARK: - Root

struct PopoverView: View {
    @EnvironmentObject var state: YearProgressState
    @EnvironmentObject var settings: SettingsStore
    @State private var showPrefs = false

    var body: some View {
        Group {
            if showPrefs {
                PreferencesView(showPrefs: $showPrefs)
                    .environmentObject(settings)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal:   .move(edge: .trailing).combined(with: .opacity)
                    ))
            } else {
                MainView(showPrefs: $showPrefs)
                    .environmentObject(state)
                    .environmentObject(settings)
                    .transition(.asymmetric(
                        insertion: .move(edge: .leading).combined(with: .opacity),
                        removal:   .move(edge: .leading).combined(with: .opacity)
                    ))
            }
        }
        .frame(width: 260)
        .animation(.easeInOut(duration: 0.2), value: showPrefs)
    }
}

// MARK: - Main page

struct MainView: View {
    @EnvironmentObject var state: YearProgressState
    @EnvironmentObject var settings: SettingsStore
    @Binding var showPrefs: Bool

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            progressSection
            Divider()
            statsSection
            Divider()
            actionsSection
        }
    }

    // MARK: Header

    private var header: some View {
        HStack {
            Text("Nachasi")
                .font(.system(size: 13, weight: .semibold))
            Spacer()
            Text(String(state.currentYear))
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
    }

    // MARK: Progress

    private var progressSection: some View {
        VStack(spacing: 10) {
            Text(state.percentageString)
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .monospacedDigit()
                .frame(maxWidth: .infinity, alignment: .leading)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.primary.opacity(0.07))
                    RoundedRectangle(cornerRadius: 3)
                        .fill(arcColor)
                        .frame(width: max(6, geo.size.width * state.percentage / 100))
                }
            }
            .frame(height: 6)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private var arcColor: Color {
        switch settings.colorKey {
        case "blue":   return .blue
        case "green":  return .green
        case "orange": return .orange
        case "purple": return .purple
        case "red":    return .red
        default:       return .accentColor
        }
    }

    // MARK: Stats

    private var statsSection: some View {
        VStack(spacing: 0) {
            statRow(icon: "calendar", label: "Days elapsed",   value: "\(state.daysElapsed)")
            Divider().padding(.leading, 44)
            statRow(icon: "hourglass", label: "Days remaining", value: "\(state.daysRemaining)")
        }
    }

    private func statRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .frame(width: 20)
                .foregroundStyle(.secondary)
            Text(label)
                .font(.system(size: 13))
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .medium))
                .monospacedDigit()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
    }

    // MARK: Actions

    private var actionsSection: some View {
        VStack(spacing: 0) {
            ActionRow(icon: "gearshape", label: "Preferences") { showPrefs = true }
            Divider().padding(.leading, 44)
            ActionRow(icon: "power", label: "Quit") { NSApplication.shared.terminate(nil) }
                .keyboardShortcut("q", modifiers: .command)
        }
    }
}

// MARK: - Preferences page

struct PreferencesView: View {
    @EnvironmentObject var settings: SettingsStore
    @Binding var showPrefs: Bool

    private let colorKeys = ["auto", "blue", "green", "orange", "purple", "red"]
    private let colorValues: [String: Color] = [
        "blue": .blue, "green": .green, "orange": .orange, "purple": .purple, "red": .red,
    ]

    var body: some View {
        VStack(spacing: 0) {
            prefHeader
            Divider()
            arcSection
            Divider()
            colorSection
            Divider()
            systemSection
        }
    }

    // MARK: Header

    private var prefHeader: some View {
        ZStack {
            HStack {
                Button { withAnimation { showPrefs = false } } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 12, weight: .medium))
                        Text("Back")
                            .font(.system(size: 13))
                    }
                    .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                Spacer()
            }
            Text("Preferences")
                .font(.system(size: 13, weight: .semibold))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
    }

    // MARK: Arc appearance

    private var arcSection: some View {
        VStack(spacing: 0) {
            sectionLabel("ARC APPEARANCE")
            VStack(spacing: 12) {
                sliderRow(
                    label: "Thickness",
                    displayValue: String(format: "%.1f", settings.lineWidth),
                    value: $settings.lineWidth, in: 1...4, step: 0.5
                )
                sliderRow(
                    label: "Opacity",
                    displayValue: String(format: "%.0f%%", settings.arcOpacity * 100),
                    value: $settings.arcOpacity, in: 0.2...1.0
                )
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 14)
        }
    }

    // MARK: Color

    private var colorSection: some View {
        VStack(spacing: 0) {
            sectionLabel("COLOR")
            HStack(spacing: 8) {
                ForEach(colorKeys, id: \.self) { key in
                    Button { settings.colorKey = key } label: {
                        ZStack {
                            Circle()
                                .fill(swatch(for: key))
                                .frame(width: 24, height: 24)
                            if settings.colorKey == key {
                                Circle()
                                    .strokeBorder(Color.primary, lineWidth: 2.5)
                                    .frame(width: 24, height: 24)
                            }
                        }
                        .padding(2)
                        .contentShape(Circle().size(CGSize(width: 28, height: 28)))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 14)
        }
    }

    // MARK: System

    @ViewBuilder
    private var systemSection: some View {
        if Bundle.main.bundleIdentifier != nil {
            VStack(spacing: 0) {
                sectionLabel("SYSTEM")
                HStack(spacing: 12) {
                    Image(systemName: "bolt")
                        .font(.system(size: 13))
                        .frame(width: 20)
                        .foregroundStyle(.secondary)
                    Text("Launch at login")
                        .font(.system(size: 13))
                    Spacer()
                    Toggle("", isOn: launchAtLoginBinding)
                        .toggleStyle(.switch)
                        .controlSize(.small)
                        .labelsHidden()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
        }
        versionFooter
    }

    private var versionFooter: some View {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
        return Text("Nachasi \(version)")
            .font(.system(size: 11))
            .foregroundStyle(Color.primary.opacity(0.25))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
    }

    // MARK: Helpers

    private func sectionLabel(_ text: String) -> some View {
        HStack {
            Text(text)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.secondary)
                .tracking(0.4)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 6)
    }

    private func sliderRow(label: String, displayValue: String, value: Binding<Double>, in range: ClosedRange<Double>, step: Double? = nil) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label).font(.system(size: 13))
                Spacer()
                Text(displayValue)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                    .frame(minWidth: 36, alignment: .trailing)
            }
            if let step {
                Slider(value: value, in: range, step: step)
            } else {
                Slider(value: value, in: range)
            }
        }
    }

    private func swatch(for key: String) -> AnyShapeStyle {
        if let c = colorValues[key] { return AnyShapeStyle(c) }
        // "auto" — half-black / half-white gradient
        return AnyShapeStyle(LinearGradient(
            colors: [.black, .white], startPoint: .topLeading, endPoint: .bottomTrailing
        ))
    }

    private var launchAtLoginBinding: Binding<Bool> {
        Binding(
            get: { SMAppService.mainApp.status == .enabled },
            set: { on in
                DispatchQueue.global(qos: .userInitiated).async {
                    try? on ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister()
                }
            }
        )
    }
}

// MARK: - Reusable action row

struct ActionRow: View {
    let icon: String
    let label: String
    let action: () -> Void
    @State private var hovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 13))
                    .frame(width: 20)
                    .foregroundStyle(.secondary)
                Text(label)
                    .font(.system(size: 13))
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 9)
            .background(hovered ? Color.primary.opacity(0.06) : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovered = $0 }
    }
}
