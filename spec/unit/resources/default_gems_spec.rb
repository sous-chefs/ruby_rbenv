# frozen_string_literal: true

require 'spec_helper'

describe 'rbenv_default_gems' do
  step_into :rbenv_default_gems
  platform 'ubuntu', '24.04'

  context 'per-user gems' do
    recipe do
      rbenv_default_gems 'development' do
        rbenv_version '3.4.9'
        user 'developer'
        root_path '/opt/ruby'
        gems 'rake' => '13.3.0', 'debug' => :latest
      end
    end

    it { is_expected.to install_rbenv_gem('rake').with(version: '13.3.0', rbenv_version: '3.4.9', user: 'developer', root_path: '/opt/ruby') }
    it { is_expected.to install_rbenv_gem('debug').with(version: nil, rbenv_version: '3.4.9') }
  end

  context 'invalid gem name' do
    recipe do
      rbenv_default_gems 'development' do
        rbenv_version '3.4.9'
        root_path '/opt/ruby'
        gems 'rake' => '13.3.0', '--version' => :latest
      end
    end

    it { expect { chef_run }.to raise_error(ArgumentError, /Invalid gem name/) }
  end
end
