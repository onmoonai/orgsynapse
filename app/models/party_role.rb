class PartyRole < ApplicationRecord
  include TenantScoped

  ROLES = %w[customer vendor employee bank].freeze

  belongs_to :party
  validates :role, inclusion: { in: ROLES }

  # Roles can be created from jobs where Current.tenant is unset —
  # derive the tenant from the party instead.
  before_validation { self.tenant_id ||= party&.tenant_id }
end
