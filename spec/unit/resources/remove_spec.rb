# frozen_string_literal: true

require 'spec_helper'
require_relative '../../../libraries/version_inventory'

describe 'rbenv_remove' do
  step_into :rbenv_remove
  platform 'ubuntu', '24.04'

  recipe do
    rbenv_remove '3.2.0' do
      root_path '/opt/rbenv'
    end
  end

  let(:inventory) { instance_double(Chef::Rbenv::VersionInventory) }

  before do
    allow(Chef::Rbenv::VersionInventory).to receive(:new).with('/opt/rbenv').and_return(inventory)
  end

  it 'removes only an eligible Ruby through the selected installation' do
    expect(inventory).to receive(:removal_plan).with(['3.2.0'], version_files: []).and_return(removable: ['3.2.0'], protected: [])
    is_expected.to run_execute('Remove Ruby 3.2.0 from /opt/rbenv').with(
      command: %w(/opt/rbenv/bin/rbenv uninstall --force 3.2.0), environment: { 'RBENV_ROOT' => '/opt/rbenv' }
    )
  end

  it 'refuses a selected version' do
    allow(inventory).to receive(:removal_plan).and_return(protected: ['3.2.0'])
    expect { chef_run }.to raise_error(ArgumentError, /still selected/)
  end

  it 'leaves missing versions alone' do
    allow(inventory).to receive(:removal_plan).and_return(protected: [], removable: [])
    is_expected.not_to run_execute('Remove Ruby 3.2.0 from /opt/rbenv')
  end
end
