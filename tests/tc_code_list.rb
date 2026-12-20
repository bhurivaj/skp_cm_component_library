# frozen_string_literal: true

# Run (no SketchUp needed): ruby tests/tc_code_list.rb
require 'minitest/autorun'
require_relative '../skp_cm_component_library/code_list'

class TestCodeList < Minitest::Test
  L = SkpCm::ComponentLibrary::CodeList
  CSV_TEXT = "Material Code List,,,\n,,,\nNo.,Categories,Code,List\n" \
             "1,col,VC-4203,\"เสา Ø1-1/4\"\" 0.3 m\"\n2,col,,ว่าง\n3,Beam,BM-4206,คาน\n"

  def test_parse_finds_header_row_and_reads_rows
    r = L.parse(CSV_TEXT.b)
    assert_equal({ 'name' => 'เสา Ø1-1/4" 0.3 m', 'category' => 'col', 'weight' => 0.0, 'rent_day' => 0.0 },
                 r['items']['VC-4203'])
    assert_equal %w[VC-4203 BM-4206], r['items'].keys
    assert_equal %w[col Beam], r['categories']
  end

  # lines copied from the real Material Code.csv (2026-12-18)
  REAL = "No.,Categories,Code,List,นน.,ราคาขายก่อน VAT,ราคาขายหลัง VAT,ค้ำประกัน,เช่า/วัน\n" \
         "2,col,VC-4203,เสา 0.3 m,1.20, ฿126.00 , ฿134.82 , ฿101.00 , ฿2.40 \n" \
         "1,col,VC-48BSE,เสาฐาน,1.20, ฿-   , ฿-   , ฿-   , ฿-   \n" \
         "3,col,X-1,ว่าง,,,,,\n"

  def test_parse_reads_weight_and_rent_day
    items = L.parse(REAL.b)['items']
    assert_equal({ 'name' => 'เสา 0.3 m', 'category' => 'col', 'weight' => 1.2, 'rent_day' => 2.4 }, items['VC-4203'])
    assert_equal [1.2, 0.0], items['VC-48BSE'].values_at('weight', 'rent_day')
    assert_equal [0.0, 0.0], items['X-1'].values_at('weight', 'rent_day')
  end

  def test_number
    assert_equal 1200.0, L.number(' ฿1,200.00 ')
    assert_equal 0.0, L.number(' ฿-   ')
    assert_equal 0.0, L.number(nil)
    assert_equal 0.0, L.number('abc')
    assert_equal(-5.0, L.number('-5'))
    assert_equal(-5.0, L.number(' ฿(5.00) '))
    assert_equal 1200.0, L.number('1.2e3')
  end

  def test_parse_strips_bom
    assert L.parse("\xEF\xBB\xBF".b + CSV_TEXT.b)['items'].key?('VC-4203')
  end

  def test_parse_rejects_non_utf8
    e = assert_raises(L::Error) { L.parse("No.,Categories,Code\n1,\xE0\xB9,X\n".b) }
    assert_match(/CSV UTF-8/, e.message)
  end

  def test_parse_rejects_missing_header
    assert_raises(L::Error) { L.parse("a,b\n1,2\n".b) }
  end

  def test_base_name
    assert_equal 'VC-4203', L.base_name('VC-4203#2 ')
    assert_equal 'VC-4203', L.base_name(' VC-4203')
    assert_equal 'VB-3019', L.base_name('VB-#19', 'VB3019') # DC multi-edit dropped the digits
    assert_equal 'VB-3019', L.base_name('VB-3019#1', 'VB3019')
    assert_equal 'เก้าอี้', L.base_name('เก้าอี้', 'x')
  end

  def test_file_name
    assert_equal 'WP-5018.W', L.file_name('WP-5018.W')
    assert_equal 'A_B_C', L.file_name('A/B C')
  end
end
