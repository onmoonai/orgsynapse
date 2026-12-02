require "csv"

module Connectors
  # Phase 1 bank feed: a CSV export (date, description, amount, counterparty).
  # Real feeds (QuickBooks API, Xero bank feeds, MT940/CAMT.53) arrive in
  # Phase 1–4 per the plan — they implement the same Base contract.
  #
  # Expected columns (configurable via connector config_json):
  #   date, description, amount, counterparty
  class CsvBank < Base
    COLUMN_MAP = {
      "date" => :date, "description" => :description,
      "amount" => :amount, "counterparty" => :counterparty,
      "reference" => :reference
    }.freeze

    # The uploaded file content is stored on the connector record
    # (config_json.pending_csv) and consumed by sync.
    def sync!
      csv = connector.credentials["pending_csv"].to_s
      raise Error, "no CSV uploaded for this connector" if csv.blank?

      counters = { parties: 0, events: 0 }
      account = find_or_create_account

      CSV.parse(csv, headers: true) do |row|
        map = map_row(row)
        next if map[:date].blank? && map[:amount].blank?

        party = ensure_party(map[:counterparty])
        counters[:parties] += 1 if party&.previously_new_record?
        counters[:events] += 1

        upsert_event(
          {
            type: "BankTransaction",
            occurred_on: parse_date(map[:date]),
            amount_cents: parse_money(map[:amount]),
            currency: account.currency,
            status: "reconciled",
            description: map[:description],
            reference: map[:reference],
            counterparty_id: party&.id,
            account_id: account.id
          },
          source_system: "csv_bank",
          external_id: external_id_for(map)
        )
      end

      counters
    end

    class Error < StandardError; end

    private

    def map_row(row)
      mapping = JSON.parse(connector.config_json || "{}").with_indifferent_access[:column_map]
      mapping = COLUMN_MAP if mapping.blank?

      {}.tap do |mapped|
        mapping.each { |csv_col, attr| mapped[attr] = row[csv_col.to_s] }
      end
    end

    def ensure_party(name)
      return nil if name.to_s.strip.blank?

      normalized = EntityResolution::Matcher.normalize(name)
      existing = Party.active.where(type: "Organization")
                      .find_by(tenant_id: tenant.id, normalized_name: normalized)
      return existing if existing

      Organization.create!(tenant:, name: name.strip).tap do |party|
        party.add_role!("customer")
        party.record_source!(source_system: "csv_bank", external_id: "party:#{normalized}")
      end
    end

    def find_or_create_account
      account = Account.find_or_create_by!(tenant:, name: "Bank feed") do |a|
        a.kind = "bank"
        a.currency = tenant_credentials_currency
      end
      account.record_source!(source_system: "csv_bank", external_id: "account:primary")
      account
    end

    def tenant_credentials_currency
      credentials["currency"] || { "us" => "USD", "uk" => "GBP", "tr" => "TRY" }.fetch(tenant.market, "USD")
    end

    def external_id_for(map)
      digest = Digest::SHA256.hexdigest("#{map[:date]}|#{map[:description]}|#{map[:amount]}")[0, 16]
      "txn:#{digest}"
    end
  end
end
