namespace :chv_sync do
  desc 'Employee data Syncronizer'
  task employee_extractor: :environment do
    chv_employee_client = ChvSyncronizerService::Entities::Employee.new
    chv_employee_client.all.each do |employee_from_db|
      begin
        employee_to_hash = ChvSyncronizerService::PropMaps::Employee.new(employee_from_db).to_h
        address_hash = employee_to_hash.delete('address_obj')

        passenger = Passenger.find_by(dni: employee_to_hash['dni'])
        if passenger
          passenger.update_columns(employee_to_hash)
        else
          passenger = Passenger.insert(employee_to_hash)
        end
        address = Address.find_by(street: address_hash['street'], passenger_id: passenger.id)
        if address
          address.update_columns(address_hash)
        else
          address = Address.insert(address_hash.merge(passenger_id: passenger.id))
        end
        puts "Registered: #{passenger.id}"
      rescue StandardError => exception
        # Rails.logger.error { "Error while trying to insert passenger via rake task" }
        # Rails.logger.error { "Trace: \n #{exception.backtrace.first(5).join("\n")}" }
        puts "Error while trying to insert passenger via rake task"
        puts "Trace: \n #{exception.backtrace.first(5).join("\n")}"
      end
    end
  end

  desc 'CeCos data Syncronizer'
  task cecos_extractor: :environment do
    chv_cecos_client = ChvSyncronizerService::Entities::CostCenter.new
    chv_cecos_client.all.each do |cecos_from_db|
      begin
        cecos_to_hash = ChvSyncronizerService::PropMaps::Cecos.new(cecos_from_db).to_h

        cecos = CostCenter.find_by(name: cecos_to_hash['name'])
        if cecos
          cecos.update_columns(cecos_to_hash)
        else
          cecos = CostCenter.insert(cecos_to_hash)
        end
        puts "Registered: #{cecos.id}"
      rescue StandardError => exception
        # Rails.logger.error { "Error while trying to insert cecos via rake task" }
        # Rails.logger.error { "Trace: \n #{exception.backtrace.first(5).join("\n")}" }
        puts "Error while trying to insert cecos via rake task"
        puts "Trace: \n #{exception.backtrace.first(5).join("\n")}"
      end
    end
  end

  desc 'Global syncronizer'
  task syncronizer: :environment do
    Rake::Task['chv_sync:employee_extractor'].invoke
    Rake::Task['chv_sync:cecos_extractor'].invoke
  end
end
