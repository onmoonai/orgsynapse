# Entity resolution: finding the same real-world entity across source systems.
# Phase 1 uses deterministic normalization + similarity; Phase 2 adds
# embeddings and learned per-client rules (see docs/company-brain-plan.md).
module EntityResolution
  class Matcher
    SUFFIX_NOISE = %w[ltd limited llc inc incorporated gmbh bv as oü a.s san tic];
    LEGAL_NOISE  = %w[co company corp corporation]

    def self.normalize(name)
      words = name.to_s.downcase.gsub(/[^a-z0-9\s]/, " ").split
      words -= SUFFIX_NOISE + LEGAL_NOISE
      words.join(" ")
    end

    # Trigram similarity on normalized names, 0.0–1.0.
    def self.similarity(a, b)
      na, nb = normalize(a), normalize(b)
      return 1.0 if na == nb
      return 0.0 if na.empty? || nb.empty?
      ta, tb = trigrams(na), trigrams(nb)
      return 0.0 if (ta | tb).empty?
      (ta & tb).size.to_f / (ta | tb).size
    end

    def self.trigrams(s)
      s = "  #{s} "
      (0...s.length - 2).map { |i| s[i, 3] }.to_set
    end

    # Compare pending, active Parties within a tenant and create suggestions
    # for probable duplicates. Idempotent: won't re-suggest rejected pairs.
    def self.suggest_matches!(tenant, threshold: 0.7)
      Tenant.with(tenant) do
        parties = Party.active.where(type: "Organization").to_a
        existing = EntityMatchSuggestion.where.not(status: "pending")
                                       .pluck(:party_id, :duplicate_party_id)
                                       .map { |a, b| [ a, b ].sort }.to_set
        created = []
        parties.combination(2).each do |a, b|
          next if existing.include?([ a.id, b.id ].sort)

          score = similarity(a.normalized_name, b.normalized_name)
          next if score < threshold

          # Also boost when tax ids or emails collide.
          if a.tax_id.present? && a.tax_id == b.tax_id then score = [ score, 0.95 ].max end
          if a.email.present? && a.email == b.email then score = [ score, 0.9 ].max end

          reason = "Normalized names similar (#{normalize(a.name)} ≈ #{normalize(b.name)})"
          reason += ", matching tax ID" if a.tax_id.present? && a.tax_id == b.tax_id

          suggestion = EntityMatchSuggestion.find_or_create_by!(party: a, duplicate_party: b) do |s|
            s.reason = reason
            s.score = score.round(4)
          end
          created << suggestion
        end
        created
      end
    end
  end
end
