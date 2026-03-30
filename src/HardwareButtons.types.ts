export type CameraButtonAction = 'press' | 'longPress';
export type CameraButtonPhase = 'ended';
export type VolumeDirection = 'up' | 'down';

export type CameraButtonEventPayload = {
    action: CameraButtonAction;
    phase: CameraButtonPhase;
};

export type VolumeButtonEventPayload = {
    direction: VolumeDirection;
};

export type HardwareButtonsCapabilities = {
    /** True on devices with Camera Control button (iPhone 16+, iOS 17.2+) */
    hasCameraButton: boolean;
    /** True on all iOS devices */
    hasVolumeButtons: boolean;
};

export type HardwareButtonsModuleEvents = {
    onCameraButton: (params: CameraButtonEventPayload) => void;
    onVolumeButton: (params: VolumeButtonEventPayload) => void;
};
