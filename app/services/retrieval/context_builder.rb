# Builds the grounded JSON context handed to the LLM with each question.
# Phase 1: deterministic queries over the tenant graph (parties by name,
# receivables/payables, recent activity). Phase 3 (see plan) upgrades this to
# hybrid graph traversal + vector retrieval over documents.
module Retrieval
  class ContextBuilder
    def initialize(tenant)
      @tenant = tenant
    end

    def build(question)
      Tenant.with(@tenant) do
        {
          "summary" => summary,
          "parties" => relevant_parties(question)
        }
      end
    end

    private

    def summary
      {
        "organizations" => Organization.active.count,
        "people" => Person.active.count,
        "open_receivables" => cents(SalesInvoice.where(status: "open").sum(:amount_cents)),
        "open_payables" => cents(PurchaseInvoice.where(status: "open").sum(:amount_cents)),
        "transactions_last_30_days" => BankTransaction.where("occurred_on > ?", 30.days.ago).count,
        "pending_entity_reviews" => EntityMatchSuggestion.pending.count
      }
    end

    def relevant_parties(question)
      tokens = question.to_s.downcase.scan(/[a-z0-9&]+/)
      parties = Party.active.where(type: "Organization").to_a
      # Rank by token overlap on normalized names, keep the question's subjects.
      parties.select { |p| (tokens & p.normalized_name.split).any? }
             .sort_by { |p| -tokens.count { |t| p.normalized_name.include?(t) } }
             .first(5)
             .map { |p| party_context(p) }
    end

    def party_context(party)
      {
        "name" => party.name,
        "roles" => party.roles,
        "email" => party.email,
        "tax_id" => party.tax_id,
        "total_sales" => cents(party.total_for("SalesInvoice")),
        "total_purchases" => cents(party.total_for("PurchaseInvoice")),
        "open_sales_invoices" => party.sales_invoices.where(status: "open").count,
        "last_activity" => party.incoming_events.order(occurred_on: :desc).first&.occurred_on&.iso8601,
        "sources" => party.source_refs.distinct.pluck(:source_system)
      }
    end

    def cents(value)
      ActiveSupport::NumberHelper.number_to_currency(value.to_f / 100, unit: @tenant.currency_unit)
    end
  end
end
