class EventLineItem < ApplicationRecord
  belongs_to :economic_event
  belongs_to :item, optional: true

  validates :quantity, numericality: { greater_than: 0 }
  validates :unit_price_cents, numericality: { only_integer: true }

  def total_cents = (quantity * unit_price_cents).round
end
