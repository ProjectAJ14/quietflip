# Used only when the app builds its plugins with CocoaPods; with Swift
# Package Manager (the default) Flutter reads live_activity/Package.swift.
Pod::Spec.new do |s|
  s.name             = 'live_activity'
  s.version          = '0.0.1'
  s.summary          = 'An iOS Live Activity behind a small Dart contract.'
  s.homepage         = 'https://github.com/ProjectAJ14/quietflip'
  s.license          = { :type => 'Proprietary' }
  s.author           = 'Quietflip'
  s.source           = { :path => '.' }
  s.source_files     = 'live_activity/Sources/live_activity/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
