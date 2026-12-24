# frozen_string_literal: true

provides :rbenv_remove
unified_mode true
use '_partial/_common'

property :version, String, name_property: true
property :version_files, Array, default: []

action :remove do
  root = new_resource.root_path
  version = new_resource.version
  inventory = Chef::Rbenv::VersionInventory.new(root)
  plan = inventory.removal_plan([version], version_files: new_resource.version_files)
  raise ArgumentError, "Ruby #{version} is still selected or linked" unless plan[:protected].empty?

  if plan[:removable].include?(version)
    env = { 'RBENV_ROOT' => root }
    env['HOME'] = ::File.expand_path("~#{new_resource.user}") if new_resource.user

    execute "Remove Ruby #{version} from #{root}" do
      command [::File.join(root, 'bin', 'rbenv'), 'uninstall', '--force', version]
      user new_resource.user if new_resource.user
      environment env
    end
  end
end
