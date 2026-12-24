# frozen_string_literal: true

describe directory('/var/cache/ruby-build') do
  it { should exist }
  its('mode') { should cmp '0750' }
end

describe file('/usr/local/rbenv/versions/distro-ruby/build-settings') do
  its('content') { should eq "--disable-install-doc --enable-shared\n-j2\n/var/cache/ruby-build\n" }
end

describe command('RBENV_ROOT=/usr/local/rbenv RBENV_VERSION=distro-ruby /usr/local/rbenv/bin/rbenv exec ruby --version') do
  its('exit_status') { should eq 0 }
  its('stdout') { should match(/^ruby /) }
end
