# frozen_string_literal: true

provides :rbenv_bundle_config
unified_mode true

property :project, String, name_property: true, regex: %r{\A/}
property :settings, Hash, required: [:create], sensitive: true
property :user, String, default: 'root'
property :group, String

action :create do
  contents = Chef::Rbenv::Project.config(new_resource.settings)
  config_dir = ::File.join(new_resource.project, '.bundle')
  directory config_dir do
    owner new_resource.user
    group new_resource.group if new_resource.group
    mode '0700'
  end

  file ::File.join(config_dir, 'config') do
    owner new_resource.user
    group new_resource.group if new_resource.group
    mode '0600'
    backup false
    sensitive true
    content contents
  end
end

action :delete do
  file ::File.join(new_resource.project, '.bundle', 'config') do
    backup false
    sensitive true
    action :delete
  end
end
