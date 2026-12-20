# frozen_string_literal: true

require 'csv'

module SkpCm
  module ComponentLibrary
    # Reads sheet "Code List" of Material Code.xlsx, saved by the owner as CSV UTF-8 (spec §4.2)
    module CodeList
      class Error < StandardError; end

      BOM = "﻿"

      module_function

      # => { 'items' => { code => { 'name', 'category', 'weight', 'rent_day' } }, 'categories' => [in CSV order] }
      # weight = นน. (kg/piece), rent_day = เช่า/วัน (baht/piece/day); missing column or value → 0
      def parse(bytes)
        text = bytes.dup.force_encoding('UTF-8')
        raise Error, 'อ่านไฟล์ไม่ได้ — ให้ Save As เป็น "CSV UTF-8"' unless text.valid_encoding?

        rows = CSV.parse(text.delete_prefix(BOM))
        header_at = rows.index { |r| cells = r.map { |c| c.to_s.strip }; cells.include?('Code') && cells.include?('Categories') }
        raise Error, 'ไม่พบคอลัมน์ Code / Categories — เช็คว่า export sheet Code List เป็น CSV UTF-8' unless header_at

        header = rows[header_at].map { |c| c.to_s.strip }
        code_i, cat_i, name_i = header.index('Code'), header.index('Categories'), header.index('List')
        weight_i, rent_i = header.index('นน.'), header.index('เช่า/วัน')
        items = {}
        rows[(header_at + 1)..-1].each do |r|
          code = r[code_i].to_s.strip
          next if code.empty?

          items[code] = { 'name' => (name_i ? r[name_i].to_s.strip : ''), 'category' => r[cat_i].to_s.strip,
                          'weight' => number(weight_i && r[weight_i]), 'rent_day' => number(rent_i && r[rent_i]) }
        end
        { 'items' => items, 'categories' => items.values.map { |v| v['category'] }.uniq }
      end

      # " ฿1,200.00 " => 1200.0, "(5.00)" (accounting) => -5.0; "฿-", blank or text => 0.0
      def number(text)
        t = text.to_s.delete('฿,').strip
        t = "-#{t[1..-2]}" if t.start_with?('(') && t.end_with?(')')
        Float(t, exception: false) || 0.0
      end

      # "VC-4203#2" => "VC-4203" (same rule as BoQ Counter). Editing several DC instances at once renames
      # "VB-3019" to "VB-#19" (DC drops the trailing digits); its _name "VB3019" still has them, so put them back
      def base_name(definition_name, dc_name = nil)
        base = definition_name.split('#').first.to_s.strip
        dropped = dc_name.to_s[/\A#{Regexp.escape(base.gsub(/[^0-9A-Za-z]/, ''))}(\d+)\z/, 1]
        dropped ? base + dropped : base
      end

      def file_name(code)
        code.gsub(/[\\\/:*?"<>|\s]/, '_')
      end
    end
  end
end
