# frozen_string_literal: true

#
# Cookbook:: ruby_rbenv
# Resource:: rehash
#
# Author:: Fletcher Nichol <fnichol@nichol.ca>
# Author:: Dan Webb <dan.webb.damacus.io>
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
provides :rbenv_rehash
unified_mode true
use '_partial/_common'

property :additional_shims, Array, default: []

action :run do
  rbenv_script "rbenv rehash #{which_rbenv}" do
    code %(rbenv rehash)
    user new_resource.user if new_resource.user
    root_path new_resource.root_path
    action :run
  end
end

action :sync do
  root = new_resource.root_path
  inventory = Chef::Rbenv::VersionInventory.new(root)
  if inventory.shims_changed?(new_resource.additional_shims)
    env = { 'RBENV_ROOT' => root }
    env['HOME'] = ::File.expand_path("~#{new_resource.user}") if new_resource.user

    execute "Synchronise rbenv shims in #{root}" do
      command [::File.join(root, 'bin', 'rbenv'), 'rehash']
      user new_resource.user if new_resource.user
      environment env
    end
  end
end

action_class do
  include Chef::Rbenv::Helpers
end
