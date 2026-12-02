// BOATS — the main screen of the iPhone app (the live website inside Capacitor's web view).
// Target membership: App only.
// In Main.storyboard, set the Bridge View Controller's Custom Class to "BoatsViewController" (Module: App).

import UIKit
import Capacitor
import AVFoundation

class BoatsViewController: CAPBridgeViewController {
    override open func capacitorDidLoad() {
        // Our own plugin lives inside the app (not an npm package), so register it by hand.
        // Apple Health steps use the shared npm plugin @capgo/capacitor-health (same as Android).
        bridge?.registerPluginInstance(BoatsWidgetPlugin())

        // Owner rule: BOATS sounds mix with Spotify / Apple Music and never pause or duck them.
        // No background audio: sounds stop when the phone locks.
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
    }
}
