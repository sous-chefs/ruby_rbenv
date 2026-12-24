# frozen_string_literal: true

require 'spec_helper'

describe 'rbenv project resources' do
  platform 'debian', '12'
  step_into :rbenv_exec, :rbenv_local, :rbenv_shell

  context 'project configuration' do
    recipe do
      rbenv_local '/srv/app' do
        version '3.4.2'
      end
      rbenv_shell '/etc/profile.d/dev.sh' do
        root_path '/opt/rbenv'
        shell 'bash'
      end
      rbenv_exec 'show version' do
        root_path '/opt/rbenv'
        argv ['ruby', '-e', 'puts "$HOME"']
        cwd '/srv/app'
        creates '/srv/app/result'
      end
    end

    it 'sets a project version' do
      expect(chef_run).to create_file('/srv/app/.ruby-version').with(content: "3.4.2\n")
    end

    it 'uses arguments without shell expansion' do
      expect(chef_run).to run_execute('show version').with(command: ['/opt/rbenv/bin/rbenv', 'exec', 'ruby', '-e', 'puts "$HOME"'],
                                                           cwd: '/srv/app', creates: '/srv/app/result')
    end

    it 'configures a dedicated shell fragment' do
      expect(chef_run).to render_file('/etc/profile.d/dev.sh').with_content('rbenv init - bash')
    end
  end

  context 'multiple local versions' do
    recipe { rbenv_local('/srv/app') { version %w(3.3.1 3.4.2) } }

    it 'rejects versions rbenv would ignore' do
      expect { chef_run }.to raise_error(Chef::Exceptions::ValidationFailed)
    end
  end

  context 'deletion' do
    recipe do
      rbenv_local('/srv/app') { action :delete }
      rbenv_shell('/etc/profile.d/dev.sh') { action :delete }
    end

    it 'needs no installation' do
      expect(chef_run).to delete_file('/srv/app/.ruby-version')
      expect(chef_run).to delete_file('/etc/profile.d/dev.sh')
    end
  end
end
