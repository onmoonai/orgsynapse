ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

# Force the offline LLM provider in tests — never hit a real API from CI.
ENV.delete("OPENAI_API_KEY")
ENV["LLM_PROVIDER"] = "fake"

module ActiveSupport
  class TestCase
    parallelize(workers: 1)

    # Small helper factory for tenant + owner user.
    def create_tenant!(name: "Test Co", market: "uk")
      tenant = Tenant.create!(name:, market:)
      tenant
    end

    def create_user!(tenant:, email: "owner@example.com", password: "secret123")
      User.create!(email:, password:, display_name: email.split("@").first, tenant:, role: "owner")
    end

    def create_party!(tenant:, name:, roles: %w[customer], source: "xero", type: "Organization")
      Tenant.with(tenant) do
        party = Party.create!(tenant:, name:, type:)
        roles.each { |r| party.add_role!(r) }
        party.record_source!(source_system: source, external_id: "party:#{source}:#{party.id}")
        party
      end
    end

    def create_sales_invoice!(tenant:, party:, amount_cents:, on: Date.current, reference:)
      Tenant.with(tenant) do
        SalesInvoice.create!(tenant:, counterparty: party, amount_cents:, occurred_on: on,
                             currency: "GBP", reference:)
      end
    end
  end
end
