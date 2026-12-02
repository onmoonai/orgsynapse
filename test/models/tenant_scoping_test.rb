require "test_helper"

class TenantScopingTest < ActiveSupport::TestCase
  test "records are only visible inside their tenant context" do
    tenant_a = create_tenant!(name: "Company A")
    tenant_b = create_tenant!(name: "Company B")

    party_a = create_party!(tenant: tenant_a, name: "Shared Name Ltd")
    create_party!(tenant: tenant_b, name: "Shared Name Ltd")

    Tenant.with(tenant_a) { assert_equal 1, Party.count }
    Tenant.with(tenant_b) { assert_equal 1, Party.count }

    Tenant.with(tenant_b) do
      assert_nil Party.find_by(id: party_a.id)
    end
  end

  test "unscoped access sees everything (for jobs/admin)" do
    create_party!(tenant: create_tenant!(name: "A"), name: "Alpha Ltd")
    create_party!(tenant: create_tenant!(name: "B"), name: "Beta Ltd")

    assert_equal 2, Party.unscoped.count
  end

  test "tenant.with restores the previous tenant on exit" do
    a = create_tenant!(name: "A")
    b = create_tenant!(name: "B")

    Tenant.with(a) do
      Tenant.with(b) { assert_equal b, Current.tenant }
      assert_equal a, Current.tenant
    end
    assert_nil Current.tenant
  end
end
