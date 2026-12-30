# frozen_string_literal: true

require 'spec_helper'

require 'legion/logging'
Legion::Logging.setup(log_level: 'warn', level: 'warn', trace: true)
require 'legion/settings'
require 'legion/json'

RSpec.describe Legion::Settings do
  it 'has a version number' do
    expect(Legion::Settings::VERSION).not_to be nil
  end

  it 'retains the private positional overlay merge operation without mutating its inputs' do
    base = { branch: { cases: ['base'], enabled: true } }
    overlay = { branch: { cases: %w[base request], enabled: false } }
    expect(described_class.send(:deep_merge_for_overlay, base, overlay)).to eq(overlay)
    expect(base).to eq(branch: { cases: ['base'], enabled: true })
    expect(described_class.singleton_class.private_method_defined?(:deep_merge_for_overlay)).to be true
  end
end

require File.join(File.dirname(__FILE__), 'helpers')

RSpec.describe 'Legion::Settings' do
  include Helpers

  before do
    Legion::Settings.reset!
    @assets_dir = File.join(File.dirname(__FILE__), 'assets')
    @config_file = File.join(@assets_dir, 'config.json')
    @config_dir = File.join(@assets_dir, 'conf.d')
    @app_dir = File.join(@assets_dir, 'app')
  end

  it 'can provide a loader' do
    expect(Legion::Settings).to respond_to(:load)
    expect(Legion::Settings.load).to be_an_instance_of(Legion::Settings::Loader)
    settings = Legion::Settings.load
    expect(settings).to respond_to(:validate)
  end

  it 'can provide a loader singleton' do
    singleton = Legion::Settings.get
    expect(Legion::Settings.get).to eq(singleton)
  end

  it 'retains registered defaults without restoring permissions denied by the reloaded file' do
    require 'tempfile'
    Legion::Settings.register_library(:example, { enabled: true, modes: %w[active idle], timeout: 10 })
    Tempfile.create(['legion-settings-force', '.json']) do |file|
      file.write(Legion::JSON.dump({ example: { enabled: false, modes: [] } }))
      file.flush
      Legion::Settings.load(force: true, config_file: file.path)
      expect(Legion::Settings[:example]).to eq(enabled: false, modes: [], timeout: 10)
    end
  end

  it "can load up a loader if one doesn't exist" do
    settings = Legion::Settings.get
    expect(settings).to be_an_instance_of(Legion::Settings::Loader)
    expect(Legion::Settings.get).to eq(settings)
  end

  it 'can load not set key' do
    expect(Legion::Settings[:transport]).to be_a Hash
    expect(Legion::Settings[:transport]).to be_a Hash
    expect(Legion::Settings[:transport][:not_set]).to be nil
  end

  it 'can load setting category when not set' do
    expect(Legion::Settings[:transport]).to be_a Hash
    expect(Legion::Settings[:transport][:foo]).to be nil
    expect { Legion::Settings[:transport][:foo][:test] }.to raise_error NoMethodError
  end
end

RSpec.describe 'Legion::Settings.loaded?' do
  before { Legion::Settings.reset! }

  it 'returns false before load is called with config files' do
    expect(Legion::Settings.loaded?).to be false
  end

  it 'returns true after load is called with a config file' do
    assets_dir = File.join(File.dirname(__FILE__), 'assets')
    config_file = File.join(assets_dir, 'config.json')
    Legion::Settings.load(config_file: config_file)
    expect(Legion::Settings.loaded?).to be true
  end
end

RSpec.describe 'DNS bootstrap integration' do
  before do
    Legion::Settings.reset!
  end

  it 'calls load_dns_bootstrap during load' do
    loader = Legion::Settings.load
    # Verify dns settings exist after load (dns_defaults populated in Loader#default_settings)
    expect(loader[:dns]).to be_a(Hash)
    expect(loader[:dns]).to have_key(:default_domain)
    expect(loader[:dns]).to have_key(:bootstrap)
  end
end
