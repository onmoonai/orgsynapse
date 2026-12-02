# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_11_29_000007) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "accounts", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.string "name", null: false
    t.string "kind", default: "bank", null: false
    t.string "institution"
    t.string "currency", limit: 3, default: "USD", null: false
    t.string "last4", limit: 4
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id", "name"], name: "index_accounts_on_tenant_id_and_name", unique: true
    t.index ["tenant_id"], name: "index_accounts_on_tenant_id"
  end

  create_table "audit_logs", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "user_id"
    t.string "action", null: false
    t.string "auditable_type"
    t.bigint "auditable_id"
    t.jsonb "details", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["auditable_type", "auditable_id"], name: "index_audit_logs_on_auditable"
    t.index ["tenant_id", "created_at"], name: "index_audit_logs_on_tenant_id_and_created_at"
    t.index ["tenant_id"], name: "index_audit_logs_on_tenant_id"
    t.index ["user_id"], name: "index_audit_logs_on_user_id"
  end

  create_table "connectors", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.string "kind", null: false
    t.string "name", null: false
    t.string "status", default: "active", null: false
    t.text "config_json"
    t.datetime "last_synced_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "credentials_json"
    t.index ["tenant_id", "kind"], name: "index_connectors_on_tenant_id_and_kind"
    t.index ["tenant_id"], name: "index_connectors_on_tenant_id"
  end

  create_table "conversations", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "user_id"
    t.string "title"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id", "updated_at"], name: "index_conversations_on_tenant_id_and_updated_at"
    t.index ["tenant_id"], name: "index_conversations_on_tenant_id"
    t.index ["user_id"], name: "index_conversations_on_user_id"
  end

  create_table "deals", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.string "name", null: false
    t.string "stage", default: "open", null: false
    t.integer "amount_cents", default: 0, null: false
    t.string "currency", limit: 3, default: "USD", null: false
    t.bigint "party_id"
    t.date "expected_close_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["party_id"], name: "index_deals_on_party_id"
    t.index ["tenant_id", "stage"], name: "index_deals_on_tenant_id_and_stage"
    t.index ["tenant_id"], name: "index_deals_on_tenant_id"
  end

  create_table "documents", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.string "title", null: false
    t.string "doc_type", default: "note", null: false
    t.text "content_text"
    t.string "source_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id", "doc_type"], name: "index_documents_on_tenant_id_and_doc_type"
    t.index ["tenant_id"], name: "index_documents_on_tenant_id"
  end

  create_table "economic_events", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.string "type", null: false
    t.date "occurred_on", null: false
    t.integer "amount_cents", default: 0, null: false
    t.string "currency", limit: 3, default: "USD", null: false
    t.string "status", default: "open", null: false
    t.string "reference"
    t.text "description"
    t.bigint "counterparty_id"
    t.bigint "account_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_economic_events_on_account_id"
    t.index ["counterparty_id"], name: "index_economic_events_on_counterparty_id"
    t.index ["tenant_id", "occurred_on"], name: "index_economic_events_on_tenant_id_and_occurred_on"
    t.index ["tenant_id", "type", "status"], name: "index_economic_events_on_tenant_id_and_type_and_status"
    t.index ["tenant_id"], name: "index_economic_events_on_tenant_id"
  end

  create_table "entity_match_suggestions", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "party_id", null: false
    t.bigint "duplicate_party_id", null: false
    t.string "reason", null: false
    t.decimal "score", precision: 5, scale: 4, default: "0.0", null: false
    t.string "status", default: "pending", null: false
    t.datetime "resolved_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["duplicate_party_id"], name: "index_entity_match_suggestions_on_duplicate_party_id"
    t.index ["party_id", "duplicate_party_id"], name: "idx_on_party_id_duplicate_party_id_cbb20a8e85", unique: true
    t.index ["party_id"], name: "index_entity_match_suggestions_on_party_id"
    t.index ["tenant_id", "status"], name: "index_entity_match_suggestions_on_tenant_id_and_status"
    t.index ["tenant_id"], name: "index_entity_match_suggestions_on_tenant_id"
  end

  create_table "event_line_items", force: :cascade do |t|
    t.bigint "economic_event_id", null: false
    t.bigint "item_id"
    t.text "description"
    t.decimal "quantity", precision: 12, scale: 4, default: "1.0"
    t.integer "unit_price_cents", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["economic_event_id"], name: "index_event_line_items_on_economic_event_id"
    t.index ["item_id"], name: "index_event_line_items_on_item_id"
  end

  create_table "items", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.string "name", null: false
    t.string "sku"
    t.string "unit", default: "each"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id", "name"], name: "index_items_on_tenant_id_and_name", unique: true
    t.index ["tenant_id"], name: "index_items_on_tenant_id"
  end

  create_table "messages", force: :cascade do |t|
    t.bigint "conversation_id", null: false
    t.string "role", null: false
    t.text "content", null: false
    t.jsonb "citations", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conversation_id", "created_at"], name: "index_messages_on_conversation_id_and_created_at"
    t.index ["conversation_id"], name: "index_messages_on_conversation_id"
  end

  create_table "parties", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.string "type", default: "Organization", null: false
    t.string "name", null: false
    t.string "normalized_name", null: false
    t.string "email"
    t.string "phone"
    t.string "tax_id"
    t.string "country_code", limit: 2
    t.bigint "merged_into_id"
    t.datetime "merged_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["merged_into_id"], name: "index_parties_on_merged_into_id"
    t.index ["tenant_id", "normalized_name"], name: "index_parties_on_tenant_id_and_normalized_name"
    t.index ["tenant_id", "type"], name: "index_parties_on_tenant_id_and_type"
    t.index ["tenant_id"], name: "index_parties_on_tenant_id"
  end

  create_table "party_roles", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "party_id", null: false
    t.string "role", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["party_id", "role"], name: "index_party_roles_on_party_id_and_role", unique: true
    t.index ["party_id"], name: "index_party_roles_on_party_id"
    t.index ["tenant_id", "role"], name: "index_party_roles_on_tenant_id_and_role"
    t.index ["tenant_id"], name: "index_party_roles_on_tenant_id"
  end

  create_table "source_refs", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.string "sourceable_type", null: false
    t.bigint "sourceable_id", null: false
    t.string "source_system", null: false
    t.string "external_id", null: false
    t.datetime "synced_at", null: false
    t.decimal "confidence", precision: 5, scale: 4, default: "1.0"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["source_system", "external_id", "sourceable_type", "sourceable_id"], name: "index_source_refs_unique_external", unique: true
    t.index ["sourceable_type", "sourceable_id"], name: "index_source_refs_on_sourceable"
    t.index ["tenant_id", "source_system"], name: "index_source_refs_on_tenant_id_and_source_system"
    t.index ["tenant_id"], name: "index_source_refs_on_tenant_id"
  end

  create_table "tenants", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.string "market", default: "us", null: false
    t.datetime "activated_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_tenants_on_slug", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.bigint "tenant_id"
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "display_name", default: "", null: false
    t.string "role", default: "member", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["tenant_id"], name: "index_users_on_tenant_id"
  end

  add_foreign_key "accounts", "tenants"
  add_foreign_key "audit_logs", "tenants"
  add_foreign_key "audit_logs", "users"
  add_foreign_key "connectors", "tenants"
  add_foreign_key "conversations", "tenants"
  add_foreign_key "conversations", "users"
  add_foreign_key "deals", "parties"
  add_foreign_key "deals", "tenants"
  add_foreign_key "documents", "tenants"
  add_foreign_key "economic_events", "accounts"
  add_foreign_key "economic_events", "parties", column: "counterparty_id"
  add_foreign_key "economic_events", "tenants"
  add_foreign_key "entity_match_suggestions", "parties"
  add_foreign_key "entity_match_suggestions", "parties", column: "duplicate_party_id"
  add_foreign_key "entity_match_suggestions", "tenants"
  add_foreign_key "event_line_items", "economic_events"
  add_foreign_key "event_line_items", "items"
  add_foreign_key "items", "tenants"
  add_foreign_key "messages", "conversations"
  add_foreign_key "parties", "parties", column: "merged_into_id"
  add_foreign_key "parties", "tenants"
  add_foreign_key "party_roles", "parties"
  add_foreign_key "party_roles", "tenants"
  add_foreign_key "source_refs", "tenants"
  add_foreign_key "users", "tenants"
end
