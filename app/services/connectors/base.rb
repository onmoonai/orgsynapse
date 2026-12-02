# Connector abstraction: every source system adapter normalizes its data into
# the canonical ontology (Party, EconomicEvent, Account, …) and upserts it
# idempotently, recording provenance. A new market = a new adapter (see plan).
module Connectors
  class Base
    attr_reader :connector

    delegate :tenant, :credentials, to: :connector

    def initialize(connector)
      @connector = connector
    end

    # Subclasses implement #sync! which:
    #  1. reads from the source system,
    #  2. calls #upsert_party / #upsert_event with source_system + external_id,
    #  3. returns a hash of counters, e.g. { parties: 3, events: 10 }.
    def sync!
      raise NotImplementedError, "#{self.class} must implement #sync!"
    end

    protected

    # Idempotent upsert keyed on (source_system, external_id).
    def upsert_party(attributes, source_system:, external_id:)
      tenant_id = tenant.id
      existing = find_by_source_ref(tenant_id, "Party", source_system, external_id)

      party = existing || Party.new(attributes.slice(:type, :name, :email, :phone, :tax_id, :country_code))
      party.tenant_id = tenant_id
      party.save!
      party.record_source!(source_system:, external_id:)
      party
    end

    def upsert_event(attributes, source_system:, external_id:)
      tenant_id = tenant.id
      existing = find_by_source_ref(tenant_id, "EconomicEvent", source_system, external_id)

      event = existing || EconomicEvent.new
      event.tenant_id = tenant_id
      event.assign_attributes(attributes.slice(:type, :occurred_on, :amount_cents, :currency,
                                               :status, :reference, :description, :counterparty_id, :account_id))
      event.save!
      event.record_source!(source_system:, external_id:)
      event
    end

    def find_by_source_ref(tenant_id, sourceable_type, source_system, external_id)
      ref = SourceRef.find_by(tenant_id:, sourceable_type:, source_system:, external_id:)
      ref && sourceable_type.constantize.unscoped.find(ref.sourceable_id)
    end

    def parse_money(string, default: 0)
      cleaned = string.to_s.gsub(/[^0-9.,-]/, "").tr(",", ".")
      (cleaned.to_f * 100).round
    rescue ArgumentError
      default
    end

    def parse_date(string, default: Date.current)
      Date.parse(string.to_s)
    rescue ArgumentError, TypeError
      default
    end
  end
end
