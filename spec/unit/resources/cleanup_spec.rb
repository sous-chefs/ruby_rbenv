# frozen_string_literal: true

require 'spec_helper'
require_relative '../../../libraries/version_inventory'

describe 'rbenv_cleanup' do
  step_into :rbenv_cleanup
  platform 'ubuntu', '24.04'

  let(:plan) { { removable: ['3.2.0'], protected: ['3.4.0'], skipped: ['3.1.0'] } }

  before do
    inventory = instance_double(Chef::Rbenv::VersionInventory)
    expect(Chef::Rbenv::VersionInventory).to receive(:new).with('/opt/rbenv').and_return(inventory)
    expect(inventory).to receive(:removal_plan).with(%w(3.1.0 3.2.0 3.4.0), keep: ['3.4.0'], version_files: ['/app/.ruby-version']).and_return(plan)
  end

  context 'by default' do
    recipe do
      rbenv_cleanup 'old' do
        root_path '/opt/rbenv'
        candidates %w(3.1.0 3.2.0 3.4.0)
        keep ['3.4.0']
        version_files ['/app/.ruby-version']
      end
    end

    it 'records the plan without removing anything' do
      expect(chef_run.node.run_state[:rbenv_cleanup]['old']).to eq(plan)
      is_expected.not_to remove_rbenv_remove('3.2.0')
      expect(chef_run.rbenv_cleanup('old')).not_to be_updated_by_last_action
    end
  end

  context 'with explicit pruning' do
    recipe do
      rbenv_cleanup 'old' do
        root_path '/opt/rbenv'
        user 'build'
        candidates %w(3.1.0 3.2.0 3.4.0)
        keep ['3.4.0']
        version_files ['/app/.ruby-version']
        action :prune
      end
    end

    it 'removes only eligible candidates' do
      is_expected.to remove_rbenv_remove('3.2.0').with(root_path: '/opt/rbenv', user: 'build', version_files: ['/app/.ruby-version'])
      is_expected.not_to remove_rbenv_remove('3.1.0')
      is_expected.not_to remove_rbenv_remove('3.4.0')
    end
  end
end
