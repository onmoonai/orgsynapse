# Runs a connector sync inside tenant context, records provenance counters,
# then re-runs entity resolution so new duplicates surface in the review queue.
class SyncConnectorJob < ApplicationJob
  queue_as :default

  def perform(connector)
    Tenant.with(connector.tenant) do
      counters = begin
        connector.adapter.sync!
      rescue => e
        connector.mark_error!(e.message)
        AuditLog.record!("connector.error", auditable: connector, details: { message: e.message })
        return
      end

      connector.update!(status: "active")
      connector.mark_synced!

      EntityResolution::Matcher.suggest_matches!(connector.tenant)
      AuditLog.record!("connector.sync", auditable: connector, details: counters)
      counters
    end
  end
end
