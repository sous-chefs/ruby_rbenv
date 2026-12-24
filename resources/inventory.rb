# frozen_string_literal: true

provides :rbenv_inventory
unified_mode true
use '_partial/_common'

action :read do
  inventory = Chef::Rbenv::VersionInventory.new(new_resource.root_path)
  node.run_state[:rbenv_inventory] ||= {}
  node.run_state[:rbenv_inventory][new_resource.name] = inventory.snapshot
end
