# Provenance concern: every graph node remembers which system it came from,
# when it was synced, and how confident we are. This is what makes the brain's
# answers citable and trustworthy.
module Provenance
  extend ActiveSupport::Concern

  included do
    has_many :source_refs, as: :sourceable, dependent: :destroy
  end

  # Record or refresh where this record came from. Idempotent.
  def record_source!(source_system:, external_id: nil, synced_at: Time.current, confidence: 1.0)
    external_id ||= "#{source_system}:#{id}"
    source_refs.find_or_initialize_by(source_system: source_system, external_id: external_id).tap do |ref|
      ref.tenant_id = tenant_id
      ref.synced_at = synced_at
      ref.confidence = confidence
      ref.save!
    end
  end

  def primary_source = source_refs.order(synced_at: :desc).first

  def citations
    source_refs.map do |ref|
      { "source_system" => ref.source_system, "external_id" => ref.external_id,
        "synced_at" => ref.synced_at }
    end
  end
end
