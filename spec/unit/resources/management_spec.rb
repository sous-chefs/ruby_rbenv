# frozen_string_literal: true

require 'spec_helper'

describe 'rbenv management' do
  platform 'ubuntu', '24.04'
  step_into :rbenv_script, :rbenv_plugin, :rbenv_global, :rbenv_ruby

  context 'with controller scripts' do
    recipe do
      rbenv_script 'build' do
        code 'ruby -v'
        root_path '/opt/rbenv'
        path ['/opt/tool/bin']
        user 'root'
        environment 'HOME' => '/srv/home', 'PATH' => '/sbin'
        sensitive true
        returns 2
      end
      rbenv_script 'empty' do
        code 'true'
        root_path '/opt/rbenv'
        path []
        environment 'PATH' => '/usr/bin'
      end
    end
    it 'keeps the explicit environment and protects script output' do
      is_expected.to run_bash('build').with(environment: hash_including('HOME' => '/srv/home', 'PATH' => '/opt/tool/bin:/sbin'), sensitive: true)
      expect(Array(chef_run.bash('build').returns)).to eq([2])
    end
    it { is_expected.to run_bash('empty').with(environment: hash_including('PATH' => '/usr/bin')) }
  end

  context 'with a custom plugin' do
    recipe do
      rbenv_plugin 'example' do
        root_path '/opt/rbenv'
        git_url 'https://example.org/plugin.git'
        git_depth 1
        git_timeout 180
        group 'developers'
        enable_submodules true
      end
    end
    it { is_expected.to sync_git('Install example plugin').with(depth: 1, timeout: 180, group: 'developers', enable_submodules: true) }
  end

  context 'retiring plugins' do
    recipe do
      rbenv_plugin 'old' do
        root_path '/opt/rbenv'
        action :remove
      end
      rbenv_global 'old' do
        root_path '/opt/rbenv'
        action :delete
      end
    end
    it { is_expected.to delete_directory('/opt/rbenv/plugins/old') }
    it { is_expected.to delete_file('/opt/rbenv/version') }
  end

  context 'with multiple global versions' do
    recipe do
      rbenv_global 'developers' do
        root_path '/opt/rbenv'
        rbenv_version %w(3.4.9 system)
      end
    end
    it { is_expected.to run_bash('globals (system)').with(code: /rbenv global 3.4.9 system/) }
  end

  context 'with a custom build' do
    recipe do
      rbenv_ruby '3.4.9' do
        root_path '/opt/rbenv'
        ruby_build_git_ref 'v20260101'
        build_timeout 3600
        install_dependencies false
      end
    end
    it { is_expected.to sync_git('Install ruby-build plugin').with(reference: 'v20260101') }
    it { is_expected.to run_bash('rbenv install 3.4.9 (system)').with(timeout: 3600) }
    it { is_expected.not_to install_package('gcc') }
  end

  context 'with a preinstalled ruby-build' do
    recipe do
      rbenv_ruby '3.4.9' do
        root_path '/opt/rbenv'
        manage_ruby_build false
      end
    end
    it { is_expected.not_to sync_git('Install ruby-build plugin') }
  end
end
