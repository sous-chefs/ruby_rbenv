# frozen_string_literal: true

control 'bundle-project' do
  describe file('/srv/bundle-project/.bundle/config') do
    its('mode') { should cmp '0600' }
    its('content') { should match(/BUNDLE_FROZEN: "true"/) }
  end

  describe command('cd /srv/bundle-project && RBENV_ROOT=/opt/rbenv RBENV_VERSION=distro rbenv exec bundle check') do
    its('exit_status') { should eq 0 }
  end

  describe command('cd /srv/bundle-project && bundle show project-fixture') do
    its('stdout') { should match(%r{/vendor/bundle/.*/project-fixture-1.0.0}) }
  end
end
