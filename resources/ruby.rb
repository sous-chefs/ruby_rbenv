# frozen_string_literal: true

#
# Cookbook:: ruby_rbenv
# Resource:: ruby
#
# Author:: Fletcher Nichol <fnichol@nichol.ca>
# Author:: Dan Webb <dan.webb@damacus.io>
#
# Copyright:: 2011-2018, Fletcher Nichol
# Copyright:: 2017-2021, Dan Webb
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
provides :rbenv_ruby
unified_mode true
use '_partial/_common'

property :version,
        String,
        name_property: true,
        description: 'Ruby version to install.'

property :environment,
        Hash,
        description: 'Environment to pass to the Ruby script.'

property :rbenv_action,
        String,
        default: 'install',
        description: 'Action to pass to rbenv.'

property :verbose,
        [true, false],
        default: false,
        description: 'Build Ruby with verbose output.'

property :ruby_build_git_url,
        String,
        default: 'https://github.com/rbenv/ruby-build.git',
        description: 'Git URL for Ruby build.'

property :ruby_build_git_ref, String
property :build_timeout, Integer, callbacks: { 'must be positive' => proc(&:positive?) }
property :install_dependencies, [true, false], default: true
property :manage_ruby_build, [true, false], default: true

path_pattern = %r{\A(?:/(?!\.{1,2}(?:/|\z))[\w.+-]+)+\z}
property :version_file, String, regex: path_pattern
property :cache_path, String, regex: path_pattern
property :definitions_path, String, regex: path_pattern

option_list = {
  'must contain individual build options' => lambda do |arguments|
    arguments.all? { |argument| argument.is_a?(String) && argument.match?(%r{\A[\w./+=,:@-]+\z}) }
  end,
}
property :configure_options, Array, callbacks: option_list
property :make_options, Array, callbacks: option_list

action :install do
  build_version = resolved_version
  build_env = build_environment(build_version)

  Chef::Log.fatal('Rubinius not supported by this cookbook') if build_version =~ /rbx/

  install_start = Time.now

  Chef::Log.info("Building Ruby #{build_version}, this could take a while...")

  rbenv_plugin 'ruby-build' do
    git_url new_resource.ruby_build_git_url
    git_ref new_resource.ruby_build_git_ref if new_resource.ruby_build_git_ref
    only_if { new_resource.manage_ruby_build }
    user new_resource.user if new_resource.user
    root_path new_resource.root_path
  end

  install_ruby_dependencies if new_resource.install_dependencies && new_resource.rbenv_action != 'uninstall'

  if new_resource.cache_path && new_resource.rbenv_action == 'install'
    directory new_resource.cache_path do
      recursive true
      owner new_resource.user || 'root'
      mode '0750'
      not_if { ::File.directory?(new_resource.cache_path) }
    end
  end

  command = %(rbenv #{new_resource.rbenv_action})
  # From `rbenv help uninstall`:
  # -f  Attempt to remove the specified version without prompting
  #     for confirmation. If the version does not exist, do not
  #     display an error message.
  command << ' -f' if new_resource.rbenv_action == 'uninstall'
  command << " #{build_version}"
  command << ' --verbose' if new_resource.verbose

  rbenv_script "#{command} #{which_rbenv}" do
    code command
    timeout new_resource.build_timeout if new_resource.build_timeout
    user new_resource.user if new_resource.user
    root_path new_resource.root_path
    environment build_env unless build_env.empty?
    action :run
    live_stream true if new_resource.verbose
    not_if { new_resource.rbenv_action == 'uninstall' ? !ruby_installed?(build_version) : ruby_installed?(build_version) }
  end

  log_message = new_resource.to_s
  log_message << if new_resource.rbenv_action == 'uninstall'
                   ' uninstalled'
                 else
                   " build time was #{(Time.now - install_start) / 60.0} minutes"
                 end
  Chef::Log.info(log_message)

  # TODO: If there is no more Ruby installed on the system, the `version` file
  # of rbenv still contains a version number which results in a warning. See
  # this issue and comment for more details:
  # https://github.com/rbenv/rbenv/pull/848#issuecomment-413857386
end

action_class do
  include Chef::Rbenv::Helpers
  include Chef::Rbenv::PackageDeps

  def resolved_version
    version = new_resource.version
    if new_resource.version_file
      raise ArgumentError, 'version_file is only supported for installation' unless new_resource.rbenv_action == 'install'

      version = ::File.read(new_resource.version_file).strip
    end
    unless version.match?(/\A[a-zA-Z0-9][a-zA-Z0-9_.+-]*\z/) && version != 'system'
      raise ArgumentError, 'Expected a single Ruby version or build definition name'
    end

    version
  end

  def build_environment(version)
    env = (new_resource.environment || {}).transform_keys(&:to_s)
    return env unless new_resource.rbenv_action == 'install'

    env['RUBY_CONFIGURE_OPTS'] = new_resource.configure_options.join(' ') if new_resource.configure_options
    env['MAKE_OPTS'] = new_resource.make_options.join(' ') if new_resource.make_options
    env['RUBY_BUILD_CACHE_PATH'] = new_resource.cache_path if new_resource.cache_path
    if new_resource.definitions_path
      definition = ::File.join(new_resource.definitions_path, version)
      raise ArgumentError, "Missing Ruby build definition #{definition}" unless ::File.file?(definition)

      env['RUBY_BUILD_DEFINITIONS'] = new_resource.definitions_path
    end
    env
  end
end
