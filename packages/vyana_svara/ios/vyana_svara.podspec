Pod::Spec.new do |s|
  s.name             = 'vyana_svara'
  s.version          = '3.1.0'
  s.summary          = 'SVARA smart ring support for vyana_sdk.'
  s.description      = 'The part of vyana_sdk that talks to SVARA smart rings. Apps use it through vyana_sdk.'
  s.homepage         = 'https://github.com/SeekNirvana/vyana_sdk'
  s.license          = { :type => 'LGPL-3.0-only', :file => '../../../LICENSE' }
  s.author           = { 'SeekNirvana' => 'engineering@seeknirvana.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.frameworks       = 'CoreBluetooth'

  # Required by the ring SDK.
  s.platform = :ios, '15.0'
  s.vendored_frameworks = 'Frameworks/JyBleSdk.xcframework'

  # The ring SDK has no Intel simulator slice, and Flutter has no i386 one.
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386 x86_64',
  }
  s.user_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386 x86_64' }
  s.swift_version = '5.0'
  s.static_framework = true
end
