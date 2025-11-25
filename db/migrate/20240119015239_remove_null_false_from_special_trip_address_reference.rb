class RemoveNullFalseFromSpecialTripAddressReference < ActiveRecord::Migration[7.0]
  def change
    change_column_null :special_trips, :address_id, true
  end
end
