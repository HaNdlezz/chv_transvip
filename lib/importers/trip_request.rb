module Importers
  class TripRequest < Importers::Importer
    # HEADERS_DICTIONARY = { passenger_dni: "RUT PASAJERO", address_code: "DIRECCIÓN", scheduled_date: "FECHA",
    HEADERS_DICTIONARY = {
      id: "ID",
      scheduled_time_date: "FECHA",
      trip_type: "TIPO SERVICIO",
      username: "NOMBRE SOLICITANTE",
      cost_center_description: "CENTRO DE COSTO (SAP)",
      cost_center_name: "NOMBRE CECO",
      scheduled_time_time: "HORA PROGRAMADA SALIDA/LLEGADA",
      passenger_dni: "RUT Pasajero",
      passenger_full_name: "NOMBRE PASAJERO",
      address_street_with_number: "DIRECCION",
      address_complement: "DETALLE",
      address_commune: "COMUNA",
      contact_phone: "TELEFONO",
      arrival_time_date: "FECHA REAL",
      arrival_time_time: "HORA REAL",
      driver: "CONDUCTOR",
      state: "ESTADO"
    }.freeze

    def initialize(props = {})
      super
      self.headers = HEADERS_DICTIONARY
    end

    def validate_trip_requests
      data = opened_file
      data.map do |record|
        trip_request = ::TripRequest.update_from_hash(record)
        { record: record, trip_request: trip_request }
      end
    end
  end
end