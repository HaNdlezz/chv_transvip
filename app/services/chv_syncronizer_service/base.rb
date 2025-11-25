module ChvSyncronizerService
  class Base
    attr_accessor :connection_obj, :client, :data_table

    def initialize(props = {})
      self.connection_obj = props[:connection_obj] || Rails.application.credentials.dig(Rails.env.to_sym, :chv_db_credentials)
    end

    def open_conn
      self.client = TinyTds::Client.new(self.connection_obj)
      self.client.execute("SET ANSI_NULLS ON")
      self.client.execute("SET ANSI_WARNINGS ON")
    end

    def close_conn
      self.client.close
    end

    def query(str)
      open_conn
      result = self.client.execute(str).map do |row|
        row
      end
      close_conn
      result
    end

    def all
      query("SELECT * FROM #{self.data_table}")
    end

    def where(column, val)
      "SELECT * FROM #{self.data_table.split("WHERE").first} WHERE #{column} = '#{val}'"
    end
  end
end