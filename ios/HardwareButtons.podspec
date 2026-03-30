Pod::Spec.new do |s|
  s.name           = 'HardwareButtons'
  s.version        = '1.0.0'
  s.summary        = 'Expo module for iOS hardware button events (Camera Control, volume buttons)'
  s.description    = 'Listens for iOS Camera Control button (AVCaptureEventInteraction, iOS 17.2+) and volume button presses, emitting events to JavaScript for shutter trigger use.'
  s.author         = 'FleetDog'
  s.homepage       = 'https://github.com/jpancotti/expo-hardware-buttons'
  s.license        = { :type => 'MIT', :file => '../LICENSE' }
  s.platforms      = {
    :ios => '15.1'
  }
  s.source         = { git: 'https://github.com/jpancotti/expo-hardware-buttons.git', tag: s.version.to_s }
  s.static_framework = true

  s.dependency 'ExpoModulesCore'

  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
  }

  s.source_files = "**/*.{h,m,mm,swift,hpp,cpp}"
end
