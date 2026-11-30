# frozen_string_literal: true

require 'yaml'

module RuboCop
  # CodeFactor: plugins use `YAML.unsafe_load` on files of analysed repositories
  # (rubocop-rails: `config/database.yml`), which creates any Ruby object they name.
  module PlainYAML
    def unsafe_load(yaml, fallback: false, **options)
      safe_load(yaml, permitted_classes: [Symbol], aliases: true, fallback: fallback, **options)
    rescue Psych::DisallowedClass, Psych::BadAlias => e
      # Callers already rescue this for files they cannot read, so the other offenses are kept.
      raise Psych::SyntaxError.new(options[:filename], 0, 0, 0, e.message, nil)
    end
  end
end

Psych.singleton_class.prepend(RuboCop::PlainYAML)
