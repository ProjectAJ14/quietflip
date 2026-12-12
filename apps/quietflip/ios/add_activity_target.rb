#!/usr/bin/env ruby
# Adds the QuietflipActivity widget extension (the Live Activity's views) to
# Runner.xcodeproj and embeds it in Runner. Run once, from anywhere:
#
#   gem install xcodeproj   # 1.27.0 was used
#   ruby apps/quietflip/ios/add_activity_target.rb
#
# To regenerate the target, restore the project first
# (`git checkout <commit before the target> -- Runner.xcodeproj/project.pbxproj`).
require 'xcodeproj'

NAME = 'QuietflipActivity'
project = Xcodeproj::Project.open(File.join(__dir__, 'Runner.xcodeproj'))
abort "#{NAME} is already in the project" if project.targets.any? { |t| t.name == NAME }
runner = project.targets.find { |t| t.name == 'Runner' }

target = project.new_target(:app_extension, NAME, :ios, '16.2', nil, :swift)
# new_target links Foundation by a path into one SDK version; Swift links
# what the sources import by itself.
target.frameworks_build_phase.clear
project.frameworks_group['iOS']&.remove_from_project

group = project.main_group.new_group(NAME, NAME)
config = group.new_file('Config.xcconfig')
group.new_file('Info.plist')
# The activity's data type and its layout decisions are the plugin's own
# files and the digit font is the design system's: referenced where they
# live, never copied.
plugin = '../../../../plugins/live_activity/ios/live_activity/Sources/live_activity'
sources = [
  group.new_file('QuietflipActivity.swift'),
  group.new_file("#{plugin}/RunningActivityAttributes.swift"),
  group.new_file("#{plugin}/RunningActivityLayout.swift"),
]
font = group.new_file('../../../../packages/design_system/assets/google_fonts/BarlowCondensed-Bold.ttf')
target.add_file_references(sources)
target.add_resources([font])

target.build_configurations.each do |configuration|
  # Brings in FLUTTER_BUILD_NAME / FLUTTER_BUILD_NUMBER for Info.plist.
  configuration.base_configuration_reference = config
  configuration.build_settings.merge!(
    'PRODUCT_BUNDLE_IDENTIFIER' => 'live.iajaykumar.quietflip.activity',
    'PRODUCT_NAME' => '$(TARGET_NAME)',
    'INFOPLIST_FILE' => "#{NAME}/Info.plist",
    'GENERATE_INFOPLIST_FILE' => 'NO',
    'CODE_SIGN_STYLE' => 'Automatic',
    'DEVELOPMENT_TEAM' => 'QAL4T5U87S',
    'IPHONEOS_DEPLOYMENT_TARGET' => '16.2',
    'SWIFT_VERSION' => '5.0',
    'TARGETED_DEVICE_FAMILY' => '1,2',
    'SKIP_INSTALL' => 'YES',
    'LD_RUNPATH_SEARCH_PATHS' => '$(inherited) @executable_path/Frameworks @executable_path/../../Frameworks',
  )
end

runner.add_dependency(target)
embed = runner.new_copy_files_build_phase('Embed Foundation Extensions')
embed.symbol_dst_subfolder_spec = :plug_ins
embed.add_file_reference(target.product_reference).settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
# Before Flutter's "Thin Binary" script, or Xcode reports a dependency cycle.
thin = runner.build_phases.index { |phase| phase.display_name == 'Thin Binary' }
abort 'Runner has no "Thin Binary" phase' unless thin
runner.build_phases.move(embed, thin)

project.save
puts "Added #{NAME}"
