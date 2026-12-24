# frozen_string_literal: true

global_system_ruby = '3.3.10'

control 'Ruby uninstall' do
  title 'Ruby should be uninstalled'

  desc "#{global_system_ruby} should be uninstalled"
  describe bash('source /etc/profile.d/rbenv.sh && rbenv versions --bare') do
    its('exit_status') { should eq 0 }
    its('stdout') { should_not match(/#{Regexp.quote(global_system_ruby)}/) }
  end
end

control 'Ruby version retirement' do
  describe file('/root/rbenv-inventory') do
    its('content') { should eq "chef-kept\nchef-selected" }
  end

  %w(chef-explicit chef-retired).each do |version|
    describe directory("/usr/local/rbenv/versions/#{version}") do
      it { should_not exist }
    end
  end

  describe command('/usr/local/rbenv/shims/chef-smoke') do
    its('exit_status') { should eq 0 }
    its('stdout') { should eq "installed\n" }
  end
end
