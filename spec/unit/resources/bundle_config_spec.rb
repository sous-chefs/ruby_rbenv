# frozen_string_literal: true

require 'spec_helper'

describe 'rbenv_bundle_config' do
  step_into :rbenv_bundle_config
  platform 'ubuntu', '24.04'

  context 'project settings' do
    recipe do
      rbenv_bundle_config '/srv/app' do
        user 'deploy'
        settings 'path' => 'vendor/bundle', 'build.pg' => '--with-pg-config=/bin/pg_config', 'jobs' => 4, 'frozen' => true
      end
    end

    it { is_expected.to create_directory('/srv/app/.bundle').with(owner: 'deploy', mode: '0700') }

    it 'serializes canonical Bundler keys with stable ordering' do
      expected = <<~YAML
        ---
        BUNDLE_BUILD__PG: "--with-pg-config=/bin/pg_config"
        BUNDLE_FROZEN: "true"
        BUNDLE_JOBS: "4"
        BUNDLE_PATH: "vendor/bundle"
      YAML
      is_expected.to create_file('/srv/app/.bundle/config').with(owner: 'deploy', mode: '0600', content: expected, backup: false, sensitive: true)
    end
  end

  context 'removal' do
    recipe do
      rbenv_bundle_config '/srv/app' do
        action :delete
      end
    end

    it { is_expected.to delete_file('/srv/app/.bundle/config') }
    it { is_expected.not_to delete_directory('/srv/app/.bundle') }
  end

  context 'ambiguous setting' do
    recipe do
      rbenv_bundle_config '/srv/app' do
        settings 'build__pg' => '--with-pg-config=/bin/pg_config'
      end
    end

    it { expect { chef_run }.to raise_error(ArgumentError, /canonical Bundler/) }
  end
end
