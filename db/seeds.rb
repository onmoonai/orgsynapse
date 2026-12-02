# Demo data: a UK-flavoured company with scattered sources and a deliberate
# duplicate pair, so the entity-resolution review queue has something to show.
#
# Sign in with:  owner@demo.orgsynapse.dev / demo1234

puts "Seeding orgsynapse demo company…"

tenant = Tenant.find_or_create_by!(slug: "acme-trading-ltd") do |t|
  t.name = "Acme Trading Ltd"
  t.market = "uk"
  t.activated_at = Time.current
end

Tenant.with(tenant) do
  User.find_or_create_by!(email: "owner@demo.orgsynapse.dev") do |u|
    u.password = "demo1234"
    u.display_name = "Demo Owner"
    u.tenant = tenant
    u.role = "owner"
  end

  # --- Parties, each with provenance from a different system -------------
  # Note: matching on exact name (not normalized) so deliberate duplicates
  # from different sources coexist in the graph — that's what the review
  # queue is for.
  def seed_party(tenant, name:, roles:, source:, email: nil, tax_id: nil, country: nil, type: "Organization")
    party = Party.find_or_create_by!(tenant:, name:) do |p|
      p.type = type
      p.email = email
      p.tax_id = tax_id
      p.country_code = country
    end
    roles.each { |r| party.add_role!(r) }
    party.record_source!(source_system: source, external_id: "party:#{source}:#{party.id}")
    party
  end

  contoso = seed_party(tenant, name: "Contoso Field Services", roles: %w[customer],
                       source: "xero", email: "ap@contoso.example", country: "GB")
  fabrikam = seed_party(tenant, name: "Fabrikam Logistics", roles: %w[customer],
                        source: "xero", country: "GB")
  # Deliberate duplicate: same company, different spelling, different source.
  fabrikam_dupe = seed_party(tenant, name: "Fabrikam Logistics Ltd.", roles: %w[customer],
                             source: "hubspot", country: "GB")
  lucerne = seed_party(tenant, name: "Lucerne Publishing", roles: %w[customer],
                       source: "xero", country: "GB")
  northwind = seed_party(tenant, name: "Northwind Supplies", roles: %w[vendor],
                          source: "xero", country: "GB")
  ridgeway = seed_party(tenant, name: "Ridgeway Bank", roles: %w[bank], source: "manual")
  alice = seed_party(tenant, name: "Alice Demir", roles: %w[employee], source: "manual", type: "Person")

  # --- Economic events ----------------------------------------------------
  def seed_event(tenant, party:, type:, amount_cents:, on:, status: "open", reference:, source:, account: nil)
    event = EconomicEvent.find_or_create_by!(tenant:, reference:, type:) do |e|
      e.occurred_on = on
      e.amount_cents = amount_cents
      e.currency = "GBP"
      e.status = status
      e.counterparty = party
      e.account = account
      e.description = "Imported from #{source}"
    end
    event.record_source!(source_system: source, external_id: "event:#{event.id}")
    event
  end

  seed_event(tenant, party: contoso, type: "SalesInvoice", amount_cents: 1_250_000,
             on: 40.days.ago, reference: "INV-1041", source: "xero")
  seed_event(tenant, party: contoso, type: "SalesInvoice", amount_cents: 480_000,
             on: 12.days.ago, reference: "INV-1078", source: "xero")
  seed_event(tenant, party: fabrikam, type: "SalesInvoice", amount_cents: 920_000,
             on: 25.days.ago, reference: "INV-1055", source: "xero")
  seed_event(tenant, party: lucerne, type: "SalesInvoice", amount_cents: 310_000,
             on: 8.days.ago, reference: "INV-1080", source: "xero")
  seed_event(tenant, party: fabrikam_dupe, type: "SalesInvoice", amount_cents: 155_000,
             on: 30.days.ago, reference: "HUB-INV-12", source: "hubspot")

  seed_event(tenant, party: northwind, type: "PurchaseInvoice", amount_cents: 275_000,
             on: 18.days.ago, reference: "BILL-2201", source: "xero")
  seed_event(tenant, party: northwind, type: "PurchaseInvoice", amount_cents: 89_000,
             on: 5.days.ago, reference: "BILL-2245", source: "xero")

  # --- A deal, a document, an account --------------------------------------
  Deal.find_or_create_by!(tenant:, name: "Contoso — 2027 retainer") do |d|
    d.party = contoso
    d.stage = "open"
    d.amount_cents = 2_400_000
    d.currency = "GBP"
    d.expected_close_on = 45.days.from_now
    d.record_source!(source_system: "hubspot", external_id: "deal:contoso-retainer")
  end

  Document.find_or_create_by!(tenant:, title: "Payment terms policy") do |d|
    d.doc_type = "policy"
    d.content_text = "Invoices are due within 30 days. After 45 days, accounts are escalated to dunning."
    d.record_source!(source_system: "manual", external_id: "doc:payment-terms")
  end

  bank_account = Account.find_or_create_by!(tenant:, name: "Barclays current") do |a|
    a.kind = "bank"
    a.currency = "GBP"
    a.institution = "Barclays"
    a.last4 = "4321"
  end
  bank_account.record_source!(source_system: "csv_bank", external_id: "account:primary")

  def seed_bank_txn(tenant, party:, amount_cents:, on:, description:)
    digest = Digest::SHA256.hexdigest("#{on}|#{description}|#{amount_cents}")[0, 16]
    EconomicEvent.find_or_create_by!(tenant:, type: "BankTransaction", reference: "txn:#{digest}") do |e|
      e.occurred_on = on
      e.amount_cents = amount_cents
      e.currency = "GBP"
      e.status = "reconciled"
      e.description = description
      e.counterparty = party
      e.account = Account.find_by!(tenant:, name: "Barclays current")
      e.record_source!(source_system: "csv_bank", external_id: "txn:#{digest}")
    end
  end

  seed_bank_txn(tenant, party: contoso, amount_cents: 1_250_000, on: 10.days.ago, description: "INV-1041 settlement")
  seed_bank_txn(tenant, party: ridgeway, amount_cents: -9_500, on: 7.days.ago, description: "Monthly bank fee")

  # --- Entity resolution pass ----------------------------------------------
  EntityResolution::Matcher.suggest_matches!(tenant)
end

puts "Done. Sign in at /sign_in with owner@demo.orgsynapse.dev / demo1234"
