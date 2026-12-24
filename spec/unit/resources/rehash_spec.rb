# frozen_string_literal: true

require 'spec_helper'
require_relative '../../../libraries/version_inventory'

describe 'rbenv_rehash' do
  step_into :rbenv_rehash
  platform 'ubuntu', '24.04'

  context 'with system install' do
    recipe do
      rbenv_rehash 'system' do
        root_path '/usr/local/rbenv'
      end
    end

    it { is_expected.to run_rbenv_script('rbenv rehash (system)') }
  end

  context 'with user install' do
    recipe do
      rbenv_rehash 'rehash' do
        user 'vagrant'
        root_path '/home/vagrant/.rbenv'
      end
    end

    it { is_expected.to run_rbenv_script('rbenv rehash (vagrant)') }
  end

  context 'when synchronising shims' do
    recipe do
      rbenv_rehash 'tools' do
        root_path '/opt/rbenv'
        additional_shims ['plugin']
        action :sync
      end
    end

    let(:inventory) { instance_double(Chef::Rbenv::VersionInventory) }

    before do
      expect(Chef::Rbenv::VersionInventory).to receive(:new).with('/opt/rbenv').and_return(inventory)
    end

    it 'rehashes when command names change' do
      expect(inventory).to receive(:shims_changed?).with(['plugin']).and_return(true)
      is_expected.to run_execute('Synchronise rbenv shims in /opt/rbenv').with(command: %w(/opt/rbenv/bin/rbenv rehash))
    end

    it 'skips a matching installation' do
      expect(inventory).to receive(:shims_changed?).with(['plugin']).and_return(false)
      is_expected.not_to run_execute('Synchronise rbenv shims in /opt/rbenv')
    end
  end
end
