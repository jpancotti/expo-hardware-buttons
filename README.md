# expo-hardware-buttons

An Expo native module that lets you use **physical hardware buttons** as shutter triggers in your iOS camera app.

- **Camera Control button** — iPhone 16 and later (iOS 17.2+)
- **Volume buttons** — all iOS devices

## Installation

### From a private GitHub repo

```bash
npm install github:jpancotti/expo-hardware-buttons
```

Or pin a specific commit/tag:

```bash
npm install github:jpancotti/expo-hardware-buttons#v1.0.0
```

Then rebuild your native project:

```bash
npx expo run:ios
```

Expo autolinking will pick up the module automatically — no manual pod or config changes required.

### From a local path (during development)

In your app's `package.json`:

```json
{
  "dependencies": {
    "expo-hardware-buttons": "file:../path/to/expo-hardware-buttons"
  }
}
```

### Requirements

| Feature | Minimum |
|---|---|
| Expo SDK | 52+ |
| iOS | 15.1+ |
| Camera Control button | iOS 17.2+, iPhone 16 / 16 Pro or later |
| Volume buttons | All iOS devices |

## Quick Start

```tsx
import HardwareButtonsModule from 'expo-hardware-buttons';
import { useEffect } from 'react';

export default function CameraScreen() {
  useEffect(() => {
    // Keep the Camera Control button claimed by your app
    HardwareButtonsModule.attachCameraButton();
    return () => HardwareButtonsModule.detachCameraButton();
  }, []);

  useEffect(() => {
    const volumeSub = HardwareButtonsModule.addListener('onVolumeButton', (event) => {
      console.log('Volume button:', event.direction); // 'up' | 'down'
      takePhoto();
    });

    const cameraSub = HardwareButtonsModule.addListener('onCameraButton', (event) => {
      console.log('Camera button:', event.action); // 'press' | 'longPress'
      takePhoto();
    });

    return () => {
      volumeSub.remove();
      cameraSub.remove();
    };
  }, []);

  // ...
}
```

## API

### `getCapabilitiesAsync()`

Returns the hardware button capabilities of the current device.

```ts
const caps = await HardwareButtonsModule.getCapabilitiesAsync();
// { hasCameraButton: boolean, hasVolumeButtons: boolean }
```

| Property | Type | Description |
|---|---|---|
| `hasCameraButton` | `boolean` | `true` on iPhone 16+ running iOS 17.2+ |
| `hasVolumeButtons` | `boolean` | `true` on all iOS devices |

### `attachCameraButton()`

Installs an `AVCaptureEventInteraction` on the root view so the Camera Control button fires events to your app instead of opening the system Camera. Call this when your camera screen mounts.

### `detachCameraButton()`

Removes the interaction. Call this in your cleanup/unmount to release the button back to the system.

### Events

#### `onCameraButton`

Fired when the Camera Control button is pressed.

```ts
HardwareButtonsModule.addListener('onCameraButton', (event) => {
  event.action; // 'press' | 'longPress'
  event.phase;  // 'ended'
});
```

#### `onVolumeButton`

Fired when a volume button is pressed. The system volume HUD is suppressed and volume level is automatically restored so repeated presses don't drift to 0 or max.

```ts
HardwareButtonsModule.addListener('onVolumeButton', (event) => {
  event.direction; // 'up' | 'down'
});
```

## How It Works

### Camera Control Button

Uses [`AVCaptureEventInteraction`](https://developer.apple.com/documentation/avfoundation/avcaptureeventinteraction) (iOS 17.2+) attached to the app's root view. While the interaction is active, the system routes Camera Control button presses to your app instead of launching the built-in Camera.

### Volume Buttons

Observes `AVAudioSession.outputVolume` via KVO. A hidden `MPVolumeView` is added to the window to suppress the system volume HUD. After each press, the volume is silently restored to its original level so the user can press repeatedly without the volume drifting.

## Types

```ts
type CameraButtonAction = 'press' | 'longPress';
type CameraButtonPhase = 'ended';
type VolumeDirection = 'up' | 'down';

type CameraButtonEventPayload = {
  action: CameraButtonAction;
  phase: CameraButtonPhase;
};

type VolumeButtonEventPayload = {
  direction: VolumeDirection;
};

type HardwareButtonsCapabilities = {
  hasCameraButton: boolean;
  hasVolumeButtons: boolean;
};
```

## Platform Support

**iOS only.** This module has no Android implementation. On Android, volume button handling is typically done at the Activity level and the Camera Control button does not exist.

## License

MIT
