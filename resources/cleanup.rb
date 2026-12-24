# frozen_string_literal: true

provides :rbenv_cleanup
unified_mode true
use '_partial/_common'

property :candidates, Array, required: true
property :keep, Array, default: []
property :version_files, Array, default: []

action :report do
  record_plan
end

action :prune do
  plan = record_plan
  plan[:removable].each do |version|
    rbenv_remove version do
      user new_resource.user if new_resource.user
      root_path new_resource.root_path
      version_files new_resource.version_files
    end
  end
end

action_class do
  def record_plan
    inventory = Chef::Rbenv::VersionInventory.new(new_resource.root_path)
    plan = inventory.removal_plan(new_resource.candidates, keep: new_resource.keep, version_files: new_resource.version_files)
    Chef::Log.info("Ruby cleanup #{new_resource.name}: #{plan.inspect}")
    node.run_state[:rbenv_cleanup] ||= {}
    node.run_state[:rbenv_cleanup][new_resource.name] = plan
  end
end
