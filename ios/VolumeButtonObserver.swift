import AVFoundation
import Foundation
import MediaPlayer
import UIKit

/// Observes system volume changes via AVAudioSession KVO to detect volume button presses.
/// Installs a hidden MPVolumeView so volume changes are intercepted without showing the system HUD.
final class VolumeButtonObserver: NSObject {
  private let onPress: (String) -> Void
  private var observation: NSKeyValueObservation?
  private var hiddenVolumeView: MPVolumeView?
  private var lastVolume: Float = -1
  private var isRestoringVolume = false
  private let session = AVAudioSession.sharedInstance()

  init(onPress: @escaping (String) -> Void) {
    self.onPress = onPress
    super.init()
    start()
  }

  private func start() {
    do {
      try session.setCategory(.ambient, options: .mixWithOthers)
      try session.setActive(true)
    } catch {}

    lastVolume = session.outputVolume

    // Hidden MPVolumeView suppresses the system volume HUD
    DispatchQueue.main.async {
      let volumeView = MPVolumeView(frame: CGRect(x: -1000, y: -1000, width: 1, height: 1))
      volumeView.isHidden = false
      volumeView.alpha = 0.01
      if let window = self.currentWindow() {
        window.addSubview(volumeView)
      }
      self.hiddenVolumeView = volumeView
    }

    observation = session.observe(\.outputVolume, options: [.new, .old]) { [weak self] _, change in
      guard let self, !self.isRestoringVolume else { return }

      let oldVolume = change.oldValue ?? self.lastVolume
      let newVolume = change.newValue ?? oldVolume

      guard abs(newVolume - oldVolume) > 0.001 else { return }

      let direction = newVolume > oldVolume ? "up" : "down"
      self.lastVolume = newVolume

      DispatchQueue.main.async {
        self.onPress(direction)
      }

      // Restore volume to prevent it from drifting to 0 or max during repeated presses
      self.restoreVolume(to: oldVolume)
    }
  }

  func stop() {
    observation?.invalidate()
    observation = nil
    DispatchQueue.main.async {
      self.hiddenVolumeView?.removeFromSuperview()
      self.hiddenVolumeView = nil
    }
  }

  private func restoreVolume(to target: Float) {
    isRestoringVolume = true
    DispatchQueue.main.async {
      guard let slider = self.hiddenVolumeView?.subviews.first(where: { $0 is UISlider }) as? UISlider else {
        self.isRestoringVolume = false
        return
      }
      slider.value = target
      self.lastVolume = target
      // Short delay to let the KVO settle before re-enabling detection
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
        self.isRestoringVolume = false
      }
    }
  }

  private func currentWindow() -> UIWindow? {
    let scenes = UIApplication.shared.connectedScenes
    let windowScene = scenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene
    return windowScene?.windows.first(where: { $0.isKeyWindow })
  }
}
