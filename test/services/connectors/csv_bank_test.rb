require "test_helper"

class CsvBankConnectorTest < ActiveSupport::TestCase
  CSV = <<~CSV
    date,description,amount,counterparty,reference
    2026-11-20,INV-1041 settlement,12500.00,Contoso,TT-001
    2026-11-22,Bank charge,-95.00,,TT-002
    2026-11-25,Quarterly supplies,890.00,Northwind Supplies Ltd.,TT-003
  CSV

  setup do
    @tenant = create_tenant!
    @connector = Connector.create!(tenant: @tenant, kind: "csv_bank", name: "Main feed",
                                   credentials: { "pending_csv" => CSV })
  end

  test "sync ingests transactions, resolves counterparties, records provenance" do
    counters = SyncConnectorJob.perform_now(@connector)

    assert_equal 3, counters[:events]
    assert_equal 2, counters[:parties]

    Tenant.with(@tenant) do
      assert_equal 3, BankTransaction.count
      contoso = Party.find_by(normalized_name: "contoso")
      assert_not_nil contoso
      assert_equal 1_250_000, contoso.total_for("BankTransaction")
      assert_equal "csv_bank", contoso.primary_source.source_system
      assert_equal "GBP", Account.first.currency # uk market default
      assert SourceRef.where(source_system: "csv_bank").exists? # provenance recorded
    end
  end

  test "re-syncing the same file is idempotent" do
    SyncConnectorJob.perform_now(@connector)
    Tenant.with(@tenant) { @before = BankTransaction.count }

    SyncConnectorJob.perform_now(@connector)
    Tenant.with(@tenant) { assert_equal @before, BankTransaction.count }
  end

  test "marks connector errored when the feed is missing" do
    @connector.credentials = {}
    @connector.save!

    SyncConnectorJob.perform_now(@connector)
    assert_equal "error", @connector.reload.status
  end
end
