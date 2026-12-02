class CreateTenants < ActiveRecord::Migration[8.1]
  def change
    create_table :tenants do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.string :market, null: false, default: "us" # us | uk | tr — decides default connectors
      t.datetime :activated_at
      t.timestamps
    end
    add_index :tenants, :slug, unique: true
  end
end
