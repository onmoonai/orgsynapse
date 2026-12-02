class CreateConnectorsEntityMatchesChatAudit < ActiveRecord::Migration[8.1]
  def change
    # Credential vault entry. Secrets are encrypted at rest (Rails encrypted
    # attributes); kind decides which Connectors::* adapter to instantiate.
    create_table :connectors do |t|
      t.references :tenant, null: false, foreign_key: true
      t.string :kind, null: false # csv_bank | quickbooks | xero | logo | hubspot
      t.string :name, null: false
      t.string :status, null: false, default: "active" # active | error | disabled
      t.text :config_json # non-secret per-connector config (e.g. CSV column mapping)
      t.datetime :last_synced_at
      t.timestamps
    end
    add_index :connectors, [ :tenant_id, :kind ]

    # Entity resolution suggestions: "these two Parties look like the same
    # company/customer" — a human accepts or rejects in the review queue.
    create_table :entity_match_suggestions do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :party, null: false, foreign_key: true # survivor (kept)
      t.references :duplicate_party, null: false, foreign_key: { to_table: :parties }
      t.string :reason, null: false
      t.decimal :score, precision: 5, scale: 4, null: false, default: 0
      t.string :status, null: false, default: "pending" # pending | accepted | rejected
      t.datetime :resolved_at
      t.timestamps
    end
    add_index :entity_match_suggestions, [ :tenant_id, :status ]
    add_index :entity_match_suggestions, [ :party_id, :duplicate_party_id ], unique: true

    create_table :conversations do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :user, foreign_key: true
      t.string :title
      t.timestamps
    end
    add_index :conversations, [ :tenant_id, :updated_at ]

    create_table :messages do |t|
      t.references :conversation, null: false, foreign_key: true
      t.string :role, null: false # user | assistant
      t.text :content, null: false
      t.jsonb :citations, default: {}
      t.timestamps
    end
    add_index :messages, [ :conversation_id, :created_at ]

    create_table :audit_logs do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :user, foreign_key: true
      t.string :action, null: false # e.g. "connector.sync", "entity_match.accept", "chat.message"
      t.references :auditable, polymorphic: true
      t.jsonb :details, default: {}
      t.timestamps
    end
    add_index :audit_logs, [ :tenant_id, :created_at ]
  end
end
