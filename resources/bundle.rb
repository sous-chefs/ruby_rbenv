# frozen_string_literal: true

provides :rbenv_bundle
unified_mode true
use '_partial/_common'

property :project, String, name_property: true, regex: %r{\A/}
property :rbenv_version, String, required: true
property :bundler_version, [String, Symbol], default: :lockfile
property :local, [true, false], default: false
property :timeout, Integer, default: 900

action :install do
  Chef::Rbenv::Project.validate_target(new_resource.root_path, new_resource.rbenv_version, new_resource.user)
  selected = Chef::Rbenv::Project.bundler_version(new_resource.project, new_resource.bundler_version)
  if selected && !new_resource.local
    rbenv_gem 'bundler' do
      version selected
      rbenv_version new_resource.rbenv_version
      root_path new_resource.root_path
      user new_resource.user if new_resource.user
    end
  end

  bin = ::File.join(new_resource.root_path, 'versions', new_resource.rbenv_version, 'bin')
  env = {
    'RBENV_ROOT' => new_resource.root_path,
    'RBENV_VERSION' => new_resource.rbenv_version,
    'PATH' => "#{bin}:#{ENV['PATH']}",
    'BUNDLE_GEMFILE' => ::File.join(new_resource.project, 'Gemfile'),
    'BUNDLE_APP_CONFIG' => ::File.join(new_resource.project, '.bundle'),
  }
  env['HOME'] = ::File.expand_path("~#{new_resource.user}") if new_resource.user
  args = [::File.join(bin, 'bundle')]
  args << "_#{selected}_" if selected
  install = args + ['install']
  install << '--local' if new_resource.local
  check_options = { cwd: new_resource.project, environment: env, timeout: new_resource.timeout }
  check_options[:user] = new_resource.user if new_resource.user
  lock = ::File.join(new_resource.project, 'Gemfile.lock')

  execute "bundle install #{new_resource.project}" do
    command install
    cwd new_resource.project
    environment env
    user new_resource.user if new_resource.user
    timeout new_resource.timeout
    sensitive true
    not_if { ::File.file?(lock) && shell_out(*args, 'check', '--dry-run', **check_options).exitstatus == 0 }
  end
end
