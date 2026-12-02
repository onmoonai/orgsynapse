class PurchaseInvoice < EconomicEvent
  # Money we owe a vendor.
  validates :counterparty, presence: true
end
