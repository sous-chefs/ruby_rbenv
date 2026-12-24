# frozen_string_literal: true

provides :rbenv_exec
unified_mode true
use '_partial/_common'

property :argv, Array, required: true, callbacks: {
  'expected a command and optional string arguments' => lambda do |args|
    args.all? { |arg| arg.is_a?(String) && !arg.include?("\0") } && args.first&.match?(/\A[\w][\w.+-]*\z/)
  end,
}
property :rbenv_version, String, regex: /\A[\w][\w.+-]*\z/
property :cwd, String, regex: %r{\A/}
property :creates, String
property :group, String
property :timeout, Integer, callbacks: { 'must be positive' => :positive?.to_proc }
property :environment, Hash, default: {}

action :run do
  root = new_resource.root_path
  raise ArgumentError, 'Specify an absolute rbenv root' unless root&.start_with?('/')

  env = new_resource.environment.transform_keys(&:to_s).merge('RBENV_ROOT' => root)
  env['RBENV_VERSION'] = new_resource.rbenv_version if new_resource.rbenv_version
  env['HOME'] ||= ::File.expand_path("~#{new_resource.user}") if new_resource.user
  execute new_resource.name do
    command [::File.join(root, 'bin/rbenv'), 'exec', *new_resource.argv]
    user new_resource.user if new_resource.user
    group new_resource.group if new_resource.group
    cwd new_resource.cwd if new_resource.cwd
    creates new_resource.creates if new_resource.creates
    timeout new_resource.timeout if new_resource.timeout
    environment env
    sensitive new_resource.sensitive
  end
end
