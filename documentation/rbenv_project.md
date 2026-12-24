# Project Ruby and shell integration

Use an existing project directory. Declare a system or user installation
first, or set the absolute `root_path` on the shell and exec resources.

```ruby
rbenv_local '/srv/app' do
  version '3.4.2'
  user 'deploy'
  group 'deploy'
end

rbenv_shell '/etc/profile.d/app.sh' do
  shell 'bash'
  root_path '/opt/rbenv'
end

rbenv_exec 'generate app report' do
  root_path '/opt/rbenv'
  user 'deploy'
  cwd '/srv/app'
  argv ['ruby', 'report.rb', 'Daily summary']
  creates '/srv/app/report.json'
end
```

- `rbenv_local` writes a .ruby-version file. Supply one version
  or `system`. Install the required Rubies separately.
- `rbenv_shell` owns the entire fragment. Choose bash, zsh or fish. Source it
  from the appropriate shell startup file. Avoid replacing an existing user
  profile. The Bash snippet is intended for Bash, not every login shell.
- Use `action :delete` to remove the version file or shell fragment.
- `rbenv_exec` passes arguments directly to rbenv exec. It runs on every
  converge unless guarded. Use `creates` or Chef guards for one-time commands.
  Set `rbenv_version` to override the project's selection. Optional settings
  include `environment`, `timeout`, `user`, `group` and `sensitive`.
