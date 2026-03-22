import AppKit
import Combine
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private(set) var statusItem: NSStatusItem?
    private let popover = NSPopover()
    private let clockService = ClockService()
    private var cancellables = Set<AnyCancellable>()

    let timezoneViewModel = TimezoneViewModel()

    func applicationDidFinishLaunching(_ notification: Notification) {
        configureStatusItem()
        configurePopover()
        configureClock()
        NSApp.setActivationPolicy(.accessory)
    }

    func applicationWillTerminate(_ notification: Notification) {
        clockService.stop()
    }

    private func configureStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.target = self
        item.button?.action = #selector(togglePopover)
        statusItem = item
        updateStatusBarTitle()
    }

    private func configurePopover() {
        popover.contentSize = NSSize(width: 380, height: 540)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(
            rootView: MainView()
                .environmentObject(timezoneViewModel)
        )
    }

    private func configureClock() {
        clockService.tickPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] date in
                self?.timezoneViewModel.refreshCurrentDate(date)
                self?.updateStatusBarTitle()
            }
            .store(in: &cancellables)

        clockService.start()
    }

    private func updateStatusBarTitle() {
        statusItem?.button?.title = "🕐 \(timezoneViewModel.menuBarTimeString)"
    }

    @objc
    private func togglePopover() {
        guard let button = statusItem?.button else {
            return
        }

        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}
