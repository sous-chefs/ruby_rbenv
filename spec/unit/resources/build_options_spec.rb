# frozen_string_literal: true

require 'spec_helper'

describe 'rbenv_ruby build settings' do
  step_into :rbenv_ruby
  platform 'ubuntu', '24.04'

  context 'reading a version at converge time' do
    recipe do
      rbenv_ruby 'shop' do
        version_file '/srv/shop/.ruby-version'
        root_path '/usr/local/rbenv'
        install_dependencies false
        manage_ruby_build false
      end
    end

    before do
      allow(File).to receive(:read).and_call_original
      allow(File).to receive(:read).with('/srv/shop/.ruby-version').and_return("3.4.9\n")
    end

    it { is_expected.to run_rbenv_script('rbenv install 3.4.9 (system)') }

    it 'tests the version from the file when deciding whether to build' do
      allow(File).to receive(:directory?).and_call_original
      allow(File).to receive(:directory?).with('/usr/local/rbenv/versions/3.4.9').and_return(true)
      expect(chef_run).not_to run_rbenv_script('rbenv install 3.4.9 (system)')
    end

    ["3.4.9\n3.3.9", '../other', 'system', '-f', ''].each do |bad|
      it "rejects #{bad.inspect} as a build name" do
        allow(File).to receive(:read).with('/srv/shop/.ruby-version').and_return(bad)
        expect { chef_run }.to raise_error(ArgumentError, /single Ruby version/)
      end
    end
  end

  context 'with build settings' do
    recipe do
      rbenv_ruby 'shop-ruby' do
        root_path '/home/worker/.rbenv'
        user 'worker'
        environment 'CFLAGS' => '-O2', 'MAKE_OPTS' => '-j8'
        configure_options %w(--disable-install-doc --enable-shared)
        make_options %w(-j2)
        cache_path '/home/worker/cache'
        definitions_path '/home/worker/definitions'
      end
    end

    before do
      allow(File).to receive(:file?).and_call_original
      allow(File).to receive(:file?).with('/home/worker/definitions/shop-ruby').and_return(true)
    end

    it 'retains custom environment values and gives explicit properties precedence' do
      expect(chef_run).to run_rbenv_script('rbenv install shop-ruby (worker)').with(environment: {
                                                                                      'CFLAGS' => '-O2',
                                                                                      'MAKE_OPTS' => '-j2',
                                                                                      'RUBY_CONFIGURE_OPTS' => '--disable-install-doc --enable-shared',
                                                                                      'RUBY_BUILD_CACHE_PATH' => '/home/worker/cache',
                                                                                      'RUBY_BUILD_DEFINITIONS' => '/home/worker/definitions',
                                                                                    })
    end

    it { is_expected.to create_directory('/home/worker/cache').with(owner: 'worker', mode: '0750') }

    it 'does not fall back to a different build definition' do
      allow(File).to receive(:file?).with('/home/worker/definitions/shop-ruby').and_return(false)
      expect { chef_run }.to raise_error(ArgumentError, /Missing Ruby build definition/)
    end
  end
end
