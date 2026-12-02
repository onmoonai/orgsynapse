module EntityResolution
  # Merging duplicate Parties: the survivor keeps everything, the duplicate is
  # tombstoned (never deleted — provenance and audit history are preserved).
  class Merger
    def self.merge!(party:, duplicate:)
      raise ArgumentError, "cannot merge a party into itself" if party.id == duplicate.id

      ActiveRecord::Base.transaction do
        # Re-point economic events and deals at the survivor.
        EconomicEvent.unscoped.where(counterparty_id: duplicate.id)
                     .update_all(counterparty_id: party.id)
        Deal.unscoped.where(party_id: duplicate.id)
            .update_all(party_id: party.id)

        # Carry over roles the survivor doesn't have yet.
        duplicate.party_roles.each { |r| party.add_role!(r.role) }

        # Fill blanks on the survivor from the duplicate.
        party.update!(
          email: party.email.presence || duplicate.email,
          phone: party.phone.presence || duplicate.phone,
          tax_id: party.tax_id.presence || duplicate.tax_id
        )

        # Carry provenance: source refs move to the survivor (idempotently,
        # skipping ones the survivor already has).
        duplicate.source_refs.each do |ref|
          next if party.source_refs.exists?(source_system: ref.source_system, external_id: ref.external_id)

          ref.update!(sourceable: party)
        end

        # Tombstone the duplicate, keeping a pointer to the survivor.
        duplicate.update!(merged_into: party, merged_at: Time.current)
      end
      party
    end
  end
end
