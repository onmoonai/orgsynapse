class Document < ApplicationRecord
  include TenantScoped
  include Provenance

  validates :title, presence: true
  validates :doc_type, inclusion: { in: %w[note invoice contract email policy] }
end
