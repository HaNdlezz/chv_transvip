namespace :chv_data_load do
  desc 'Read and load passengers file containing data'
  task passenger_data_load: :environment do
    puts "========= INIT PASSENGER DATA LOAD PROCESS ==============="
    table = CSV.parse(File.read(Rails.root.join('lib', 'data', 'passengers_update_04_05_2022.csv')), headers: true)
    row_count = table.size
    puts "File readed and parsed a total of #{row_count} rows"
    table.each_with_index do |row, index|
      puts "processing #{index + 1} of #{row_count}"
      begin
        row = row.to_h
        puts row
        passenger = Passenger.find_by(full_name: row['full_name'])
        row.delete('id')
        row.delete("﻿id")
        if passenger
          puts "passenger found, updating..."
          passenger.update_columns(row)
        else
          puts "passenger not found, creating..."
          Passenger.insert(row)
        end
        puts "success"
      rescue StandardError => e
        puts "failed #{e.message}"
      end
    end
    puts "========= END PASSENGER DATA LOAD PROCESS ==============="
  end

  desc 'Read and load cost_centers file containing data'
  task cost_center_data_load: :environment do
    puts "========= INIT COST CENTER DATA LOAD PROCESS ==============="
    table = CSV.parse(File.read(Rails.root.join('lib', 'data', 'cost_centers_update_04_05_2022.csv')), headers: true)
    row_count = table.size
    puts "File readed and parsed a total of #{row_count} rows"
    table.each_with_index do |row, index|
      puts "processing #{index + 1} of #{row_count}"
      begin
        row = row.to_h
        row['active'] = row['active']&.to_i == 0 ? false : true
        cost_center = CostCenter.find_by(name: row['name'])
        row.delete('id')
        if cost_center
          puts "cost_center found, updating..."
          cost_center.update_columns(row)
        else
          puts "cost_center not found, creating..."
          CostCenter.insert(row)
        end
        puts "success"
      rescue StandardError => e
        puts "failed #{e.message}"
      end
    end
    puts "========= END COST CENTER DATA LOAD PROCESS ==============="
  end

  desc 'Read and load business area file containing data'
  task business_area_data_load: :environment do
    puts "========= INIT BUSINESS AREA DATA LOAD PROCESS ==============="
    table = CSV.parse(File.read(Rails.root.join('lib', 'data', 'business_area_data_21_03_2023.csv')), headers: true)
    row_count = table.size
    puts "File readed and parsed a total of #{row_count} rows"
    table.each_with_index do |row, index|
      puts "processing #{index + 1} of #{row_count}"
      begin
        row = row.to_h
        email = row['email']
        row.delete('email')
        business_area = BusinessArea.find_by(name: row['name'])
        row.delete('id')
        if business_area
          puts "business_area found, updating..."
          business_area.update_columns(row)
        else
          puts "business_area not found, creating..."
          puts row
          business_area = BusinessArea.insert(row)
        end
        user = User.find_by(email: email)
        business_area = BusinessArea.find_by(name: row['name'])
        user.update_columns(business_area_id: business_area.id) if user && business_area
        puts "success"
      rescue StandardError => e
        puts "failed #{e.message}"
      end
    end
    puts "========= END BUSINESS AREA DATA LOAD PROCESS ==============="
  end

  desc 'Read and load cost_centers file containing data'
  task cost_center_data_load_v2: :environment do
    puts "========= INIT COST CENTER DATA LOAD PROCESS ==============="
    table = CSV.parse(File.read(Rails.root.join('lib', 'data', 'cost_centers_data_21_03_2023.csv')), headers: true)
    row_count = table.size
    puts "File readed and parsed a total of #{row_count} rows"
    table.each_with_index do |row, index|
      puts "processing #{index + 1} of #{row_count}"
      begin
        row = row.to_h
        row['active'] = row['active']&.to_i == 0 ? false : true
        row['user_id'] = row['user_id']&.to_i == 0 ? User.first&.id : row['user_id']
        cost_center = CostCenter.find_by(name: row['name'])
        row.delete('id')
        if cost_center
          puts "cost_center found, updating..."
          cost_center.update_columns(row)
        else
          puts "cost_center not found, creating..."
          CostCenter.insert(row)
        end
        puts "success"
      rescue StandardError => e
        puts "failed #{e.message}"
      end
    end
    puts "========= END COST CENTER DATA LOAD PROCESS ==============="
  end

  desc 'Read and load drivers file containing data'
  task driver_data_load: :environment do
    puts "========= INIT DRIVERS DATA LOAD PROCESS ==============="
    table = CSV.parse(File.read(Rails.root.join('lib', 'data', 'drivers_data_21_03_2023.csv')), headers: true)
    row_count = table.size
    puts "File readed and parsed a total of #{row_count} rows"
    table.each_with_index do |row, index|
      puts "processing #{index + 1} of #{row_count}"
      begin
        row = row.to_h
        row['trip_provider_id'] = row['trip_provider_id'].blank? ? TripProvider.first&.id : row['trip_provider_id']
        driver = Driver.find_by(full_name: row['full_name'])
        row.delete('id')
        if driver
          puts "driver found, updating..."
          driver.update_columns(row)
        else
          puts "driver not found, creating..."
          Driver.insert(row)
        end
        puts "success"
      rescue StandardError => e
        puts "failed #{e.message}"
      end
    end
    puts "========= END DRIVER DATA LOAD PROCESS ==============="
  end

  desc 'Read and load cost_centers file containing data'
  task cost_center_data_load_v3: :environment do
    puts "========= INIT COST CENTER DATA LOAD PROCESS AND TRANSFERING COST CENTER OWNERSHIP ==============="
    table = CSV.parse(File.read(Rails.root.join('lib', 'data', 'cost_centers_update_18_04_2023.csv')), headers: true)
    row_count = table.size
    puts "File readed and parsed a total of #{row_count} rows"
    table.each_with_index do |row, index|
      puts "processing #{index + 1} of #{row_count}"
      begin
        row = row.to_h
        puts "find cost center by its identification..."
        cost_centers = CostCenter.where(name: row['identification'])
        if cost_centers
          puts "cost_center found, updating..."
          cost_centers.update_columns(row)
        else
          puts "finding cost center by name..."
          cost_center = CostCenter.where(name: row['name'])
          if cost_centers
            puts "cost_center found, updating..."
            cost_centers.update_columns(row)
          else
            puts "cost_center not found, creating..."
            CostCenter.insert(row)
          end
        end
        cost_centers = CostCenter.where(name: row['name'])
        if cost_centers.size > 1
          sorted = cost_centers.sort
          sorted.each_with_index do |cost_center, index|
            next if index.zero?

            cost_center.trip_requests.each { |tr| tr.update_columns(cost_center_id: sorted[0].id) }
            cost_center.destroy if cost_center.trip_requests.size.zero?
          end
        end
        puts "success"
      rescue StandardError => e
        puts "failed #{e.message}"
      end
    end
    puts "========= END COST CENTER DATA LOAD PROCESS ==============="
  end

  desc 'Read and load users file containing data'
  task new_passengers_data: :environment do
    puts "========= INIT USER DATA LOAD PROCESS ==============="
    table = CSV.parse(File.read(Rails.root.join('lib', 'data', 'passengers_update_30_10_2023.csv')), headers: true)
    row_count = table.size
    puts "File readed and parsed a total of #{row_count} rows"
    bosses_data = []
    business_datas = []

    table.each_with_index do |row, index|
      next unless row['boss_identifier_name'] && row['business_area_name']

      bosses_data << {
        name: row['boss_identifier_name'],
        business_area_name: row['business_area_name'],
        email: row['boss_identifier_email']&.downcase
      }
      business_datas << row['business_area_name']
    end

    business_datas = business_datas.uniq.map.with_index do |business_data, index|
      business_data = {
        description: business_data,
        name: business_data
      }
      BusinessArea.find_or_create_by(business_data)
    end


    bosses_data_rows = bosses_data.uniq { |w,x| w }.size

    bosses_data = bosses_data.uniq { |w,x| w }.map.with_index do |boss_data, index|
      next unless boss_data[:name] && boss_data[:business_area_name]

      puts "doing boss #{index + 1} from #{bosses_data_rows} with: #{boss_data}"

      boss_identifier = boss_data[:name].split(' ').map(&:downcase).join("_")
      username = "#{boss_identifier}"
      business = business_datas.find { |business| business.name == boss_data[:business_area_name] }
      business_name = business&.name&.split(' ')&.map(&:downcase)&.join("_")
      boss_data = {
        full_name: boss_data[:name],
        email: boss_data[:email] || "#{username}@paramount.com",
        username: username,
        boss_identifier: boss_identifier,
        business_area_id: business&.id
      }
      user = User.find_by(email: boss_data[:email])
      if user
        user.update_columns(boss_data)
      else
        user = User.create(boss_data)
      end
      user.update(
        password: 'password'
      )
      user.remove_role(:visit)
      user.add_role(:colaborator) unless user.has_role?(:colaborator)
      user
    end

    table.each_with_index do |row, index|
      puts "processing #{index + 1} of #{row_count}"
      begin
        row = row.to_h
        # puts row

        boss = bosses_data.find { |boss| boss.full_name == row['boss_identifier_name'] }

        addresses_attributes = Address.normalizer("#{row['address']} #{row['commune_name']}")
        data_equivalence = {
          full_name: "#{row["﻿name"] || row["name"]} #{row['last_name']}",
          dni: row['dni'],
          phone: row['phone'],
          email: row['email'],
          boss_identifier: boss&.boss_identifier,
          user_id: boss&.id
        }
        passenger = Passenger.find_by(dni: data_equivalence[:dni]) || Passenger.find_by(full_name: data_equivalence[:full_name])
        data_equivalence.delete('id')
        data_equivalence.delete("﻿id")
        if passenger
          # puts "passenger found, updating..."
          passenger.update_columns(data_equivalence)
        else
          # puts "passenger not found, creating..."
          Passenger.insert(data_equivalence)
        end
        new_passenger = Passenger.find_by(dni: data_equivalence[:dni]) || Passenger.find_by(full_name: data_equivalence[:full_name])
        if new_passenger
          new_passenger.addresses.create(addresses_attributes) unless new_passenger.addresses.where(street: addresses_attributes[:street]).size.positive?
        end
        # puts "success"
      rescue StandardError => e
        puts "failed #{e.message}"
      end
    end
    puts "========= END PASSENGER DATA LOAD PROCESS ==============="
  end

  desc 'load transport_fees from chv data'
  task load_transport_fees: :environment do
    puts "========= INIT TRANSPORT FEES LOAD PROCESS ==============="
    table = CSV.parse(File.read(Rails.root.join('lib', 'data', 'transport_fees_2023.csv')), headers: true)
    row_count = table.size
    puts "File readed and parsed a total of #{row_count} rows"

    def row_to_obj(row)
      {
        sector: row['Sector'],
        commune_id: Commune.where('LOWER(name) = ?', row['Comuna']&.downcase).first&.id,
        single_fee: row['Individual'].to_f * 1.039,
        multi_fee: row['Grupal'].to_f * 1.039
      }
    end

    table.each_with_index do |row, index|
      begin
        obj = row_to_obj(row)
        raise if obj[:commune_id].blank?

        found_transport_fee = TransportFee.where(sector: obj[:sector], commune_id: obj[:commune_id])
        if found_transport_fee.exists?
          found_transport_fee.update_columns(obj)
          puts "Updating #{obj[:commune_id]} - #{obj[:sector]}"
        else
          puts "Creating #{obj[:commune_id]} - #{obj[:sector]}"
          TransportFee.create(obj)
        end
      rescue StandardError => e
        puts "Couldn't create transport fee for #{row['Comuna']} because:\n #{e.message} | we suggest to use database names instead to ensure data existance"
      end
    end

    puts "========= END TRANSPORT FEES LOAD PROCESS ==============="
  end
end