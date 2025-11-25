module Spreadsheetable
  extend ActiveSupport::Concern 

  class_methods do
    def to_csv(pre_filtered)
      model = self.name.underscore
      attributes = self.allowed_attributes
      CSV.generate(headers: true) do |csv| 
        csv << attributes.map { |attr_name| ActiveSupport::Inflector.transliterate(I18n.t("activerecord.attributes.#{model}.#{attr_name}")) }

        (pre_filtered || all).each do |record| 
          csv << attributes.map { |attr_name| normalized_value(record, attr_name) }
        end 
      end
    end

    def to_xlsx(pre_filtered)
      model = self.name.underscore
      attributes = self.allowed_attributes
      output_dir = Rails.root.join('tmp', "#{I18n.t("activerecord.attributes.#{model}.other")} #{Time.now.strftime('%d-%m-%Y')}.xlsx")
      workbook = RubyXL::Workbook.new
      worksheet = workbook.worksheets[0]
      worksheet.sheet_name = I18n.t("activerecord.attributes.#{model}.other")
      to_excel_row(worksheet, attributes.map { |attr_name| ActiveSupport::Inflector.transliterate(I18n.t("activerecord.attributes.#{model}.#{attr_name}")) }, 0)
      (pre_filtered || all).each_with_index do |record, index|
        to_excel_row(worksheet, attributes.map { |attr_name| normalized_value(record, attr_name) }, index + 1)
      end
      workbook.write(output_dir)
      output_dir
    end

    def to_excel_row(worksheet, data, row_index)
      data.each_with_index do |cell_value, cell_index|
        worksheet.add_cell(row_index, cell_index, cell_value)
      end
    end

    def normalized_value(record, attr_name)
      value = record.send(attr_name)

      return ActiveSupport::Inflector.transliterate(I18n.t("activerecord.attributes.#{self.name.underscore}.#{attr_name.to_s.pluralize}.#{value ? value : false}")) if value.to_s == 'true' || value.to_s == 'false'

      case value.class
      when String
        ActiveSupport::Inflector.transliterate(value || '')
      when Date
        value.strftime('%d/%m/%Y')
      when DateTime
        value.strftime('%d/%m/%Y %H:%M')
      when Time
        value.strftime('%H:%M')
      else
        value
      end
    end
  end
end