# frozen_string_literal: true

RSpec.describe RuboCop::InstalledCodeOnly, :isolated_environment do
  include FileHelper

  let(:refused) { [described_class::NotInstalledError, /only installed Ruby code/] }

  it 'refuses repository and network files without running them' do
    create_file('inflections.rb', "File.write('ran.txt', '')\n")

    ['./inflections.rb', File.expand_path('inflections.rb'), '//10.255.255.1/s/x.rb'].each do |path|
      expect { require path }.to raise_error(*refused)
    end
    expect { load 'inflections.rb' }.to raise_error(*refused)
    expect(File).not_to exist('ran.txt')
  end

  it 'refuses paths that climb out of an installed folder' do
    expect { require "#{RbConfig::CONFIG['rubylibdir']}/../../../inflections.rb" }
      .to raise_error(*refused)
    expect { require 'rubocop/../../inflections' }.to raise_error(*refused)
  end

  it 'loads installed libraries by name or by path' do
    expect { require 'delegate' }.not_to raise_error
    expect { require File.join(RbConfig::CONFIG['rubylibdir'], 'delegate.rb') }.not_to raise_error
  end
end
