# Entity-resolution proposal: two Parties that are probably the same
# real-world entity. Humans accept or reject in the review queue; the graph
# trusts only what has been reviewed (or is scored high enough to auto-merge).
class EntityMatchSuggestion < ApplicationRecord
  include TenantScoped

  belongs_to :party
  belongs_to :duplicate_party, class_name: "Party"

  validates :status, inclusion: { in: %w[pending accepted rejected] }
  validates :reason, presence: true
  validates :score, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }

  scope :pending, -> { where(status: "pending") }

  def accept!(actor: nil)
    EntityResolution::Merger.merge!(party:, duplicate: duplicate_party)
    update!(status: "accepted", resolved_at: Time.current)
  end

  def reject!
    update!(status: "rejected", resolved_at: Time.current)
  end
end
