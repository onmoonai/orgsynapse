require "test_helper"

class EntityResolutionTest < ActiveSupport::TestCase
  setup do
    @tenant = create_tenant!
  end

  test "normalize strips legal suffixes and punctuation" do
    assert_equal EntityResolution::Matcher.normalize("ACME, Inc."),
                 EntityResolution::Matcher.normalize("Acme Limited")
    assert_equal "acme", EntityResolution::Matcher.normalize("ACME")
  end

  test "similarity detects the same company with different spellings" do
    assert_in_delta 1.0,
                    EntityResolution::Matcher.similarity("Fabrikam Logistics", "Fabrikam Logistics Ltd."), 0.01
    assert EntityResolution::Matcher.similarity("Fabrikam Logistics", "Contoso Field Services") < 0.3
  end

  test "suggests a merge for duplicates from different sources" do
    create_party!(tenant: @tenant, name: "Fabrikam Logistics", source: "xero")
    create_party!(tenant: @tenant, name: "Fabrikam Logistics Ltd.", source: "hubspot")
    create_party!(tenant: @tenant, name: "Contoso", source: "xero")

    suggestions = EntityResolution::Matcher.suggest_matches!(@tenant)
    assert_equal 1, suggestions.size
    assert suggestions.first.score >= 0.7
    assert suggestions.first.status == "pending"
  end

  test "does not re-suggest rejected pairs" do
    a = create_party!(tenant: @tenant, name: "Fabrikam Logistics")
    b = create_party!(tenant: @tenant, name: "Fabrikam Logistics Ltd.")

    EntityResolution::Matcher.suggest_matches!(@tenant).first.reject!
    assert_equal 0, EntityResolution::Matcher.suggest_matches!(@tenant).size
  end

  test "accepting a suggestion merges events, roles and provenance" do
    survivor    = create_party!(tenant: @tenant, name: "Fabrikam Logistics", roles: %w[customer], source: "xero")
    duplicate   = create_party!(tenant: @tenant, name: "Fabrikam Logistics Ltd.", roles: %w[customer], source: "hubspot")
    create_sales_invoice!(tenant: @tenant, party: duplicate, amount_cents: 155_000, reference: "HUB-12")

    suggestion = EntityResolution::Matcher.suggest_matches!(@tenant).first
    suggestion.accept!

    assert duplicate.reload.merged?
    assert_equal survivor.id, duplicate.reload.merged_into_id

    Tenant.with(@tenant) do
      assert_equal 155_000, survivor.reload.total_for("SalesInvoice")
      assert_equal %w[hubspot xero], survivor.source_refs.pluck(:source_system).uniq.sort
      # The tombstoned duplicate must not appear in active listings.
      assert_not_includes Party.active, duplicate
    end
  end
end
