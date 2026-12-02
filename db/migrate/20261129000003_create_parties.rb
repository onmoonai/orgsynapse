class CreateParties < ActiveRecord::Migration[8.1]
  def change
    create_table :parties do |t|
      t.references :tenant, null: false, foreign_key: true
      t.string :type, null: false, default: "Organization" # Person | Organization (STI)
      t.string :name, null: false
      t.string :normalized_name, null: false # for entity resolution
      t.string :email
      t.string :phone
      t.string :tax_id
      t.string :country_code, limit: 2
      t.references :merged_into, foreign_key: { to_table: :parties }
      t.datetime :merged_at
      t.timestamps
    end
    add_index :parties, [ :tenant_id, :normalized_name ]
    add_index :parties, [ :tenant_id, :type ]

    create_table :party_roles do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :party, null: false, foreign_key: true
      t.string :role, null: false # customer | vendor | employee | bank
      t.timestamps
    end
    add_index :party_roles, [ :party_id, :role ], unique: true
    add_index :party_roles, [ :tenant_id, :role ]
  end
end
