# frozen_string_literal: true

apt_update
package %w(ruby git)

rbenv_system_install 'system' do
  update_rbenv false
end

directory '/srv/app'
rbenv_local '/srv/app' do
  version 'system'
end

rbenv_shell '/etc/profile.d/rbenv-app.sh'

rbenv_exec 'run project Ruby' do
  cwd '/srv/app'
  argv ['ruby', '-e', 'File.write("result", ARGV.fetch(0))', '$HOME']
  creates '/srv/app/result'
end
