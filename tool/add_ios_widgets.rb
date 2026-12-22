# Adds the widget extension target to the Xcode project. Safe to run twice.
#   GEM_HOME=$(brew --prefix cocoapods)/libexec ruby tool/add_ios_widgets.rb
require 'xcodeproj'
project = Xcodeproj::Project.open('ios/Runner.xcodeproj')
exit if project.targets.any? { |t| t.name == 'BayanWidgets' }
app = project.targets.find { |t| t.name == 'Runner' }
ext = project.new_target(:app_extension, 'BayanWidgets', :ios, '15.0', project.products_group, :swift)
group = project.main_group.new_group('BayanWidgets', 'BayanWidgets')
ext.add_file_references([group.new_file('BayanWidgets.swift')])
strings = group.new_variant_group('Localizable.strings')
%w[en ar].each { |l| f = strings.new_file("#{l}.lproj/Localizable.strings"); f.name = l }
ext.add_resources([group.new_file('Assets.xcassets'), strings])
%w[Info.plist BayanWidgets.entitlements].each { |f| group.new_file(f) }
%w[WidgetKit SwiftUI].each { |f| ext.add_system_framework(f) }
flutter = project.files.select { |f| f.path.to_s.end_with?('.xcconfig') }
ext.build_configurations.each do |c|
  # Flutter's own file gives the version numbers
  c.base_configuration_reference = flutter.find { |f| f.path.end_with?('Generated.xcconfig') }
  c.build_settings.merge!(
    'PRODUCT_BUNDLE_IDENTIFIER' => 'app.bayan.bayan.widgets', 'INFOPLIST_FILE' => 'BayanWidgets/Info.plist', 'GENERATE_INFOPLIST_FILE' => 'NO',
    'CODE_SIGN_ENTITLEMENTS' => 'BayanWidgets/BayanWidgets.entitlements', 'SWIFT_VERSION' => '5.0', 'SKIP_INSTALL' => 'YES', 'TARGETED_DEVICE_FAMILY' => '1,2',
    'MARKETING_VERSION' => '$(FLUTTER_BUILD_NAME)', 'CURRENT_PROJECT_VERSION' => '$(FLUTTER_BUILD_NUMBER)', 'PRODUCT_NAME' => '$(TARGET_NAME)', 'CODE_SIGN_STYLE' => 'Automatic',
    'LD_RUNPATH_SEARCH_PATHS' => ['$(inherited)', '@executable_path/Frameworks', '@executable_path/../../Frameworks'], 'ASSETCATALOG_COMPILER_GENERATE_ASSET_SYMBOLS' => 'NO'
  )
end
app.build_configurations.each { |c| c.build_settings['CODE_SIGN_ENTITLEMENTS'] = 'Runner/Runner.entitlements' }
app.add_dependency(ext)
embed = app.new_copy_files_build_phase('Embed App Extensions')
embed.symbol_dst_subfolder_spec = :plug_ins
file = embed.add_file_reference(ext.product_reference)
file.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
# before "Thin Binary", or Xcode reports a cycle
app.build_phases.move(embed, app.build_phases.index { |p| p.display_name == 'Thin Binary' })
project.root_object.known_regions |= ['ar']
project.save
puts 'added'
