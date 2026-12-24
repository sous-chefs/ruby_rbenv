# Rehash

If user is passed in, the user Ruby is rehashed rather than the system Ruby.

## Properties

| Name      | Type     | Default              | Description                    |
| --------- | -------- | -------------------- | ------------------------------ |
| user      | `String` |                      | Username to run the script as. |
| root_path | `String` | See root_path helper | Path to install Ruby to.       |

## Example

```ruby
rbenv_rehash 'rehash' do
  user 'vagrant'
end
```

## Automatic rehash

Place the `:sync` action after changes to Ruby installations or gems.

```ruby
rbenv_rehash 'refresh build tools' do
  root_path '/opt/rbenv'
  action :sync
end
```

Chef compares the visible names in the installed versions' `bin` directories
and any `GEM_HOME/bin` with the current shims. It runs `rbenv rehash` only
when names differ. If a plugin creates extra shims, list those names in
`additional_shims`. The default `:run` action still rehashes unconditionally.
Use it after changing the contents of the shim template.
