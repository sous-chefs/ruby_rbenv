# rbenv_default_gems

Install a shared set of gems after installing each Ruby. The `:install` action uses [rbenv_gem](rbenv_gem.md) and leaves unlisted gems installed.

```ruby
%w(3.3.10 3.4.9).each do |ruby_version|
  rbenv_default_gems "development tools for #{ruby_version}" do
    rbenv_version ruby_version
    gems 'rake' => '13.3.0', 'debug' => :latest
  end
end
```

Provide a hash of gem names to exact versions. Use `:latest` to install a missing gem without a version pin. Existing unpinned gems stay installed. For a per-user Ruby, specify `user`. The resource uses the corresponding rbenv installation declared earlier in the run, or an explicit `root_path`.
