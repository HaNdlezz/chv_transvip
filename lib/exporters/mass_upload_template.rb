require 'rubyXL/convenience_methods'

module Exporters
  module MassUploadTemplate
    def self.export_template(current_ability)
      @current_ability = current_ability
      xlsm_dir = "#{Rails.root}/lib/assets/mass_upload_template_8.xlsm"
      output_dir = "#{Rails.root}/public/templates/plantilla #{Time.now.strftime('%d-%m-%Y')}.xlsm"

      workbook = RubyXL::Parser.parse(xlsm_dir)
      insert_passengers(workbook)
      # insert_addresses(workbook)
      insert_cost_centers(workbook)
      insert_providers(workbook)
      insert_communes(workbook)
      insert_users(workbook)

      workbook.write(output_dir)
      output_dir
    end

    def self.insert_passengers(workbook)
      passenger_worksheet = workbook['Pasajeros']
      return unless passenger_worksheet

      @passengers = Passenger.accessible_by(@current_ability).where(active: true).order(full_name: :asc)
      @passengers.each_with_index do |passenger, index|
        passenger_worksheet.add_cell(index, 0, passenger.id)
        passenger_worksheet.add_cell(index, 1, passenger.full_name)
        passenger_worksheet.add_cell(index, 2, passenger.dni)
        passenger_worksheet.add_cell(index, 3, passenger.phone)
        # passenger_worksheet.add_cell(index, 3, passenger.formated_phone)
        passenger_worksheet.add_cell(index, 4, passenger.email)
        passenger_worksheet.add_cell(index, 5, passenger.shortened_name.gsub('.', ''))
      end
      # worksheet = workbook['Plantilla']
      # [*2..140].each do |index|
      #   worksheet.add_validation_list("I#{index}", @passengers.pluck(:full_name))
      # end
    end

    def self.insert_cost_centers(workbook)
      cost_worksheet = workbook['Centro de costos']
      return unless cost_worksheet

      @cost_centers = CostCenter.accessible_by(@current_ability).where(active: true).order(name: :asc)
      @cost_centers.each_with_index do |cost_center, index|
        cost_worksheet.add_cell(index, 0, cost_center.id)
        # cost_worksheet.add_cell(index, 1, cost_center.shortened_name)
        cost_worksheet.add_cell(index, 1, cost_center.name)
        cost_worksheet.add_cell(index, 2, cost_center.identification)
      end
      # worksheet = workbook['Plantilla']
      # [*2..140].each do |index|
      #   worksheet.add_validation_list("F#{index}", @cost_centers.pluck(:name))
      # end
    end

    def self.insert_addresses(workbook)
      address_worksheet = workbook['Direccion']
      return unless address_worksheet

      addresses_list = @passengers.joins(:addresses).map(&:addresses).sum
      return if addresses_list.blank? || addresses_list.zero?

      addresses_list.uniq.each_with_index do |address, index|
        address_worksheet.add_cell(index + 1, 0, address.id)
        address_worksheet.add_cell(index + 1, 1, address.full_address)
        address_worksheet.add_cell(index + 1, 2, address.passenger.full_name)
        address_worksheet.add_cell(index + 1, 3, address.passenger_id)
        address_worksheet.add_cell(index + 1, 4, address.passenger.shortened_name.gsub('.', ''))
      end
    end

    def self.insert_providers(workbook)
      provider_worksheet = workbook['Proveedor']
      return unless provider_worksheet

      @trip_providers = TripProvider.where(active: true).order(name: :asc)
      @trip_providers.each_with_index do |provider, index|
        provider_worksheet.add_cell(index, 0, provider.id)
        provider_worksheet.add_cell(index, 1, provider.name)
      end
      # worksheet = workbook['Plantilla']
      # [*2..140].each do |index|
      #   worksheet.add_validation_list("F#{index}", @trip_providers.pluck(:name))
      # end
    end

    def self.insert_communes(workbook)
      commune_worksheet = workbook['Comunas']
      return unless commune_worksheet

      @communes = Commune.short_list.order(name: :asc)
      @communes.each_with_index do |commune, index|
        commune_worksheet.add_cell(index, 0, commune.id)
        commune_worksheet.add_cell(index, 1, commune.name)
      end
      # worksheet = workbook['Plantilla']
      # [*2..140].each do |index|
      #   worksheet.add_validation_list("M#{index}", @communes.pluck(:name))
      # end
    end

    def self.insert_users(workbook)
      users_worksheet = workbook['Solicitantes']
      return unless users_worksheet

      @users = User.where(active: true).order(full_name: :asc).select { |user| user.has_role?(:colaborator) }
      @users.each_with_index do |user, index|
        users_worksheet.add_cell(index, 0, user.id)
        users_worksheet.add_cell(index, 1, user.full_name)
        users_worksheet.add_cell(index, 2, user.business_area&.name)
        users_worksheet.add_cell(index, 3, user.shortened_name.gsub('.', ''))
      end
      # worksheet = workbook['Plantilla']
      # [*2..140].each do |index|
      #   worksheet.add_validation_list("C#{index}", @users.pluck(:full_name))
      # end
    end
  end
end
