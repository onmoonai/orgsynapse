class Account < ApplicationRecord
  include TenantScoped
  include Provenance

  has_many :economic_events, dependent: :nullify

  validates :name, presence: true
  validates :kind, inclusion: { in: %w[bank ledger] }
  validates :currency, presence: true, length: { is: 3 }
end
