# frozen_string_literal: true

#
# Cookbook:: ruby_rbenv
# Resource:: plugin
#
# Author:: Dan Webb <dan.webb@damacus.io>
#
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
provides :rbenv_plugin
unified_mode true
use '_partial/_common'

property :git_url,
        String,
        required: [:install],
        description: 'Git URL to download the plugin from'

property :git_ref,
        String,
        default: 'master',
        description: 'Git reference to download, can be a SHA, tag or branch name'

property :git_depth, Integer, callbacks: { 'must be positive' => proc(&:positive?) }
property :git_timeout, Integer, callbacks: { 'must be positive' => proc(&:positive?) }
property :enable_submodules, [true, false], default: false
property :group, String

# https://github.com/rbenv/rbenv/wiki/Plugins
action :install do
  # If we pass in a username, we then to a plugin install to the users home_dir
  # See chef_rbenv_script_helpers.rb for root_path
  git "Install #{new_resource.name} plugin" do
    destination ::File.join(new_resource.root_path, 'plugins', new_resource.name)
    repository new_resource.git_url
    reference new_resource.git_ref
    user new_resource.user if new_resource.user
    group new_resource.group if new_resource.group
    depth new_resource.git_depth if new_resource.git_depth
    timeout new_resource.git_timeout if new_resource.git_timeout
    enable_submodules new_resource.enable_submodules
    action :sync
  end
end

action :remove do
  raise ArgumentError, 'Expected a plugin directory name' unless new_resource.name.match?(/\A[\w+-][\w.+-]*\z/)

  directory ::File.join(new_resource.root_path, 'plugins', new_resource.name) do
    recursive true
    action :delete
  end
end

action_class do
  include Chef::Rbenv::Helpers
end
