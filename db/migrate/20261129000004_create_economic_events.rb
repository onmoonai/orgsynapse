class CreateEconomicEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :accounts do |t|
      t.references :tenant, null: false, foreign_key: true
      t.string :name, null: false
      t.string :kind, null: false, default: "bank" # bank | ledger
      t.string :institution
      t.string :currency, limit: 3, null: false, default: "USD"
      t.string :last4, limit: 4
      t.timestamps
    end
    add_index :accounts, [ :tenant_id, :name ], unique: true

    # REA "Economic Events": sales invoices, purchase invoices, bank transactions.
    create_table :economic_events do |t|
      t.references :tenant, null: false, foreign_key: true
      t.string :type, null: false # SalesInvoice | PurchaseInvoice | BankTransaction (STI)
      t.date :occurred_on, null: false
      t.integer :amount_cents, null: false, default: 0
      t.string :currency, limit: 3, null: false, default: "USD"
      t.string :status, null: false, default: "open" # open | paid | reconciled
      t.string :reference
      t.text :description
      t.references :counterparty, foreign_key: { to_table: :parties }
      t.references :account, foreign_key: true # bank/ledger account
      t.timestamps
    end
    add_index :economic_events, [ :tenant_id, :occurred_on ]
    add_index :economic_events, [ :tenant_id, :type, :status ]

    create_table :items do |t|
      t.references :tenant, null: false, foreign_key: true
      t.string :name, null: false
      t.string :sku
      t.string :unit, default: "each"
      t.timestamps
    end
    add_index :items, [ :tenant_id, :name ], unique: true

    create_table :event_line_items do |t|
      t.references :economic_event, null: false, foreign_key: true
      t.references :item, foreign_key: true
      t.text :description
      t.decimal :quantity, precision: 12, scale: 4, default: 1
      t.integer :unit_price_cents, null: false, default: 0
      t.timestamps
    end
  end
end
