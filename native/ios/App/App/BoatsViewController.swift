// BOATS — the main screen of the iPhone app (the live website inside Capacitor's web view).
// Target membership: App only.
// In Main.storyboard, set the Bridge View Controller's Custom Class to "BoatsViewController" (Module: App).

import UIKit
import Capacitor
import AVFoundation

class BoatsViewController: CAPBridgeViewController {
    // iPhone only: draw the site edge to edge under the clock / Dynamic Island (the site already pads itself with
    // the safe-area insets). The shared capacitor.config keeps StatusBar.overlaysWebView = false for Android,
    // which on iPhone leaves a black bar at the top.
    override open func instanceDescriptor() -> InstanceDescriptor {
        let descriptor = super.instanceDescriptor()
        var plugins = descriptor.pluginConfigurations as? [String: Any] ?? [:]
        var statusBar = plugins["StatusBar"] as? [String: Any] ?? [:]
        statusBar["overlaysWebView"] = true
        plugins["StatusBar"] = statusBar
        descriptor.pluginConfigurations = plugins
        return descriptor
    }

    override open func capacitorDidLoad() {
        // Our own plugin lives inside the app (not an npm package), so register it by hand.
        // Apple Health steps use the shared npm plugin @capgo/capacitor-health (same as Android).
        bridge?.registerPluginInstance(BoatsWidgetPlugin())
        bridge?.registerPluginInstance(BoatsHealthPlugin())   // Health: weight, saving workouts + calories

        // Owner rule: BOATS sounds mix with Spotify / Apple Music and never pause or duck them.
        // No background audio: sounds stop when the phone locks.
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
    }
}
