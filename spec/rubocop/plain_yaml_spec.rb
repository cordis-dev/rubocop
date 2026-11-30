# frozen_string_literal: true

RSpec.describe RuboCop::PlainYAML, :isolated_environment do
  include FileHelper

  it 'reads plain data, symbols, aliases and merge keys' do
    create_file('database.yml', <<~YAML)
      default: &default
        adapter: mysql2
        mode: :fast
      development:
        <<: *default
    YAML

    expect(YAML.unsafe_load_file('database.yml')['development'])
      .to eq('adapter' => 'mysql2', 'mode' => :fast)
  end

  it 'keeps the options and the default result for an empty file' do
    expect(YAML.unsafe_load('a: 1', symbolize_names: true, freeze: true)).to eq(a: 1).and be_frozen
    expect(YAML.unsafe_load('')).to be(false)
    expect(YAML.unsafe_load('', fallback: 1)).to eq(1)
  end

  it 'refuses Ruby objects with a syntax error that names the file' do
    create_file('database.yml', 'x: !ruby/object:Object {}')

    expect { YAML.unsafe_load_file('database.yml') }
      .to raise_error(Psych::SyntaxError, /database\.yml.*unspecified class: Object/)
  end

  it 'refuses unknown classes and aliases with a syntax error' do
    expect { YAML.unsafe_load('!ruby/object:NoSuchClass {}') }.to raise_error(Psych::SyntaxError)
    expect { YAML.unsafe_load('x: *missing') }.to raise_error(Psych::SyntaxError)
  end
end
