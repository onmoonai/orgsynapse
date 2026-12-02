class SalesInvoice < EconomicEvent
  # Money owed TO us by a customer (counterparty must be a customer).
  validates :counterparty, presence: true
end
