#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html
#
Pod::Spec.new do |s|
  s.name             = 'mop'
  s.version          = '0.1.1'
  s.summary          = 'finclip miniprogram flutter sdk'
  s.description      = <<-DESC
A finclip miniprogram flutter sdk.
                       DESC
  s.homepage         = 'https://www.finclip.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'finogeeks' => 'contact@finogeeks.com' }
  s.source           = { :path => '.' }
  s.source_files = 'mop/Sources/mop/**/*.{h,m}'
  s.public_header_files = 'mop/Sources/mop/**/*.h'
  s.dependency 'Flutter'
  s.ios.deployment_target = '9.0'

  s.dependency 'FinApplet' , '__finapplet_version__'
  s.dependency 'FinAppletExt' , '__finapplet_version__'
end

