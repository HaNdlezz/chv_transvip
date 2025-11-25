module ChvSyncronizerService
  module PropMaps
    class Employee < ChvSyncronizerService::PropMaps::Base
      # attr_accessor *Passenger.allowed_attributes, :address_obj

      def initialize(props = {})
        map_props_into_attrs(props)
      end

      def map_props_into_attrs(props = {})
        self.dni = props['RUT']
        self.full_name = "#{props['NOMBRES']} #{props['APE_PAT']} #{props['APE_MAT']}"
        self.email = props['MAIL']
        self.boss_identifier = props['JEFATURA']
        self.charge_description = props['COD_CARGO']
        self.unit = props['UNIDAD_NEGOCIO']
        self.unit_description = props['DESCRIPCION_UNIDAD_NEGOCIO']

        self.address_obj = Address.normalizer("#{props['DIRECCION']} #{props['NOMCOMUNA']}" || '')

        # self.attr = props['COD_INTERNO']
        # self.attr = props['COD_EMPRESA']
        # self.attr = props['FECHA_CONTRATO']
        # self.attr = props['FECHA_FIN_CONTRATO']
        # self.attr = props['UNIDAD_NEGOCIO']
        # self.attr = props['COD_CARGO']
        # self.attr = props['COD_AGRUPA']
        # self.attr = props['TARJETA_NUMERO']
        # self.attr = props['HOLGURA_SOBRETIEMPO_ANT']
        # self.attr = props['HOLGURA_SOBRETIEMPO_POS']
        # self.attr = props['HOLGURA_ATRASO']
        # self.attr = props['TRATO_HHEE']
        # self.attr = props['STATUS']
        # self.attr = props['COD_MATRIZ']
        # self.attr = props['PROCESA']
        # self.attr = props['FESTIVO_AFECTA_TURNO']
        # self.attr = props['FORMA_TRABAJO']
        # self.attr = props['ACCION_CASINO']
        # self.attr = props['SUJETO_CONTROL']
        # self.attr = props['MULTIPLES_VALES']
        # self.attr = props['PORCENTAJE_1']
        # self.attr = props['PORCENTAJE_2']
        # self.attr = props['PORCENTAJE_3']
        # self.attr = props['PORCENTAJE_4']
        # self.attr = props['PORCENTAJE_5']
        # self.attr = props['TIPO_EMPLEADO']
        # self.attr = props['DERECHO_HEXTRA']
        # self.attr = props['FECHA_NACIMIENTO']
        # self.attr = props['MENSAJE_VALE']
        # self.attr = props['MIN_TOPE_HEXTRA']
        # self.attr = props['JORNADA_LABORAL']
        # self.attr = props['HOLGURA_SALIDA_ANTICIPADA']
        # self.attr = props['CRITERIO_MATRIZ']
        # self.attr = props['FOTO']
        # self.attr = props['FECHA_ACTUALIZACION']
        # self.attr = props['FESTIVO_REGIONAL']
        # self.attr = props['CALCULO_ESPECIAL']
        # self.attr = props['IMPRIME_VALE']
        # self.attr = props['ENVIA_COMPROBANTE_MAIL']
      end
    end
  end
end