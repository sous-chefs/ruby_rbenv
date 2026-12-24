# frozen_string_literal: true

require 'spec_helper'
require_relative '../../../libraries/project'

describe 'rbenv_bundle' do
  step_into :rbenv_bundle
  platform 'ubuntu', '24.04'

  context 'with a locked project' do
    before do
      allow(File).to receive(:readlines).and_call_original
      allow(File).to receive(:readlines).with('/srv/my app/Gemfile.lock', chomp: true).and_return(['GEM', '', 'BUNDLED WITH', '   2.6.2'])
      allow(File).to receive(:expand_path).and_call_original
      allow(File).to receive(:expand_path).with('~deploy').and_return('/home/deploy')
    end

    recipe do
      rbenv_bundle '/srv/my app' do
        root_path '/opt/rbenv'
        user 'deploy'
        rbenv_version '3.4.9'
      end
    end

    it 'ensures the lockfile Bundler is installed for the selected Ruby' do
      is_expected.to install_rbenv_gem('bundler').with(version: '2.6.2', rbenv_version: '3.4.9', root_path: '/opt/rbenv', user: 'deploy')
    end

    it 'executes the pinned version as the project user' do
      is_expected.to run_execute('bundle install /srv/my app').with(
        command: %w(/opt/rbenv/versions/3.4.9/bin/bundle _2.6.2_ install),
        cwd: '/srv/my app', user: 'deploy', sensitive: true,
        environment: hash_including('HOME' => '/home/deploy', 'BUNDLE_GEMFILE' => '/srv/my app/Gemfile', 'RBENV_VERSION' => '3.4.9')
      )
    end
  end

  context 'offline mode' do
    recipe do
      rbenv_bundle '/srv/app' do
        root_path '/opt/rbenv'
        rbenv_version '3.4.9'
        bundler_version :installed
        local true
      end
    end

    it { is_expected.not_to install_rbenv_gem('bundler') }
    it { is_expected.to run_execute('bundle install /srv/app').with(command: %w(/opt/rbenv/versions/3.4.9/bin/bundle install --local)) }
  end
end

describe Chef::Rbenv::Project do
  it 'does not accept a malformed or ambiguous Bundler version' do
    allow(File).to receive(:readlines).and_call_original
    allow(File).to receive(:readlines).with('/app/Gemfile.lock', chomp: true).and_return(['BUNDLED WITH', '   2.3.4', 'BUNDLED WITH', '   2.3.5'])
    expect { described_class.bundler_version('/app', :lockfile) }.to raise_error(ArgumentError, /BUNDLED WITH/)
    expect { described_class.bundler_version('/app', '2.3.4 --extra') }.to raise_error(ArgumentError, /exact gem version/)
  end

  it 'rejects unsafe Ruby identifiers and root paths' do
    expect { described_class.validate_target('/opt/rbenv', '../system', nil) }.to raise_error(ArgumentError, /rbenv_version/)
    expect { described_class.validate_target('/opt/rbenv;other', '3.3.0', nil) }.to raise_error(ArgumentError, /root_path/)
  end
end
