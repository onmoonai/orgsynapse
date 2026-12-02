class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.references :tenant, null: true, foreign_key: true # null until owner onboards a company
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :display_name, null: false, default: ""
      t.string :role, null: false, default: "member" # owner | admin | member
      t.timestamps
    end
    add_index :users, :email, unique: true
  end
end
