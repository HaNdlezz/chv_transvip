# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
#   movies = Movie.create([{ name: 'Star Wars' }, { name: 'Lord of the Rings' }])
#   Character.create(name: 'Luke', movie: movies.first)

# Regions and Communes
JSON.parse(File.read('db/chilean_cities.json')).each do |line|
  region = Region.find_or_create_by(name: line['region'])

  line['communes'].each do |commune|
    Commune.find_or_create_by(name: commune, region_id: region.id)
  end
end

%w[admin colaborator provider visit].each do |role_name|
  Role.find_or_create_by(name: role_name)
end

site_config = SiteConfig.new

site_config.main_title = "¡Bienvenid@ al Sistema de Solicitudes de Reparto y Recogida!"
site_config.main_description = "No olvides las condiciones básicas para solicitar movilización para tus colaboradores:\n
⁻ El beneficio de la movilización solamente es para viajes en los siguientes horarios:\n
  * Lunes a Viernes entre 22:00 y 07:00 horas.\n
  * Fin de semana y/o festivos entre 22:00 y 08:00 horas.\n
⁻ Las solicitudes de movilización se aceptan hasta las 19:00 horas. Luego de este horario, queda a criterio del proveedor si aceptar o no el viaje.\n
⁻ Si el proveedor no acepta la realización del viaje, puedes solicitar un Cabify desde tu cuenta para el colaborador."
site_config.save

# Development data
DEVELOPMENT_ENVS = %w[development staging]

user = User.find_or_create_by(email: "admin@chv.cl", username: "Administrador")
user.password = '123456'
user.save!
user.add_role(:admin)
if Rails.env.in?(DEVELOPMENT_ENVS)
  passenger1 = Passenger.find_or_create_by(full_name: 'Esteban Rodríguez', dni: '15943970‑4', email: 'esteban@test.cl', phone: '56964646464')
  passenger2 = Passenger.find_or_create_by(full_name: 'Michel Szinavel', dni: '8372046‑8', email: 'michel@test.cl', phone: '56952525252')
  passenger3 = Passenger.find_or_create_by(full_name: 'Alex Rodríguez', dni: ' 16887941-5', email: 'alex@test.cl', phone: '56914141414')

  commune1 = Commune.find_by name: 'Santiago'
  commune2 = Commune.last
  commune3 = Commune.second

  address1_passenger1 = passenger1.addresses.find_or_create_by(commune: commune1, street: 'Las cañas', number: '687')
  address2_passenger1 = passenger1.addresses.find_or_create_by(commune: commune1, street: 'Arturo prat', number: '1154')
  address1_passenger2 = passenger2.addresses.find_or_create_by(commune: commune2, street: 'Nueva tres', number: '1453')
  address2_passenger2 = passenger2.addresses.find_or_create_by(commune: commune2, street: 'Nueva de Matte', number: '503')
  address1_passenger3 = passenger3.addresses.find_or_create_by(commune: commune3, street: 'Los Aromos', number: '744')
  address2_passenger3 = passenger3.addresses.find_or_create_by(commune: commune3, street: 'Las Lilas', number: '3250')

  5.times do |t|
    TripProvider.find_or_create_by(name: "Transportes#{t}", contact_email: "provider#{t}@test.cl", contact_phone: "5697854693#{t}")
    CostCenter.find_or_create_by(name: "CC00#{t}", user: user)
    Driver.create!(trip_provider: TripProvider.get_random_record, full_name: "Conductor#{t}", email: "driver#{t}@test.cl", phone: "5694582512#{t}")
  end

  50.times do |t|
    scheduled_time = Time.current + 1.days
    passenger = Passenger.get_random_record
    next if passenger.addresses.blank?

    address = passenger.addresses.get_random_record
    trip_provider = TripProvider.get_random_record
    cost_center = CostCenter.get_random_record
    contact_phone = t.to_s.length == 1 ? "5693141000#{t}" : "569314100#{t}"

    TripRequest.create!(
      user: user,
      passenger: passenger,
      address: address,
      cost_center: cost_center,
      scheduled_time: scheduled_time,
      trip_provider: trip_provider,
      contact_phone: contact_phone,
      contact_email: "test#{t}@test.com",
      trip_type: TripRequest.trip_types.map { |k, _v| k }.sample
    )
  end

  [
    { dni: '011.972.685-9', full_name: 'SARAVIA MELLA ALEXIS ANTONIO', email: 'alexis.saravia@chilevision.cl' },
    { dni: '012.898.060-1', full_name: 'VILLEGAS NAVARRETE FABIOLA ELIANA', email: 'fabiola.villegas@chilevision.cl' },
    { dni: '013.743.416-4', full_name: 'CASTRO OCHOA LUIS', email: 'luis.castro@chilevision.cl' },
    { dni: '015.380.041-3', full_name: 'SOTO HENRIQUEZ LUIS ALBERTO', email: 'luis.soto@chilevision.cl' },
    { dni: '014.123.944-9', full_name: 'GONZALEZ FLORES MARCELO ORLANDO', email: 'marcelo.o.gonzalez@chilevision.cl' },
    { dni: '012.669.319-2', full_name: 'AHUMADA CABELLO PAULO ANDRES', email: 'paulo.ahumada@chilevision.cl' },
    { dni: '014.164.651-6', full_name: 'GONZALEZ CAMPOS RICARDO HUMBERTO', email: 'ricardo.gonzalez@chilevision.cl' },
    { dni: '018.063.134-8', full_name: 'LEAL ALFARO RODRIGO MIGUEL', email: 'rodrigo.Leal@chilevision.cl' },
    { dni: '019.309.718-9', full_name: 'AVALOS SALAS MARIA CATALINA', email: 'catalina.avalos@chilevision.cl' }
  ].each do |chv_user|
    user = User.find_by(chv_user)

    User.create(chv_user.merge(
      username: chv_user[:email].split('@').first,
      password: 'password',
      password_confirmation: 'password'
    )) unless user
  end
end

