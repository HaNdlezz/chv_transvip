require 'rubyXL/convenience_methods'

module Exporters
  module TripRequest
    WORKSHEET_HEADERS = [ 'ID', 'FECHA', 'TIPO SERVICIO', 'NOMBRE SOLICITANTE', 'AREA SOLICITANTE', 'CENTRO DE COSTO (SAP)', 'NOMBRE CECO', 'HORA PROGRAMADA SALIDA/LLEGADA',
                    'HORA REAL', 'DIFERENCIA', 'RUT Pasajero', 'NOMBRE PASAJERO', 'DIRECCION', 'REFERENCIA', 'COMUNA', 'TELEFONO', 'CONDUCTOR', 'ESTADO', 'OBSERVACIONES', 'FECHA REAL', 'ADICIONAL'].freeze


    class_eval do
      class << self
        def to_csv(records)
          CSV.generate do |csv|
            csv << WORKSHEET_HEADERS
            records.each_with_index do |record|
              csv << row_data(record)
            end
          end
        end
    
        def to_xlsx(records)
          output_dir = Rails.root.join('tmp', "#{I18n.t('activerecord.attributes.trip_request.other')} #{Time.now.strftime('%d-%m-%Y')}.xlsx")
          workbook = RubyXL::Workbook.new
          worksheet = workbook.worksheets[0]
          worksheet.sheet_name = I18n.t('activerecord.attributes.trip_request.other')
          excel_row(worksheet, WORKSHEET_HEADERS, 0)
          data_to_sort(records).each_with_index do |record, index|
            excel_row(worksheet, record, index + 1)
          end
          workbook.write(output_dir)
          output_dir
        end
    
        def data_to_sort(records)
          records.sort_by { |record| [record.created_at, record.address&.commune&.name || '1'] }.map { |record| row_data(record) }
        end
    
        def row_data(record)
          [
            record.id,
            record.scheduled_time&.strftime('%d-%m-%Y'), # 1
            ActiveSupport::Inflector.transliterate(record.translated(:trip_type)&.upcase || ''),
            ActiveSupport::Inflector.transliterate(record.user&.username || ''),
            ActiveSupport::Inflector.transliterate(record.requesting_area || ''),
            ActiveSupport::Inflector.transliterate(record.cost_center&.description || ''),
            ActiveSupport::Inflector.transliterate(record.cost_center&.name || ''),
            record.scheduled_time&.strftime('%H:%M'), # 7
            record.arrival_time&.strftime('%H:%M'),
            record.time_track_difference,
            ActiveSupport::Inflector.transliterate(record.passenger&.dni || ''),
            ActiveSupport::Inflector.transliterate(record.passenger&.full_name || ''),
            ActiveSupport::Inflector.transliterate(record.address&.street_with_number || ''),
            ActiveSupport::Inflector.transliterate(record.address&.complement || ''),
            ActiveSupport::Inflector.transliterate(record.address&.commune.name || ''), # 14
            record.contact_phone,
            ActiveSupport::Inflector.transliterate(record.driver&.full_name || ''),
            ActiveSupport::Inflector.transliterate(record.translated(:state)&.upcase || ''),
            ActiveSupport::Inflector.transliterate(record.trip_request_comments.last&.text || ''),
            record.arrival_time&.strftime('%d-%m-%Y'),
            ActiveSupport::Inflector.transliterate(I18n.t("activerecord.attributes.trip_request.aditionals.#{record.aditional}") || '' )
          ]
        end
    
        def excel_row(worksheet, data, row_index)
          data.each_with_index do |cell_value, cell_index|
            worksheet.add_cell(row_index, cell_index, cell_value)
            other_rows_format(worksheet, row_index, data[2], cell_index)
          end
        end
    
        def hex_color_by_trip_type(trip_type)
          case trip_type
          when 'RECOGIDA'
            'FFF2CC'
          when 'REPARTO'
            'DDEBF7'
          else
            ''
          end
        end
    
        def other_rows_format(worksheet, row_index, type, cell_index)
          worksheet.change_row_height(row_index, 28)
          if row_index != 0
            worksheet.change_row_fill(row_index, hex_color_by_trip_type(type))
            worksheet.change_row_font_color(row_index, '000000')
          else
            # worksheet.change_column_width(cell_index, 30)
            worksheet.change_column_width(cell_index, column_width_by_index(cell_index))
            format_first_row(worksheet)
          end
          worksheet.change_row_border(row_index, :top, 'thin')
          worksheet.change_row_border(row_index, :right, 'thin')
          worksheet.change_row_border(row_index, :left, 'thin')
          worksheet.change_row_border(row_index, :bottom, 'thin')
          worksheet.change_row_vertical_alignment(row_index, 'distributed')
          worksheet.change_row_horizontal_alignment(row_index, 'center')
          worksheet.change_row_font_size(row_index, 10)
          worksheet.change_row_font_name(row_index, 'Calibri')
        end
    
        def format_first_row(worksheet)
          # [0, 1, 2, 3, 4, 5, 7, 8, 18].each do |col_index|
          #   worksheet.change_column_fill(col_index, '305496')
          #   worksheet.change_column_font_color(col_index, 'ffffff')
          # end
    
          # [6, 9, 10, 11, 12, 13, 14, 15, 16, 17, 19, 20, 21].each { |col_index| worksheet.change_column_fill(col_index, 'A6A6A6') }
          worksheet.change_row_fill(0, '305496')
          worksheet.change_row_font_color(0, 'ffffff')
        end
    
        def column_width_by_index(index)
          case index.to_i
          when 0
            2
          when 1
            8.25
          when 2
            10.25
          when 3
            15.38
          when 4, 5
            16.88
          when 6
            21.13
          when 6, 7
            14.38
          when 8
            7.63
          when 9, 10
            10.63
          when 11
            13
          when 12
            17.75
          when 13
            18.75
          when 14
            21.88
          when 15, 16
            18.50
          when 17
            10
          when 18
            23.75
          when 19, 20
            9.13
          else
            15
          end
        end
      end
    end
  end
end
