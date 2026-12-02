require "test_helper"

class PartyTest < ActiveSupport::TestCase
  setup do
    @tenant = create_tenant!
  end

  test "normalizes names for entity resolution" do
    party = create_party!(tenant: @tenant, name: "  Fabrikam Logistics Ltd. ")
    assert_equal "fabrikam logistics", party.normalized_name
  end

  test "accumulates roles without duplicates" do
    party = create_party!(tenant: @tenant, name: "Contoso", roles: %w[customer])
    party.add_role!("customer")
    party.add_role!("vendor")
    assert_equal %w[customer vendor], party.roles.sort
  end

  test "totals sales per party" do
    party = create_party!(tenant: @tenant, name: "Contoso")
    create_sales_invoice!(tenant: @tenant, party:, amount_cents: 12_500, reference: "INV-1")
    create_sales_invoice!(tenant: @tenant, party:, amount_cents: 3_000, reference: "INV-2")

    Tenant.with(@tenant) { assert_equal 15_500, party.reload.total_for("SalesInvoice") }
  end

  test "records provenance" do
    party = create_party!(tenant: @tenant, name: "Contoso", source: "xero")
    assert_equal "xero", party.primary_source&.source_system
    assert party.citations.first.key?("source_system")
  end
end
