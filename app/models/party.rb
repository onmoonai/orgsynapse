# REA "Agent": a person or organization that participates in economic events.
# Party is THE entity-resolution target — the same customer can arrive from
# QuickBooks, HubSpot and the bank feed under three different spellings.
class Party < ApplicationRecord
  include TenantScoped
  include Provenance

  has_many :party_roles, dependent: :destroy
  has_many :incoming_events, class_name: "EconomicEvent", foreign_key: :counterparty_id,
           dependent: :nullify, inverse_of: :counterparty
  has_many :deals, dependent: :nullify
  has_many :duplicate_suggestions, class_name: "EntityMatchSuggestion", foreign_key: :duplicate_party_id,
           dependent: :destroy, inverse_of: :duplicate_party

  belongs_to :merged_into, class_name: "Party", optional: true

  validates :name, presence: true
  validates :normalized_name, presence: true

  before_validation :normalize

  scope :merged, -> { where.not(merged_into_id: nil) }
  scope :active, -> { where(merged_into_id: nil) }
  scope :of_type, ->(type) { where(type: type) }
  scope :customers, -> { joins(:party_roles).where(party_roles: { role: "customer" }) }

  def person? = type == "Person"
  def organization? = type == "Organization"
  def merged? = merged_into_id.present?

  def roles = party_roles.pluck(:role)
  def add_role!(role) = party_roles.find_or_create_by!(role: role)

  def sales_invoices = incoming_events.where(type: "SalesInvoice")
  def purchase_invoices = incoming_events.where(type: "PurchaseInvoice")
  def bank_transactions = incoming_events.where(type: "BankTransaction")

  def total_for(event_type)
    incoming_events.where(type: event_type).sum(:amount_cents)
  end

  def to_s = name

  private

  def normalize
    self.name = name.to_s.strip
    self.normalized_name = EntityResolution::Matcher.normalize(name)
  end
end
