// BOATS — Capacitor plugin the web app uses to feed widgets and the Live Activity.
// Target membership: App only.
//
// JavaScript (window.Capacitor.Plugins.BoatsWidget):
//   sync({ json })     store the workout snapshot, refresh widgets + Live Activity + "Rest over" alert
//   drainActions()     -> { actions: [{ t, ex?, set?, at }] }  taps made on widgets since last call
//   clear()            workout over / signed out: remove everything
//   event "widgetAction"  fired when a widget button was tapped while the app is open

import Foundation
import Capacitor
import WidgetKit
import UIKit

@objc(BoatsWidgetPlugin)
public class BoatsWidgetPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "BoatsWidgetPlugin"
    public let jsName = "BoatsWidget"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "sync", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "drainActions", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "clear", returnType: CAPPluginReturnPromise),
    ]

    override public func load() {
        // Rest-over alert: scheduled when BOATS goes to the background, cancelled when you come back
        // (inside the app the app's own sound plays, so no notification pop-up there).
        NotificationCenter.default.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { _ in
            BoatsAlerts.syncRest(BoatsStore.load(), appActive: false)
        }
        NotificationCenter.default.addObserver(forName: UIApplication.willEnterForegroundNotification, object: nil, queue: .main) { _ in
            BoatsAlerts.cancelRest()
        }
        let observer = Unmanaged.passUnretained(self).toOpaque()
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), observer, { _, observer, _, _, _ in
            guard let observer else { return }
            let me = Unmanaged<BoatsWidgetPlugin>.fromOpaque(observer).takeUnretainedValue()
            DispatchQueue.main.async { me.notifyListeners("widgetAction", data: [:]) }
        }, BoatsShared.darwinNote as CFString, nil, .deliverImmediately)
    }

    deinit {
        CFNotificationCenterRemoveEveryObserver(CFNotificationCenterGetDarwinNotifyCenter(),
                                                Unmanaged.passUnretained(self).toOpaque())
    }

    @objc func sync(_ call: CAPPluginCall) {
        guard let json = call.getString("json"), let data = json.data(using: .utf8),
              let snap = try? JSONDecoder().decode(BoatsSnapshot.self, from: data) else {
            call.reject("Bad snapshot")
            return
        }
        BoatsStore.save(snap)
        WidgetCenter.shared.reloadAllTimelines()
        BoatsAlerts.syncRest(snap, appActive: UIApplication.shared.applicationState == .active)
        Task {
            await BoatsLive.sync(snap)
            call.resolve()
        }
    }

    @objc func drainActions(_ call: CAPPluginCall) {
        call.resolve(["actions": BoatsStore.drain().map(\.dictionary)])
    }

    @objc func clear(_ call: CAPPluginCall) {
        BoatsStore.clear()
        WidgetCenter.shared.reloadAllTimelines()
        BoatsAlerts.syncRest(.empty, appActive: true)
        Task {
            await BoatsLive.sync(.empty)
            call.resolve()
        }
    }
}
