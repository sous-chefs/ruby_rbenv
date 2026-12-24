# frozen_string_literal: true

require 'json'

class Chef
  module Rbenv
    module Project
      module_function

      def validate_target(root, ruby, user)
        unless root&.match?(%r{\A/[a-zA-Z0-9_./-]+\z}) && !root.split('/').include?('..')
          raise ArgumentError, 'Supply an absolute rbenv root_path or declare the rbenv installation first'
        end
        raise ArgumentError, 'Invalid rbenv_version' unless ruby.match?(/\A[a-zA-Z0-9][a-zA-Z0-9_.-]*\z/)
        raise ArgumentError, 'Invalid rbenv user' if user && !user.match?(/\A[a-zA-Z0-9_][a-zA-Z0-9_.-]*\z/)
      end

      def exact_version(value)
        unless value.is_a?(String) && value.match?(/\A[0-9][0-9a-zA-Z.-]*\z/) && Gem::Version.correct?(value)
          raise ArgumentError, 'Expected an exact gem version'
        end

        value
      end

      def default_gems(gems)
        raise ArgumentError, 'Supply at least one gem' if gems.empty?

        gems.to_h do |name, version|
          raise ArgumentError, 'Invalid gem name' unless name.is_a?(String) && name.match?(/\A[a-zA-Z0-9][a-zA-Z0-9_.-]*\z/)

          [name, version == :latest ? nil : exact_version(version)]
        end
      end

      def bundler_version(project, selection)
        return if selection == :installed
        return exact_version(selection) unless selection == :lockfile

        path = File.join(project, 'Gemfile.lock')
        lines = File.readlines(path, chomp: true)
        indices = lines.each_index.select { |index| lines[index] == 'BUNDLED WITH' }
        raise ArgumentError, "Expected one BUNDLED WITH section in #{path}" unless indices.size == 1

        exact_version(lines[indices.first + 1]&.strip)
      end

      def config(settings)
        lines = settings.map do |name, value|
          unless name.is_a?(String) && name.match?(/\A[a-z][a-z0-9_]*(?:\.[a-z0-9_]+)*\z/) && !name.include?('__')
            raise ArgumentError, 'Expected a canonical Bundler setting name'
          end
          unless [true, false].include?(value) || value.is_a?(Integer) || (value.is_a?(String) && !value.match?(/[[:cntrl:]]/))
            raise ArgumentError, 'Expected a string, boolean or integer Bundler setting'
          end

          "BUNDLE_#{name.upcase.gsub('.', '__')}: #{JSON.generate(value.to_s)}"
        end
        (['---'] + lines.sort).join("\n") + "\n"
      end
    end
  end
end
