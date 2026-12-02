# A connected source system for a tenant. Secrets (API keys etc.) are stored in
# an encrypted attribute; `kind` maps to a Connectors::* adapter.
class Connector < ApplicationRecord
  include TenantScoped

  encrypts :credentials_json

  KINDS = {
    "csv_bank"     => "CSV bank feed (CAMT/CSV export)",
    "quickbooks"   => "QuickBooks Online (US)",
    "xero"         => "Xero (UK)",
    "logo"         => "Logo (TR)",
    "hubspot"      => "HubSpot CRM"
  }.freeze

  belongs_to :tenant

  validates :kind, inclusion: { in: KINDS.keys }
  validates :name, presence: true
  validates :status, inclusion: { in: %w[active error disabled] }

  def credentials
    JSON.parse(credentials_json || "{}")
  end

  def credentials=(hash)
    self.credentials_json = JSON.generate(hash || {})
  end

  def adapter
    "Connectors::#{kind.camelize}".constantize.new(self)
  end

  def mark_synced!
    update!(last_synced_at: Time.current)
  end

  def mark_error!(message)
    update!(status: "error", config_json: JSON.generate({ error: message }))
  end
end
