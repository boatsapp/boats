// BOATS — Capacitor plugin the web app uses to feed widgets and the Live Activity.
// Target membership: App only.
//
// JavaScript (window.Capacitor.Plugins.BoatsWidget):
//   sync({ json })     store the workout snapshot, refresh widgets + Live Activity + "Rest over" alert
//   drainActions()     -> { actions: [{ t, ex?, set?, at }] }  taps made on widgets since last call
//   clear()            workout over / signed out: remove everything
//   torchAvailable()   -> { ok }  this iPhone has a flashlight
//   torchBlink({ times })  blink the flashlight (rest over, only works while BOATS is open)
//   event "widgetAction"  fired when a widget button was tapped while the app is open

import Foundation
import Capacitor
import WidgetKit
import UIKit
import AVFoundation

@objc(BoatsWidgetPlugin)
public class BoatsWidgetPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "BoatsWidgetPlugin"
    public let jsName = "BoatsWidget"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "sync", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "drainActions", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "clear", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "torchAvailable", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "torchBlink", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "audioMode", returnType: CAPPluginReturnPromise),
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

    // Flashlight blink when rest ends (owner, Dec 3). The torch needs no iPhone permission; BOATS asks with its
    // own pop-up when the setting is turned on. iPhone only allows the torch while the app is on screen.
    @objc func torchAvailable(_ call: CAPPluginCall) {
        let dev = AVCaptureDevice.default(for: .video)
        call.resolve(["ok": dev?.hasTorch == true])
    }

    @objc func torchBlink(_ call: CAPPluginCall) {
        let times = max(1, min(6, call.getInt("times") ?? 3))
        guard let dev = AVCaptureDevice.default(for: .video), dev.hasTorch, dev.isTorchAvailable else {
            call.resolve(["ok": false])
            return
        }
        DispatchQueue.global(qos: .userInitiated).async {
            func set(_ on: Bool) {
                do {
                    try dev.lockForConfiguration()
                    if on { try dev.setTorchModeOn(level: AVCaptureDevice.maxAvailableTorchLevel) } else { dev.torchMode = .off }
                    dev.unlockForConfiguration()
                } catch {}
            }
            for i in 0..<times {
                set(true); usleep(180_000)
                set(false); if i < times - 1 { usleep(170_000) }
            }
            call.resolve(["ok": true])
        }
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

    // Voice notes (v329): the app normally plays sounds in "ambient" mode so they mix with your music and can't record.
    // While you record a voice note, switch to play-and-record (still mixing with music), then switch back.
    @objc func audioMode(_ call: CAPPluginCall) {
        let record = call.getBool("record") ?? false
        DispatchQueue.main.async {
            let session = AVAudioSession.sharedInstance()
            do {
                if record {
                    try session.setCategory(.playAndRecord, mode: .default, options: [.mixWithOthers, .defaultToSpeaker, .allowBluetooth])
                } else {
                    try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
                }
                try session.setActive(true, options: [])
                call.resolve(["ok": true])
            } catch {
                call.resolve(["ok": false, "reason": error.localizedDescription])
            }
        }
    }
}
