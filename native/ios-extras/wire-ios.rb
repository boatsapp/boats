# BOATS: wires the iPhone-only pieces into the Capacitor Xcode project. Safe to run again.
#   gem install xcodeproj   (once)
#   ruby native/ios-extras/wire-ios.rb
# Run after `npx cap add ios` (never needed after a plain `npx cap sync ios`, which leaves the project alone).
#
# What it does:
#   - App target: iPhone only, iOS 17, adds BoatsViewController / BoatsWidgetPlugin / Shared/*, entitlements,
#     privacy manifest.
#   - Creates the BoatsWidgets widget extension target (widgets + Live Activity), bundle app.carrytheboats.widgets,
#     embeds it in the app.
#   - Main.storyboard uses BoatsViewController.
require 'xcodeproj'

ROOT = File.expand_path('../ios/App', __dir__)
proj = Xcodeproj::Project.open(File.join(ROOT, 'App.xcodeproj'))
app = proj.targets.find { |t| t.name == 'App' } or abort 'App target missing'
VERSION_KEYS = %w[MARKETING_VERSION CURRENT_PROJECT_VERSION]

def group_for(proj, name, path)
  proj.main_group[name] || proj.main_group.new_group(name, path)
end

def add_file(group, target, name, resource: false)
  ref = group.files.find { |f| f.path == name } || group.new_reference(name)
  phase = resource ? target.resources_build_phase : target.source_build_phase
  phase.add_file_reference(ref, true) unless phase.files_references.include?(ref)
  ref
end

# ---- project + App target settings
proj.build_configurations.each { |c| c.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '17.0' }
app.build_configurations.each do |c|
  s = c.build_settings
  s['IPHONEOS_DEPLOYMENT_TARGET'] = '17.0'
  s['TARGETED_DEVICE_FAMILY'] = '1'                       # iPhone only (iPad would need its own screenshots + review)
  s['PRODUCT_BUNDLE_IDENTIFIER'] = 'app.carrytheboats'
  s['CODE_SIGN_ENTITLEMENTS'] = 'App/App.entitlements'
  s['CODE_SIGN_STYLE'] = 'Automatic'
  s['INFOPLIST_KEY_CFBundleDisplayName'] = 'BOATS'
  s['SUPPORTS_MACCATALYST'] = 'NO'
  s['SUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD'] = 'NO'
  s['SUPPORTS_XR_DESIGNED_FOR_IPHONE_IPAD'] = 'NO'
end
app_group = proj.main_group['App'] or abort 'App group missing'
%w[BoatsViewController.swift BoatsWidgetPlugin.swift BoatsHealthPlugin.swift].each { |f| add_file(app_group, app, f) }
add_file(app_group, app, 'PrivacyInfo.xcprivacy', resource: true)
add_file(app_group, app, 'boats-rest.wav', resource: true)   # rest-over notification sound
# Firebase client config (not a secret; created by the 'iPhone Firebase config' GitHub job)
add_file(app_group, app, 'GoogleService-Info.plist', resource: true) if File.exist?(File.join(ROOT, 'App/GoogleService-Info.plist'))
app_group.files.find { |f| f.path == 'App.entitlements' } || app_group.new_reference('App.entitlements')

# ---- widget extension target
widgets = proj.targets.find { |t| t.name == 'BoatsWidgets' }
unless widgets
  widgets = proj.new_target(:app_extension, 'BoatsWidgets', :ios, '17.0', nil, :swift)
end
widgets.build_configurations.each do |c|
  s = c.build_settings
  s['PRODUCT_NAME'] = '$(TARGET_NAME)'
  s['PRODUCT_BUNDLE_IDENTIFIER'] = 'app.carrytheboats.widgets'
  s['INFOPLIST_FILE'] = 'BoatsWidgets/Info.plist'
  s['GENERATE_INFOPLIST_FILE'] = 'NO'
  s['CODE_SIGN_ENTITLEMENTS'] = 'BoatsWidgets/BoatsWidgets.entitlements'
  s['CODE_SIGN_STYLE'] = 'Automatic'
  s['IPHONEOS_DEPLOYMENT_TARGET'] = '17.0'
  s['TARGETED_DEVICE_FAMILY'] = '1'
  s['SWIFT_VERSION'] = '5.0'
  s['SKIP_INSTALL'] = 'YES'
  s['LD_RUNPATH_SEARCH_PATHS'] = ['$(inherited)', '@executable_path/Frameworks', '@executable_path/../../Frameworks']
  s['ASSETCATALOG_COMPILER_WIDGET_BACKGROUND_COLOR_NAME'] = ''
  s['APPLICATION_EXTENSION_API_ONLY'] = 'YES'
  # extension version must equal the app's, or App Store Connect rejects the upload
  VERSION_KEYS.each { |k| s[k] = app.build_configurations.find { |a| a.name == c.name }.build_settings[k] }
end
wgroup = group_for(proj, 'BoatsWidgets', 'BoatsWidgets')
add_file(wgroup, widgets, 'BoatsWidgets.swift')
add_file(wgroup, widgets, 'PrivacyInfo.xcprivacy', resource: true)
%w[Info.plist BoatsWidgets.entitlements].each { |f| wgroup.files.find { |r| r.path == f } || wgroup.new_reference(f) }

# Shared sources compile into both targets
sgroup = group_for(proj, 'Shared', 'Shared')
%w[BoatsShared.swift BoatsLiveActivity.swift BoatsIntents.swift].each do |f|
  ref = add_file(sgroup, app, f)
  widgets.source_build_phase.add_file_reference(ref, true) unless widgets.source_build_phase.files_references.include?(ref)
end

# Embed the extension in the app
app.add_dependency(widgets) unless app.dependencies.any? { |d| d.target == widgets }
embed = app.copy_files_build_phases.find { |p| p.name == 'Embed Foundation Extensions' } ||
        app.new_copy_files_build_phase('Embed Foundation Extensions')
embed.dst_subfolder_spec = '13'   # PlugIns
unless embed.files_references.include?(widgets.product_reference)
  bf = embed.add_file_reference(widgets.product_reference, true)
  bf.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
end

# ---- Firebase Messaging (FCM token on iPhone, same push sender as Android). Same firebase-ios-sdk major as the
#      sign-in plugin uses, so Swift Package Manager resolves one copy.
pkg = proj.root_object.package_references.find { |r| r.respond_to?(:repositoryURL) && r.repositoryURL.to_s.include?('firebase-ios-sdk') }
unless pkg
  pkg = proj.new(Xcodeproj::Project::Object::XCRemoteSwiftPackageReference)
  pkg.repositoryURL = 'https://github.com/firebase/firebase-ios-sdk.git'
  pkg.requirement = { 'kind' => 'upToNextMajorVersion', 'minimumVersion' => '12.7.0' }
  proj.root_object.package_references << pkg
end
%w[FirebaseCore FirebaseMessaging].each do |name|
  next if app.package_product_dependencies.any? { |d| d.product_name == name }
  dep = proj.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
  dep.package = pkg
  dep.product_name = name
  app.package_product_dependencies << dep
  bf = proj.new(Xcodeproj::Project::Object::PBXBuildFile)
  bf.product_ref = dep
  app.frameworks_build_phase.files << bf
end

proj.save

# ---- shared "App" scheme, so command-line builds (GitHub Actions) and Xcode both see it
scheme = Xcodeproj::XCScheme.new
scheme.configure_with_targets(app, nil, launch_target: true)
scheme.save_as(proj.path, 'App', true)

# ---- storyboard: use our view controller (registers the widget plugin, sets the audio mode)
sb = File.join(ROOT, 'App/Base.lproj/Main.storyboard')
txt = File.read(sb)
txt = txt.sub('customClass="CAPBridgeViewController" customModule="Capacitor"',
              'customClass="BoatsViewController" customModule="App" customModuleProvider="target"')
File.write(sb, txt)
puts 'Wired: App (iPhone, iOS 17) + BoatsWidgets extension.'
