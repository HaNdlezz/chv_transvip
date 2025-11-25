module Importers
  class TransportFee < Importers::Importer
    HEADERS_DICTIONARY = {
      id: "ID",
      sector: "Sector",
      commune_id: "Comuna",
      single_fee: "Individual",
      multi_fee: "Grupal"
    }.freeze

    def initialize(props = {})
      super
      self.headers = HEADERS_DICTIONARY
    end

    def validate_data
      data = opened_file
      data.map do |record|
        transport_fee = load_from_hash(record)
        { record: record, transport_fee: transport_fee }
      end
    end

    protected

    def load_from_hash(hash)
      @hash = hash
      @transport_fee = nil
      @transport_fee = ::TransportFee.find_by(id: @hash[:id]) || ::TransportFee.new
      load_hash
      return unless @transport_fee

      @transport_fee.errors.add(:sector, "No hay información necesaria") if validate_all_together
      validate_commune
      @transport_fee
    end

    def load_hash
      @hash.each do |attr, val|
        @transport_fee.send("#{attr}=", val) unless attr.to_s == 'id'
      end
    end

    def validate_commune
      @transport_fee.commune_id = Commune.where('id = ? OR LOWER(name) = ?', @hash[:commune_id], @hash[:commune_id].to_s.strip&.downcase).first&.id || Commune.first&.id
      @transport_fee.errors.add(:commune_id, "No existe comuna con #{@hash[:commune_id]}") unless @transport_fee.commune_id
    end

    def validate_all_together
      @transport_fee.errors.add(:sector, "Sector no especificado/a") unless @hash[:sector]
      @transport_fee.errors.add(:single_fee, "Tarifa simple no especificado/a") unless @hash[:single_fee]
      @transport_fee.errors.add(:multi_fee, "Tarifa grupal no especificado/a") unless @hash[:multi_fee]
      @hash[:sector].blank? && @hash[:commune].blank? && @hash[:single_fee].blank? && @hash[:multi_fee].blank?
    end
  end
end