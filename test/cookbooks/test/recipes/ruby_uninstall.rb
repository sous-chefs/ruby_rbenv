# frozen_string_literal: true

system_version = '3.3.10'

# Make sure that Vagrant user is on the box for dokken
include_recipe 'test::dokken'

# System Install
rbenv_system_install 'system'

# Install system wide Ruby
rbenv_ruby system_version

# Set System global version
rbenv_global system_version

# Uninstall Ruby
rbenv_ruby system_version do
  rbenv_action 'uninstall'
end

# Exercise retirement of several versions without compiling extra Rubies.
%w(chef-selected chef-explicit chef-retired chef-kept).each do |version|
  directory "/usr/local/rbenv/versions/#{version}/bin" do
    recursive true
  end

  file "/usr/local/rbenv/versions/#{version}/bin/ruby" do
    content "#!/bin/sh\nexit 0\n"
    mode '0755'
  end
end

rbenv_global 'chef-selected'

rbenv_remove 'chef-explicit'

rbenv_cleanup 'preview' do
  candidates ['chef-kept']
end

rbenv_cleanup 'retired' do
  candidates %w(chef-selected chef-retired)
  action :prune
end

rbenv_inventory 'after cleanup'

file '/root/rbenv-inventory' do
  content lazy { node.run_state[:rbenv_inventory]['after cleanup'][:installed].join("\n") }
  mode '0600'
end

file '/usr/local/rbenv/versions/chef-selected/bin/chef-smoke' do
  content "#!/bin/sh\necho installed\n"
  mode '0755'
end

rbenv_rehash 'sync new executable' do
  action :sync
end

rbenv_rehash 'sync unchanged executable' do
  action :sync
end
