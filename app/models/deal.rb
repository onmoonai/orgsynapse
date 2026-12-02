class Deal < ApplicationRecord
  include TenantScoped
  include Provenance

  belongs_to :party, optional: true # the customer

  validates :name, presence: true
  validates :stage, inclusion: { in: %w[open won lost] }
end
