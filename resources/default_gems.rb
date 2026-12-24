# frozen_string_literal: true

provides :rbenv_default_gems
unified_mode true
use '_partial/_common'

property :rbenv_version, String, required: true
property :gems, Hash, required: true

action :install do
  Chef::Rbenv::Project.validate_target(new_resource.root_path, new_resource.rbenv_version, new_resource.user)
  Chef::Rbenv::Project.default_gems(new_resource.gems).each do |gem_name, requested|
    rbenv_gem gem_name do
      root_path new_resource.root_path
      user new_resource.user if new_resource.user
      rbenv_version new_resource.rbenv_version
      version requested if requested
    end
  end
end
