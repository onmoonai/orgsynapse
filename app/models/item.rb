class Item < ApplicationRecord
  include TenantScoped
  include Provenance

  has_many :event_line_items, dependent: :nullify

  validates :name, presence: true
end
