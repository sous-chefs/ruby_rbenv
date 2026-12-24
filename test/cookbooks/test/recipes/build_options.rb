# frozen_string_literal: true

apt_update if platform_family?('debian')
package 'ruby'

rbenv_system_install 'system' do
  update_rbenv false
end

directory '/opt/ruby-definitions'
file '/opt/ruby-definitions/distro-ruby' do
  # A trusted custom definition exposes the distro interpreter through rbenv.
  content <<~'SH'
    mkdir -p "$PREFIX_PATH/bin"
    ln -s /usr/bin/ruby "$PREFIX_PATH/bin/ruby"
    printf '%s\n' "$RUBY_CONFIGURE_OPTS" "$MAKE_OPTS" "$RUBY_BUILD_CACHE_PATH" > "$PREFIX_PATH/build-settings"
  SH
end

file '/opt/.ruby-version' do
  content "distro-ruby\n"
end

rbenv_ruby 'project' do
  version_file '/opt/.ruby-version'
  configure_options %w(--disable-install-doc --enable-shared)
  make_options %w(-j2)
  cache_path '/var/cache/ruby-build'
  definitions_path '/opt/ruby-definitions'
  install_dependencies false
end
