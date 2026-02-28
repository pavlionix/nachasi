import AppKit
import SwiftUI
import Combine
import NachasiCore

private class MouseTracker: NSResponder {
    var onEnter: (() -> Void)?
    var onExit: (() -> Void)?
    override func mouseEntered(with event: NSEvent) { onEnter?() }
    override func mouseExited(with event: NSEvent)  { onExit?()  }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private let state    = YearProgressState()
    private let settings = SettingsStore()
    private var cancellables = Set<AnyCancellable>()
    private let mouseTracker = MouseTracker()

    // Event monitors for hover-close logic
    private var globalMonitor: Any?
    private var localMonitor: Any?

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupPopover()
        setupStatusItem()
        observeChanges()
    }

    // MARK: - Setup

    private func setupPopover() {
        popover = NSPopover()
        popover.behavior = .applicationDefined
        popover.contentViewController = NSHostingController(
            rootView: PopoverView()
                .environmentObject(state)
                .environmentObject(settings)
        )
        NotificationCenter.default.addObserver(
            forName: NSPopover.didCloseNotification, object: popover, queue: .main
        ) { [weak self] _ in self?.stopMonitors() }
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        guard let button = statusItem.button else { return }
        button.imagePosition = .imageLeft
        updateButton()

        mouseTracker.onEnter = { [weak self] in self?.showPopover() }
        mouseTracker.onExit  = { [weak self] in
            // Small delay so mouse can travel to the popover
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                self?.checkAndClose()
            }
        }
        button.addTrackingArea(NSTrackingArea(
            rect: .zero,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: mouseTracker, userInfo: nil
        ))
    }

    private func observeChanges() {
        state.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] (_: Void) in self?.updateButton() }
            .store(in: &cancellables)
        settings.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] (_: Void) in self?.updateButton() }
            .store(in: &cancellables)
    }

    // MARK: - Popover show/hide

    private func showPopover() {
        guard let button = statusItem.button, !popover.isShown else { return }
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        startMonitors()
    }

    private func checkAndClose() {
        guard popover.isShown else { stopMonitors(); return }
        let mouse = NSEvent.mouseLocation
        if isMouseInPopover(mouse) || isMouseOverButton(mouse) { return }
        popover.close()
    }

    // MARK: - Mouse position helpers

    private func isMouseInPopover(_ mouse: NSPoint) -> Bool {
        guard let win = popover.contentViewController?.view.window else { return false }
        return win.frame.contains(mouse)
    }

    private func isMouseOverButton(_ mouse: NSPoint) -> Bool {
        guard let button = statusItem.button, let win = button.window else { return false }
        let screenFrame = win.convertToScreen(button.convert(button.bounds, to: nil))
        return screenFrame.contains(mouse)
    }

    // MARK: - Event monitors

    private func startMonitors() {
        guard globalMonitor == nil else { return }

        let handler = { [weak self] in self?.checkAndClose() }

        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved, .leftMouseDown, .rightMouseDown]) { _ in
            handler()
        }
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: [.mouseMoved]) { event in
            handler()
            return event
        }
    }

    private func stopMonitors() {
        if let m = globalMonitor { NSEvent.removeMonitor(m); globalMonitor = nil }
        if let m = localMonitor  { NSEvent.removeMonitor(m); localMonitor  = nil }
    }

    // MARK: - Button

    private func updateButton() {
        guard let button = statusItem.button else { return }
        button.image = makeIcon(percentage: state.percentage)
        button.title = " \(state.percentageString)"
    }

    // MARK: - Icon drawing

    private func nsColor(for key: String) -> NSColor {
        switch key {
        case "blue":   return .systemBlue
        case "green":  return .systemGreen
        case "orange": return .systemOrange
        case "purple": return .systemPurple
        case "red":    return .systemRed
        default:       return .labelColor
        }
    }

    private func makeIcon(percentage: Double) -> NSImage {
        let size = CGSize(width: 16, height: 16)
        let lw      = CGFloat(settings.lineWidth)
        let opacity = settings.arcOpacity
        let color   = nsColor(for: settings.colorKey)

        return NSImage(size: size, flipped: false) { rect in
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let radius = rect.width / 2 - lw / 2

            // Background ring
            color.withAlphaComponent(0.22).setStroke()
            let bg = NSBezierPath(ovalIn: CGRect(
                x: center.x - radius, y: center.y - radius,
                width: radius * 2, height: radius * 2
            ))
            bg.lineWidth = lw
            bg.stroke()

            // Progress arc
            if percentage > 0 {
                color.withAlphaComponent(opacity).setStroke()
                let arc = NSBezierPath()
                arc.lineWidth = lw
                arc.lineCapStyle = .round
                arc.appendArc(
                    withCenter: center, radius: radius,
                    startAngle: 90,
                    endAngle: 90 - CGFloat(360 * percentage / 100),
                    clockwise: true
                )
                arc.stroke()
            }
            return true
        }
    }
}
