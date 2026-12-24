# frozen_string_literal: true

class Chef
  module Rbenv
    class VersionInventory
      def initialize(root)
        unless root.is_a?(String) && root.start_with?('/') && File.expand_path(root) == root && root != '/'
          raise ArgumentError, 'Specify an absolute rbenv root without traversal components'
        end

        @root = root
        @versions = File.join(root, 'versions')
      end

      def snapshot
        {
          root: @root,
          installed: installed,
          linked: linked,
          global: global_versions,
        }
      end

      def installed
        names.select do |name|
          path = File.join(@versions, name)
          ruby = File.join(path, 'bin', 'ruby')
          !File.symlink?(path) && File.file?(ruby) && File.executable?(ruby)
        end
      end

      def linked
        names.select { |name| File.symlink?(File.join(@versions, name)) }
      end

      def global_versions
        file = File.join(@root, 'version')
        return [] unless File.exist?(file) || File.symlink?(file)

        read_versions(file)
      end

      def removal_plan(candidates, keep: [], version_files: [])
        unless candidates.any? && (candidates + keep).all? { |name| name.is_a?(String) && name.match?(/\A[A-Za-z0-9][A-Za-z0-9_.+-]*\z/) && name != 'system' }
          raise ArgumentError, 'Specify exact Ruby version names'
        end
        raise ArgumentError, 'Refusing to remove versions through a linked root' if File.symlink?(@root) || File.symlink?(@versions)

        protected_names = keep + global_versions + ENV.fetch('RBENV_VERSION', '').split(':')
        protected_names.concat(version_files.flat_map { |file| read_versions(file) })
        protected_names += protected_names.map { |name| name.delete_prefix('ruby-') }
        aliases = linked.map { |name| File.join(@versions, name) }
        present = candidates.uniq & installed
        protected, removable = present.partition do |name|
          protected_names.include?(name) || aliases.any? { |path| File.identical?(path, File.join(@versions, name)) }
        end
        { removable: removable, protected: protected, skipped: candidates.uniq - present }
      end

      def shims_changed?(additional)
        bins = names.map { |version| File.join(@versions, version, 'bin') }
        bins << File.join(ENV['GEM_HOME'], 'bin') unless ENV['GEM_HOME'].to_s.empty?
        expected = bins.flat_map { |dir| visible_entries(dir) } + additional
        actual = visible_entries(File.join(@root, 'shims'))
        expected.uniq.sort != actual.sort
      end

      private

      def visible_entries(dir)
        return [] unless File.directory?(dir)

        Dir.children(dir).reject { |name| name.start_with?('.') }
      end

      def names
        visible_entries(@versions).sort
      end

      def read_versions(file)
        unless file.is_a?(String) && file.start_with?('/') && File.file?(file) && !File.symlink?(file)
          raise ArgumentError, "Expected an absolute regular version file at #{file}"
        end

        File.readlines(file).flat_map { |line| line.partition('#').first.split }
      end
    end
  end
end
