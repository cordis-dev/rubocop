# frozen_string_literal: true

require 'pathname'
require 'rbconfig'

module RuboCop
  # CodeFactor: plugins load files named in repository config (rubocop-rspec `InflectorPath`),
  # so only installed code may load.
  module InstalledCodeOnly
    # Not a LoadError, so a cop reports it as its own error, and config requires and plugins are
    # skipped with a warning. The other cops still run.
    class NotInstalledError < StandardError; end

    class << self
      # `require` finds a plain name only on the load path, but `load` also looks in the working
      # directory.
      def check(feature, plain_name_is_safe:)
        name = File.path(feature).tr('\\', '/')
        return if plain_name_is_safe && plain_name?(name)
        return if !name.start_with?('//') && full_path(name).start_with?(*ROOTS)

        raise NotInstalledError, "cannot load #{name}: only installed Ruby code can be loaded"
      end

      private

      # `require` looks up a plain name in each load path folder, so a `..` part would climb out.
      def plain_name?(name)
        !name.start_with?('.', '/', '~') && name[1] != ':' && !"/#{name}/".include?('/../')
      end

      # Text only: File.expand_path on Windows reads the disk, even on a network path.
      def full_path(name)
        path = name.tr('\\', '/').downcase
        path = "#{Dir.pwd.downcase}/#{path}" unless path.start_with?('/') || path[1] == ':'
        path = Pathname.new(path).cleanpath.to_s if path.include?('/.')
        "#{path.chomp('/')}/"
      end
    end

    # The Ruby library folders, not the whole install prefix: distro Ruby has prefix `/usr`, which
    # also holds checkouts such as `/usr/src/app`. Every gem home counts, because a plugin may be
    # installed in a different one than the gems already on the load path.
    ROOTS = [
      RbConfig::CONFIG['rubylibprefix'], RbConfig::CONFIG['rubyarchprefix'], *$LOAD_PATH,
      *(defined?(Gem) ? Gem.path.map { |home| "#{home}/gems" } : [])
    ].compact.map do |dir|
      path = full_path(dir.to_s)
      path[%r{\A.*/gems/}m] || path
    end.uniq.freeze

    private

    def require(feature)
      InstalledCodeOnly.check(feature, plain_name_is_safe: true)
      super
    end

    def load(file, *)
      InstalledCodeOnly.check(file, plain_name_is_safe: false)
      super
    end
  end
end

Kernel.prepend(RuboCop::InstalledCodeOnly)
