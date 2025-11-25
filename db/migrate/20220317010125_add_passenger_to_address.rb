class AddPassengerToAddress < ActiveRecord::Migration[7.0]
  def change
    add_reference :addresses, :passenger, index: true
  end
end