# frozen_string_literal: true

# Debian 12 fixture. Expose the distribution Ruby under an rbenv version to avoid building Ruby in this suite.
apt_update 'bundle packages'
package %w(rbenv ruby ruby-bundler rake)

directory '/opt/rbenv/versions' do
  recursive true
end

link '/opt/rbenv/versions/distro' do
  to '/usr'
end

directory '/srv/bundle-project/vendor/cache' do
  recursive true
end

file '/srv/bundle-project/fixture.rb' do
  content "PROJECT_FIXTURE = 'loaded'\n"
end

file '/srv/bundle-project/project-fixture.gemspec' do
  content <<~GEMSPEC
    Gem::Specification.new do |spec|
      spec.name = 'project-fixture'
      spec.version = '1.0.0'
      spec.authors = ['Sous Chefs']
      spec.summary = 'Local gem for the Bundler integration test'
      spec.files = ['fixture.rb']
      spec.require_paths = ['.']
    end
  GEMSPEC
end

execute 'build local fixture gem' do
  command %w(gem build project-fixture.gemspec --output vendor/cache/project-fixture-1.0.0.gem)
  cwd '/srv/bundle-project'
  creates '/srv/bundle-project/vendor/cache/project-fixture-1.0.0.gem'
end

file '/srv/bundle-project/Gemfile' do
  content "source 'https://rubygems.org'\ngem 'project-fixture', '1.0.0'\n"
end

file '/srv/bundle-project/Gemfile.lock' do
  content <<~LOCK
    GEM
      remote: https://rubygems.org/
      specs:
        project-fixture (1.0.0)

    PLATFORMS
      ruby

    DEPENDENCIES
      project-fixture (= 1.0.0)

    BUNDLED WITH
       2.3.15
  LOCK
end

rbenv_default_gems 'project tools' do
  root_path '/opt/rbenv'
  rbenv_version 'distro'
  gems 'rake' => '13.0.6'
end

rbenv_bundle_config '/srv/bundle-project' do
  settings 'frozen' => true, 'jobs' => 2, 'path' => 'vendor/bundle'
end

rbenv_bundle '/srv/bundle-project' do
  root_path '/opt/rbenv'
  rbenv_version 'distro'
  local true
end
