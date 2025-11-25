class MassUpload < ApplicationRecord
  belongs_to :user
  has_one_attached :file

  XLSM_TYPE = 'application/vnd.ms-excel.sheet.macroenabled.12'.freeze
  XLSX_TYPE = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'.freeze
  CSV_TYPE = 'text/csv'.freeze
  # HEADERS_DICTIONARY = { passenger_dni: "RUT PASAJERO", address_code: "DIRECCIÓN", scheduled_date: "FECHA",
  # Changes from 20-03-2024 renabling trip provider
  # HEADERS_DICTIONARY = { passenger_dni: "RUT Pasajero (Formato:XXX.XXX.XXX-X)", scheduled_date: "FECHA", comment: "OBSERVACIONES",
  #                        scheduled_time: "HORA PROGRAMADA SALIDA/LLEGADA (Formato: HH:MM)", contact_phone: "TELEFONO (+569XXXXXXXX)", contact_email: "EMAIL",
  #                        cost_center: "NOMBRE CECO", trip_type: "TIPO SERVICIO",
  #                        user_name: 'NOMBRE SOLICITANTE', bussines_area_name: 'AREA SOLICITANTE', passenger_name: 'NOMBRE PASAJERO',
  #                        address_street: "DIRECCION", address_number: "NÚMERO", address_complement: "REFERENCIAS", address_commune: "COMUNA" }.freeze
    HEADERS_DICTIONARY = { passenger_dni: "RUT Pasajero (Formato:XXX.XXX.XXX-X)", scheduled_date: "FECHA", comment: "OBSERVACIONES",
                           scheduled_time: "HORA PROGRAMADA SALIDA/LLEGADA (Formato: HH:MM)", contact_phone: "TELEFONO (+569XXXXXXXX)", contact_email: "EMAIL",
                           cost_center: "NOMBRE CECO", trip_type: "TIPO SERVICIO", trip_provider: "PROVEEDOR",
                           user_name: 'NOMBRE SOLICITANTE', bussines_area_name: 'AREA SOLICITANTE', passenger_name: 'NOMBRE PASAJERO',
                           address_street: "DIRECCION", address_number: "NÚMERO", address_complement: "REFERENCIAS", address_commune: "COMUNA" }.freeze

  def file_path
    ActiveStorage::Blob.service.path_for(file.key)
  end

  def opened_file
    if file.content_type.include?(XLSM_TYPE) || file.content_type.include?(XLSX_TYPE)
      xlsm_parser
    elsif file.content_type.include?(CSV_TYPE)
      csv_parser
    else
      raise 'File type not supported'
    end
  end

  def xlsm_parser
    xlsx = Roo::Spreadsheet.open(file_path, extension: :xlsx)
    xlsx.sheet(0).parse(HEADERS_DICTIONARY)
  end

  def csv_parser
    csv = CSV.read(file_path, encoding: "ISO-8859-1", headers: true,
      header_converters: lambda { |name| HEADERS_DICTIONARY.invert[name] }
    )
    csv.map { |row| row.to_h.compact }
  end

  def validate_trip_requests
    data = opened_file
    data.map do |record|
      trip_request = TripRequest.build_from_hash(record.merge(user_id: user_id, mass_upload_id: id))
      { record: record, trip_request: trip_request }
    end
  end
end
