# rbenv_bundle

Install a project's dependencies with a selected rbenv Ruby. Declare the Ruby and its rbenv installation first, or set `root_path` explicitly. Supply an existing absolute project path as the resource name or `project`. The directory must contain the trusted project's `Gemfile`.

```ruby
rbenv_bundle_config '/srv/orders' do
  user 'deploy'
  settings 'path' => 'vendor/bundle', 'frozen' => true
end

rbenv_bundle '/srv/orders' do
  user 'deploy'
  rbenv_version '3.4.9'
end
```

The default `:install` action reads the `BUNDLED WITH` version from `Gemfile.lock`, installs that Bundler with [rbenv_gem](rbenv_gem.md) and invokes its executable with the exact version. A missing, malformed or duplicate version section fails the run. Set `bundler_version` to an exact string to select a different version, or `:installed` to delegate version selection to the installed Bundler. Those two modes can bootstrap projects without a lockfile.

When a lockfile exists, the resource runs `bundle check --dry-run` first and skips installation if dependencies are satisfied. Both commands use the project's directory, selected Ruby and optional `user`. The default command timeout is 900 seconds. Run as the project owner for user-managed Rubies. Use [rbenv_bundle_config](rbenv_bundle_config.md) to set project-specific options such as frozen or deployment mode.

## Local installation

```ruby
rbenv_bundle '/srv/orders' do
  root_path '/opt/rbenv'
  rbenv_version '3.4.9'
  local true
end
```

Local mode requires Bundler to be installed beforehand and passes `--local` to `bundle install`. Prepare the local gem cache and any required Git dependencies before using this mode.
