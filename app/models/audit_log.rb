class AuditLog < ApplicationRecord
  include TenantScoped

  belongs_to :user, optional: true
  belongs_to :auditable, polymorphic: true, optional: true

  def self.record!(action, auditable: nil, details: {})
    create!(action:, auditable:, details:, user: Current.user, tenant: Current.tenant)
  end
end
