# rbenv_inventory

Read the system or user installation during convergence. The default
`:read` action records the result under the resource name in Chef run
state without changing the filesystem.

```ruby
rbenv_inventory 'build' do
  root_path '/opt/rbenv'
end

log 'Installed Rubies' do
  message lazy { node.run_state[:rbenv_inventory]['build'][:installed].join(', ') }
end
```

The result contains `:root`, a sorted `:installed` list of directories with an
executable `bin/ruby`, a sorted `:linked` list of symlink names and the
ordered `:global` versions from the root version file. Empty installations
produce empty lists. Supply `user` for an installation configured earlier
with `rbenv_user_install`, or set an absolute `root_path` explicitly.
