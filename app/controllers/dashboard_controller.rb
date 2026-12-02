class DashboardController < ApplicationController
  before_action :require_tenant!

  def index
    @receivables = SalesInvoice.where(status: "open").sum(:amount_cents)
    @payables = PurchaseInvoice.where(status: "open").sum(:amount_cents)
    @party_count = Party.active.count
    @pending_reviews = EntityMatchSuggestion.pending.count
    @recent_events = EconomicEvent.order(occurred_on: :desc).includes(:counterparty).first(10)
    @connectors = Connector.order(:kind)
    @top_customers = Party.active.customers.sort_by { |p| -p.total_for("SalesInvoice") }.first(5)
  end
end
