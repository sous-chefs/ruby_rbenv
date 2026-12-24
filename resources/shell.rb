# frozen_string_literal: true

provides :rbenv_shell
unified_mode true
use '_partial/_common'

property :fragment, String, name_property: true, regex: %r{\A/}
property :shell, String, default: 'bash', equal_to: %w(bash zsh fish)
property :group, String

action :create do
  root = new_resource.root_path
  raise ArgumentError, 'Use an absolute rbenv root without shell metacharacters' unless root&.match?(%r{\A/[\w/.+-]+\z})

  script = if new_resource.shell == 'fish'
             <<~FISH
               set -gx RBENV_ROOT #{root}
               fish_add_path --global "$RBENV_ROOT/bin"
               rbenv init - fish | source
             FISH
           else
             <<~SH
               export RBENV_ROOT=#{root}
               export PATH="$RBENV_ROOT/bin:$PATH"
               eval "$(rbenv init - #{new_resource.shell})"
             SH
           end

  file new_resource.fragment do
    content script
    owner new_resource.user || 'root'
    group new_resource.group if new_resource.group
    mode '0644'
    atomic_update true
  end
end

action :delete do
  file new_resource.fragment do
    action :delete
  end
end
