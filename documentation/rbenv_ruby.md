# Ruby

Installs a given Ruby version to the system or user location.

## Properties

| Name               | Type            | Default                                   | Description                             |
|--------------------|-----------------|-------------------------------------------|-----------------------------------------|
| version            | `String`        |                                           | Ruby version to install.                |
| environment        | `Hash`          |                                           | Environment to pass to the Ruby script. |
| rbenv_action       | `String`        | `install`                                 | Action to pass to rbenv.                |
| verbose            | `true`, `false` | `false`                                   | Build Ruby with verbose output.         |
| ruby_build_git_url | `String`        | `https://github.com/rbenv/ruby-build.git` | Git URL for Ruby build.                 |
| user               | `String`        |                                           | Username to run the script as.          |
| root_path          | `String`        | See root_path helper                      | Path to install Ruby to.                |

## Examples

```ruby
rbenv_ruby '3.4.9' do
  user 'vagrant'
end
```

```ruby
rbenv_ruby '3.4.9'
```

## Management options

Pin `ruby_build_git_ref` or set `manage_ruby_build false` for an existing plugin. Set `build_timeout` in seconds. Set `install_dependencies false` to manage build prerequisites separately. Uninstall skips build dependencies.

## Install the Ruby selected by a project

```ruby
rbenv_ruby 'shop application' do
  version_file '/srv/shop/.ruby-version'
  configure_options %w(--disable-install-doc --enable-shared)
  make_options %w(-j2)
  cache_path '/var/cache/ruby-build'
end
```

The resource reads `version_file` during convergence, so an earlier resource
can create it. The file takes precedence over the resource name and `version`.
Provide one exact Ruby version or definition name. The installer rejects
multiple entries, paths, flags and the special `system` version. A version
file cannot select a target for uninstall. Changing the file installs the new
version and retains the previous installation.

## Build options and caching

Use arrays of individual options without spaces. The resource passes
`configure_options` as `RUBY_CONFIGURE_OPTS` and `make_options` as
`MAKE_OPTS`. A dedicated `cache_path` enables `RUBY_BUILD_CACHE_PATH` for
reusable source downloads. Chef creates a missing directory for the build
account with mode `0750`. An existing cache must already be writable by that
account. Keep caches separate for users with different trust levels.

The properties override corresponding keys in `environment`. Other keys
pass through. Changing options does not rebuild an installed Ruby.

## Custom definitions

```ruby
rbenv_ruby 'company-ruby-3.4.9' do
  user 'builder'
  definitions_path '/opt/ruby-definitions'
  cache_path '/home/builder/.cache/ruby-build'
end
```

Place the trusted definition file at
`/opt/ruby-definitions/company-ruby-3.4.9` before convergence.
The resource checks that the named file exists and sets
`RUBY_BUILD_DEFINITIONS`. Definitions are executable shell code.
Allow only trusted maintainers to write them or select the version file.
Use absolute paths without whitespace for all three path properties.
