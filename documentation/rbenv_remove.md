# rbenv_remove

Remove one exact Ruby installation with the existing ruby-build plugin.
Use a trusted rbenv root and specify `user` for a user installation.

```ruby
rbenv_remove '3.2.0' do
  root_path '/opt/rbenv'
  version_files ['/srv/orders/.ruby-version']
end
```

The default `:remove` action invokes `rbenv uninstall --force` only when
the installed directory contains an executable `bin/ruby`. Absent versions,
incomplete directories and symlinks are left alone. Linked roots and
versions directories are rejected.

The resource refuses to remove a version selected globally, through
`RBENV_VERSION`, by an alias or by a supplied version file. Supply all
relevant project version files explicitly using absolute paths. The cookbook cannot discover
every project, running process or version selection plugin. Stop affected
applications or move them to another Ruby before removing a version.
