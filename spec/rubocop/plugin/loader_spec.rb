# frozen_string_literal: true

RSpec.describe RuboCop::Plugin::Loader do
  describe '.load' do
    subject(:plugins) { described_class.load(plugin_configs) }

    context 'when plugin config is a string' do
      let(:plugin_configs) { ['rubocop/cop/internal_affairs'] }
      let(:plugin) { plugins.first }

      it 'returns an instance of plugin' do
        expect(plugin).to be_an_instance_of(RuboCop::InternalAffairs::Plugin)
      end

      describe 'about' do
        let(:about) { plugin.about }

        it 'has plugin name' do
          expect(plugin.about.name).to eq 'rubocop-internal_affairs'
        end
      end

      describe 'rules' do
        let(:runner_context) { LintRoller::Context.new }
        let(:rules) { plugin.rules(runner_context) }

        it 'has plugin configuration path' do
          expect(rules.value.to_s).to end_with 'config/internal_affairs.yml'
        end
      end
    end

    # CodeFactor: a plugin in the repository is skipped instead of run.
    context 'when the plugin is a repository file', :isolated_environment do
      include FileHelper

      let(:plugin_configs) do
        [{ 'repository_plugin' => { 'require_path' => './repository_plugin.rb' } }]
      end

      before { create_file('repository_plugin.rb', "File.write('ran.txt', '')\n") }

      it 'skips it with a warning' do
        expect { plugins }.to output(/plugin repository_plugin was not loaded/).to_stderr
        expect(plugins).to eq([])
        expect(File).not_to exist('ran.txt')
      end
    end
  end
end
