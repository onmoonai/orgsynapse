# Per-request context for multi-tenancy. ApplicationController assigns
# Current.user (from the session) and Current.tenant (from the user's company).
class Current < ActiveSupport::CurrentAttributes
  attribute :user
  attribute :tenant
  delegate :id, to: :tenant, prefix: true, allow_nil: true
end
