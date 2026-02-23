platform :ios, '15.0'
use_frameworks!

target 'SmartReply' do
  # 网络请求
  pod 'Alamofire', '~> 5.8'
  # JSON解析
  pod 'SwiftyJSON', '~> 5.0'
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
    end
  end
end
