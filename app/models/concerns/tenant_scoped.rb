# Tenant-scoped models automatically filter by Current.tenant inside a request
# and inside `Tenant.with(tenant) { ... }` blocks used by jobs and seeds.
module TenantScoped
  extend ActiveSupport::Concern

  included do
    belongs_to :tenant
    default_scope -> { where(tenant_id: Current.tenant_id) if Current.tenant_id }
    validates :tenant_id, presence: true
  end
end
