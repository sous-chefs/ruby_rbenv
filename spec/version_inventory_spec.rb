# frozen_string_literal: true

require 'spec_helper'
require 'tmpdir'
require_relative '../libraries/version_inventory'

RSpec.describe Chef::Rbenv::VersionInventory do
  around do |example|
    Dir.mktmpdir do |root|
      @root = root
      @versions = File.join(root, 'versions')
      Dir.mkdir(@versions)
      example.run
    end
  end

  let(:inventory) { described_class.new(@root) }

  def install(name)
    bin = File.join(@versions, name, 'bin')
    FileUtils.mkdir_p(bin)
    FileUtils.touch(File.join(bin, 'ruby'))
    File.chmod(0o755, File.join(bin, 'ruby'))
  end

  it 'reports real installations, links and global selections separately' do
    install('3.4.0')
    install('3.3.0')
    FileUtils.mkdir_p(File.join(@versions, 'incomplete', 'bin', 'ruby'))
    File.symlink('3.4.0', File.join(@versions, 'current'))
    File.write(File.join(@root, 'version'), "3.4.0 # default\nsystem\n")
    expect(inventory.snapshot).to eq(root: @root, installed: %w(3.3.0 3.4.0), linked: ['current'], global: %w(3.4.0 system))
  end

  it 'rejects an unsafe root' do
    [nil, '/', '/opt/../usr', 'relative'].each do |root|
      expect { described_class.new(root) }.to raise_error(ArgumentError)
    end
  end

  it 'protects aliases, project and global selections, and leaves unlisted versions alone' do
    %w(3.2.0 3.3.0 3.4.0 3.5.0 3.6.0).each { |name| install(name) }
    File.symlink('3.4.0', File.join(@versions, 'current'))
    File.write(File.join(@root, 'version'), "3.3.0\nsystem\n")
    project = File.join(@root, '.ruby-version')
    File.write(project, 'ruby-3.5.0')
    expect(inventory.removal_plan(%w(3.2.0 3.3.0 3.4.0 3.5.0 current missing), version_files: [project])).to eq(
      removable: ['3.2.0'], protected: %w(3.3.0 3.4.0 3.5.0), skipped: %w(current missing)
    )
  end

  it 'rejects unsafe version names and linked version directories' do
    ['..', 'system', '3.2/other', '*', '--help'].each do |name|
      expect { inventory.removal_plan([name]) }.to raise_error(ArgumentError)
    end
    Dir.rmdir(@versions)
    File.symlink(@root, @versions)
    expect { inventory.removal_plan(['3.2.0']) }.to raise_error(ArgumentError, /linked/)
  end

  it 'compares command names with existing shims, allowing plugin shims' do
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:[]).with('GEM_HOME').and_return(nil)
    install('3.4.0')
    expect(inventory.shims_changed?([])).to be(true)
    shims = File.join(@root, 'shims')
    Dir.mkdir(shims)
    FileUtils.touch(File.join(shims, 'ruby'))
    FileUtils.touch(File.join(shims, '.lock'))
    expect(inventory.shims_changed?([])).to be(false)
    FileUtils.touch(File.join(shims, 'plugin'))
    expect(inventory.shims_changed?([])).to be(true)
    expect(inventory.shims_changed?(['plugin'])).to be(false)
  end

  it 'excludes retained and environment-selected versions and fails on missing project files' do
    install('3.3.0')
    install('3.4.0')
    allow(ENV).to receive(:fetch).and_call_original
    allow(ENV).to receive(:fetch).with('RBENV_VERSION', '').and_return('3.4.0:system')
    plan = inventory.removal_plan(%w(3.3.0 3.4.0), keep: ['3.3.0'])
    expect(plan[:removable]).to be_empty
    expect(plan[:protected]).to eq(%w(3.3.0 3.4.0))
    expect { inventory.removal_plan(['3.3.0'], version_files: [File.join(@root, 'missing')]) }.to raise_error(ArgumentError)
  end
end
