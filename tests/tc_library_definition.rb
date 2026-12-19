# frozen_string_literal: true

# Run (no SketchUp needed): ruby tests/tc_library_definition.rb — Library.definition (for other plugins)
require 'minitest/autorun'
require 'tmpdir'
require 'json'
require_relative '../skp_cm_component_library/library'

class TestLibraryDefinition < Minitest::Test
  L = SkpCm::ComponentLibrary::Library
  INDEX = { 'schema' => 2, 'published_at' => 'x', 'categories' => ['col'],
            'items' => [{ 'code' => 'VC-4203', 'name' => 'เสา', 'category' => 'col', 'file' => 'VC-4203',
                          'version' => '20261101-105100' }] }.freeze

  def setup
    @root = Dir.mktmpdir
    root = @root
    L.define_singleton_method(:cache_root) { root }
    L.instance_variable_set(:@loading, nil)
    L.index = nil
  end

  def teardown
    FileUtils.rm_rf(@root)
  end

  class LoadingDefinitions
    attr_reader :loaded

    def initialize(existing = {})
      @existing = existing
      @loaded = []
    end

    def [](name)
      @existing[name]
    end

    def load(path)
      @loaded << path
      "def:#{File.basename(path)}"
    end
  end

  class LoadingModel
    attr_reader :definitions

    def initialize(definitions)
      @definitions = definitions
    end
  end

  def stub_mark
    marks = []
    SkpCm::ComponentLibrary::ModelUpdate.define_singleton_method(:mark) { |d, code, version| marks << [d, code, version] }
    marks
  end

  def cached_file
    path = File.join(@root, '20261101-105100', 'components', 'VC-4203.skp')
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, 'skp')
    path
  end

  def test_definition_uses_existing_definition_without_loading
    L.index = INDEX
    defs = LoadingDefinitions.new('VC-4203' => :old_def)
    results = []
    L.definition('VC-4203', LoadingModel.new(defs)) { |*r| results << r }
    assert_equal [[:old_def, nil]], results
    assert_empty defs.loaded
  end

  def test_definition_loads_from_cache_and_marks_without_placing
    L.index = INDEX
    marks = stub_mark
    path = cached_file
    defs = LoadingDefinitions.new
    results = []
    L.definition('VC-4203', LoadingModel.new(defs)) { |*r| results << r }
    assert_equal [['def:VC-4203.skp', nil]], results
    assert_equal [path], defs.loaded
    assert_equal [['def:VC-4203.skp', 'VC-4203', '20261101-105100']], marks
  end

  def test_definition_unknown_code_yields_error
    L.index = INDEX
    results = []
    L.definition('NOPE', LoadingModel.new(LoadingDefinitions.new)) { |*r| results << r }
    assert_nil results.first[0]
    assert_match(/NOPE/, results.first[1])
  end

  def test_definition_reads_cached_index_when_dialog_never_opened
    File.write(File.join(@root, 'index.json'), JSON.generate(INDEX))
    stub_mark
    cached_file
    results = []
    L.definition('VC-4203', LoadingModel.new(LoadingDefinitions.new)) { |*r| results << r }
    assert_equal 'def:VC-4203.skp', results.first[0]
  end

  def test_definition_downloads_when_missing_then_yields
    L.index = INDEX
    stub_mark
    finish = nil
    L.define_singleton_method(:download) do |_url, path, &done|
      finish = lambda do
        FileUtils.mkdir_p(File.dirname(path))
        File.write(path, 'skp')
        done.call(true, nil)
      end
    end
    model = LoadingModel.new(LoadingDefinitions.new)
    L.define_singleton_method(:active_model) { model }
    results = []
    2.times { L.definition('VC-4203', model) { |*r| results << r } }
    assert_empty results
    finish.call
    assert_equal [['def:VC-4203.skp', nil]], results
  end

  def test_definition_download_failure_yields_error
    L.index = INDEX
    L.define_singleton_method(:download) { |_url, _path, &done| done.call(false, 'HTTP 404') }
    model = LoadingModel.new(LoadingDefinitions.new)
    L.define_singleton_method(:active_model) { model }
    results = []
    L.definition('VC-4203', model) { |*r| results << r }
    assert_nil results.first[0]
    assert_match(/HTTP 404/, results.first[1])
  end
end
