class Commune < ApplicationRecord
  include Spreadsheetable
  belongs_to :region

  default_scope -> { where(available: true) }

  class << self
    def allowed_attributes
      Commune.new.attributes.keys.map(&:to_sym)
    end

    def translated_availables
      [true, false].map do |obj|
        [ I18n.t("activerecord.attributes.commune.availables.#{obj}"),
          obj
        ]
      end
    end

    def filter_sym
      :name_cont
    end

    def white_list_names
      "Providencia,Ñuñoa,Santiago Centro,San Joaquín,Macul,Recoleta,Conchalí,Independencia,Huechuraba,Quilicura,Lampa,Batuco,La Dehesa,Lo Barnechea,Las Condes,Vitacura,La Reina,Peñalolén,San Miguel,La Cisterna,Renca,Cerro Navia,Quinta Normal,Lo Espejo,Pedro Aguirre Cerda,Estación Central,Pudahuel,Lo Prado,Maipú,Cerrillos,Puente Alto,La Florida,Nos,San Bernardo,La Pintana,La Granja,El Bosque,San Ramón,Aeropuerto,Paine,Buin,Calera de Tango,Peñaflor,Padre Hurtado,San José de Maipo,Pirque,Tiltil,Isla de Maipo,El Monte,Colina,Noviciado,Mallaco,Melipilla,Talagante,Villa Alemana,San Felipe,Los Andes,Curacaví"
    end

    def short_list
      where(name: white_list_names.split(','))
    end
  end

  def translated_available
    available ? I18n.t("activerecord.attributes.commune.availables.#{available}") : ''
  end

  def short_list_cont
    return false unless name

    self.class.send('white_list_names').include? name
  end

  def translated_short_list_cont
    I18n.t("activerecord.attributes.commune.short_list_conts.#{short_list_cont}")
  end
end
