# frozen_string_literal: true

provides :rbenv_local
unified_mode true

property :project, String, name_property: true, regex: %r{\A/}
property :version, String, required: [:create], regex: /\A[\w][\w.+-]*\z/
property :user, String
property :group, String

action :create do
  file ::File.join(new_resource.project, '.ruby-version') do
    content new_resource.version + "\n"
    owner new_resource.user if new_resource.user
    group new_resource.group if new_resource.group
    mode '0644'
    atomic_update true
  end
end

action :delete do
  file ::File.join(new_resource.project, '.ruby-version') do
    action :delete
  end
end
