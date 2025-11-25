module Importers
  class Importer
    XLSM_TYPE = '.xlsm'.freeze
    XLSX_TYPE = '.xlsx'.freeze
    CSV_TYPE = '.csv'.freeze

    attr_accessor :class_to_import, :file_path, :headers, :props
  
    def initialize(props = {})
      self.props = props
      self.class_to_import = props[:class_to_import]
      self.file_path = props[:file_path]
    end

    def xlsm_parser
      xlsx = Roo::Spreadsheet.open(file_path, extension: :xlsx)
      xlsx.sheet(0).parse(headers)
    end
  
    def csv_parser
      csv = CSV.read(file_path, encoding: "ISO-8859-1", headers: true,
        header_converters: lambda { |name| headers.invert[name] }
      )
      csv.map { |row| row.to_h.compact }
    end

    def opened_file
      file_path = props[:file_path]
      if File.extname(file_path).include?(XLSM_TYPE) || File.extname(file_path).include?(XLSX_TYPE)
        xlsm_parser
      elsif File.extname(file_path).include?(CSV_TYPE)
        csv_parser
      else
        raise 'File type not supported'
      end
    end
  end
end