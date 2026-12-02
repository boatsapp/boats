// BOATS — the main screen of the iPhone app (the live website inside Capacitor's web view).
// Target membership: App only.
// In Main.storyboard, set the Bridge View Controller's Custom Class to "BoatsViewController" (Module: App).

import UIKit
import Capacitor
import AVFoundation

class BoatsViewController: CAPBridgeViewController {
    override open func capacitorDidLoad() {
        // Our own plugins live inside the app (not npm packages), so register them by hand.
        bridge?.registerPluginInstance(BoatsWidgetPlugin())
        bridge?.registerPluginInstance(BoatsHealthPlugin())

        // Owner rule: BOATS sounds mix with Spotify / Apple Music and never pause or duck them.
        // No background audio: sounds stop when the phone locks.
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
    }
}
