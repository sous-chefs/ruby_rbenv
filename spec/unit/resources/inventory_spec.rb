# frozen_string_literal: true

require 'spec_helper'

describe 'rbenv_inventory' do
  step_into :rbenv_inventory
  platform 'ubuntu', '24.04'

  recipe do
    rbenv_inventory 'build' do
      root_path '/opt/rbenv-fixture'
    end
  end

  it 'publishes an empty installation in run_state without updating the node' do
    expect(chef_run.node.run_state[:rbenv_inventory]['build']).to eq(
      root: '/opt/rbenv-fixture', installed: [], linked: [], global: []
    )
    expect(chef_run.rbenv_inventory('build')).not_to be_updated_by_last_action
  end
end
