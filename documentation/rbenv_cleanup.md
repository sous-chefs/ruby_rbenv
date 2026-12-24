# rbenv_cleanup

Preview the removal of explicitly named versions in a trusted rbenv
installation. The default `:report` action logs a plan and stores it under
`node.run_state[:rbenv_cleanup][name]`. It makes no filesystem changes.

```ruby
rbenv_cleanup 'retired' do
  root_path '/opt/rbenv'
  candidates %w(3.1.0 3.2.0 3.3.0)
  keep ['3.3.0']
  version_files ['/srv/orders/.ruby-version']
end
```

Review the `:removable`, `:protected` and `:skipped` lists before setting
`action :prune`. Pruning calls [rbenv_remove](rbenv_remove.md) for eligible
candidates. It requires the ruby-build plugin. Supply `user` for a user
installation. Unlisted versions, links and incomplete installations stay
in place. The `keep` list adds to the protected global, environment, alias
and project selections.

Use exact names and list all relevant project files. Missing project
files cause convergence to fail. The resource cannot detect running
processes or discover unlisted projects. Retire their dependencies first.
