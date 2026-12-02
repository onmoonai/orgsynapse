class SourceRef < ApplicationRecord
  include TenantScoped

  belongs_to :sourceable, polymorphic: true

  validates :source_system, presence: true
  validates :external_id, presence: true
end
