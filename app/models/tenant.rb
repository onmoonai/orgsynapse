# A client company. Every piece of knowledge in the graph belongs to a tenant.
class Tenant < ApplicationRecord
  has_many :users, dependent: :destroy
  has_many :parties, dependent: :destroy
  has_many :economic_events, dependent: :destroy
  has_many :items, dependent: :destroy
  has_many :deals, dependent: :destroy
  has_many :documents, dependent: :destroy
  has_many :accounts, dependent: :destroy
  has_many :connectors, dependent: :destroy
  has_many :entity_match_suggestions, dependent: :destroy
  has_many :conversations, dependent: :destroy
  has_many :audit_logs, dependent: :destroy

  MARKETS = %w[us uk tr].freeze
  CURRENCIES = { "us" => "USD", "uk" => "GBP", "tr" => "TRY" }.freeze
  CURRENCY_UNITS = { "us" => "$", "uk" => "£", "tr" => "₺" }.freeze

  def currency_code = CURRENCIES.fetch(market, "USD")
  def currency_unit = CURRENCY_UNITS.fetch(market, "$")

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true,
                   format: { with: /\A[a-z0-9-]+\z/, message: "only lowercase letters, digits and dashes" }
  validates :market, inclusion: { in: MARKETS }

  before_validation :normalize_slug

  # Run a block with Current.tenant set — the escape hatch for jobs and seeds
  # so TenantScoped models behave like request code.
  def self.with(tenant)
    old = Current.tenant
    Current.tenant = tenant
    yield
  ensure
    Current.tenant = old
  end

  def to_s = name

  private

  def normalize_slug
    self.slug = name.to_s.parameterize if slug.blank?
  end
end
