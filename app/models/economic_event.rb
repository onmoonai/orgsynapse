# REA "Economic Event": the base class for sales invoices, purchase invoices
# and bank transactions. Amounts in integer cents — money is never a float.
class EconomicEvent < ApplicationRecord
  include TenantScoped
  include Provenance

  belongs_to :counterparty, class_name: "Party", optional: true
  belongs_to :account, optional: true
  has_many :event_line_items, dependent: :destroy

  validates :occurred_on, presence: true
  validates :amount_cents, numericality: { only_integer: true }
  validates :currency, presence: true, length: { is: 3 }
  validates :status, inclusion: { in: %w[open paid reconciled] }

  scope :between, ->(from, to) { where(occurred_on: from..to) }

  def self.total_cents = sum(:amount_cents)

  def amount = amount_cents / 100.0

  def to_s
    "#{type.demodulize} ##{reference || id} — #{ActiveSupport::NumberHelper.number_to_currency(amount, unit: currency)}"
  end
end
