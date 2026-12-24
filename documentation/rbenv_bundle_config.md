# rbenv_bundle_config

Manage the entire local Bundler configuration for one project. The default `:create` action writes `.bundle/config` in the existing project directory. Supply an absolute project path as the resource name or `project`.

```ruby
rbenv_bundle_config '/srv/orders' do
  user 'deploy'
  group 'deploy'
  settings(
    'path' => 'vendor/bundle',
    'jobs' => 4,
    'frozen' => true,
    'without' => 'development:test',
    'build.pg' => '--with-pg-config=/usr/bin/pg_config'
  )
end
```

Use canonical lowercase Bundler keys and string, integer or boolean values. The resource converts dots to double underscores. It owns the `.bundle` directory (mode `0700`) and configuration (mode `0600`). The owner defaults to root. The optional group can be set independently. Existing unlisted settings are removed. The `:delete` action removes only the config file. Global Bundler settings remain untouched.
