import { requireNativeModule } from 'expo';
import type { EventSubscription } from 'expo-modules-core';

import type { HardwareButtonsCapabilities, HardwareButtonsModuleEvents } from './HardwareButtons.types';

export interface NativeHardwareButtonsModule {
    getCapabilitiesAsync(): Promise<HardwareButtonsCapabilities>;
    attachCameraButton(): void;
    detachCameraButton(): void;
    addListener<K extends keyof HardwareButtonsModuleEvents>(
        eventName: K,
        listener: HardwareButtonsModuleEvents[K],
    ): EventSubscription;
}

export default requireNativeModule<NativeHardwareButtonsModule>(
    'HardwareButtons'
);
