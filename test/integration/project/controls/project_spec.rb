# frozen_string_literal: true

describe file('/srv/app/result') do
  its('content') { should eq '$HOME' }
end

describe command("bash -c 'source /etc/profile.d/rbenv-app.sh && cd /srv/app && rbenv version-name'") do
  its('exit_status') { should eq 0 }
  its('stdout') { should eq "system\n" }
end
