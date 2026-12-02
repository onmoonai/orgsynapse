class CreateDealsDocumentsSourceRefs < ActiveRecord::Migration[8.1]
  def change
    create_table :deals do |t|
      t.references :tenant, null: false, foreign_key: true
      t.string :name, null: false
      t.string :stage, null: false, default: "open" # open | won | lost
      t.integer :amount_cents, null: false, default: 0
      t.string :currency, limit: 3, null: false, default: "USD"
      t.references :party, foreign_key: true # the customer
      t.date :expected_close_on
      t.timestamps
    end
    add_index :deals, [ :tenant_id, :stage ]

    create_table :documents do |t|
      t.references :tenant, null: false, foreign_key: true
      t.string :title, null: false
      t.string :doc_type, null: false, default: "note" # note | invoice | contract | email | policy
      t.text :content_text
      t.string :source_url
      t.timestamps
    end
    add_index :documents, [ :tenant_id, :doc_type ]

    # Provenance: every node/edge in the graph records where it came from.
    create_table :source_refs do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :sourceable, polymorphic: true, null: false
      t.string :source_system, null: false # quickbooks | xero | logo | csv_bank | manual | seed
      t.string :external_id, null: false
      t.datetime :synced_at, null: false
      t.decimal :confidence, precision: 5, scale: 4, default: 1.0
      t.timestamps
    end
    add_index :source_refs, [ :source_system, :external_id, :sourceable_type, :sourceable_id ], unique: true, name: "index_source_refs_unique_external"
    add_index :source_refs, [ :tenant_id, :source_system ]
  end
end
