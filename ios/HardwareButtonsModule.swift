import AVFoundation
import ExpoModulesCore
import MediaPlayer
import UIKit

public class HardwareButtonsModule: Module {
  private var volumeObserver: VolumeButtonObserver?
  private var cameraButtonInteraction: NSObject?
  private weak var cameraButtonAnchorView: UIView?

  public func definition() -> ModuleDefinition {
    Name("HardwareButtons")

    Events("onCameraButton", "onVolumeButton")

    AsyncFunction("getCapabilitiesAsync") { () -> [String: Any] in
      var hasCameraButton = false
      if #available(iOS 17.2, *) {
        hasCameraButton = true
      }
      return [
        "hasCameraButton": hasCameraButton,
        "hasVolumeButtons": true,
      ]
    }

    Function("attachCameraButton") {
      self.installCameraButtonInteraction()
    }

    Function("detachCameraButton") {
      self.removeCameraButtonInteraction()
    }

    OnStartObserving("onVolumeButton") {
      self.startVolumeButtonObserving()
    }

    OnStopObserving("onVolumeButton") {
      self.stopVolumeButtonObserving()
    }

    OnDestroy {
      self.removeCameraButtonInteraction()
      self.stopVolumeButtonObserving()
    }
  }

  // MARK: - Camera Control Button (iOS 17.2+)

  private func installCameraButtonInteraction() {
    guard #available(iOS 17.2, *) else { return }

    DispatchQueue.main.async {
      self.cleanUpCameraInteraction()

      guard let rootView = self.rootView() else { return }

      let interaction = AVCaptureEventInteraction { [weak self] event in
        guard event.phase == .ended else { return }
        DispatchQueue.main.async {
          self?.sendEvent("onCameraButton", [
            "action": "press",
            "phase": "ended",
          ])
        }
      } secondary: { [weak self] event in
        guard event.phase == .ended else { return }
        DispatchQueue.main.async {
          self?.sendEvent("onCameraButton", [
            "action": "longPress",
            "phase": "ended",
          ])
        }
      }

      interaction.isEnabled = true
      rootView.addInteraction(interaction)
      self.cameraButtonInteraction = interaction
      self.cameraButtonAnchorView = rootView
    }
  }

  private func removeCameraButtonInteraction() {
    DispatchQueue.main.async {
      self.cleanUpCameraInteraction()
    }
  }

  private func cleanUpCameraInteraction() {
    if let view = cameraButtonAnchorView,
       let interaction = cameraButtonInteraction as? UIInteraction {
      view.removeInteraction(interaction)
    }
    cameraButtonInteraction = nil
    cameraButtonAnchorView = nil
  }

  // MARK: - Volume Buttons

  private func startVolumeButtonObserving() {
    guard volumeObserver == nil else { return }
    let observer = VolumeButtonObserver { [weak self] direction in
      self?.sendEvent("onVolumeButton", [
        "direction": direction,
      ])
    }
    volumeObserver = observer
  }

  private func stopVolumeButtonObserving() {
    volumeObserver?.stop()
    volumeObserver = nil
  }

  // MARK: - Helpers

  private func rootView() -> UIView? {
    let scenes = UIApplication.shared.connectedScenes
    let windowScene = scenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene
    return windowScene?.windows.first(where: { $0.isKeyWindow })?.rootViewController?.view
  }
}
