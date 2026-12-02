# The entity-resolution review queue: accept merges duplicate Parties into
# the survivor; reject dismisses the suggestion.
class EntityMatchSuggestionsController < ApplicationController
  before_action :require_tenant!

  def index
    @suggestions = EntityMatchSuggestion.pending.includes(:party, :duplicate_party).order(score: :desc)
    @resolved = EntityMatchSuggestion.where.not(status: "pending").order(resolved_at: :desc).first(10)
  end

  def accept
    suggestion = EntityMatchSuggestion.pending.find(params[:id])
    suggestion.accept!(actor: current_user)
    AuditLog.record!("entity_match.accept", auditable: suggestion.party,
                     details: { merged: suggestion.duplicate_party.name })
    redirect_to entity_match_suggestions_path, notice: "Merged “#{suggestion.duplicate_party.name}” into “#{suggestion.party.name}”."
  end

  def reject
    suggestion = EntityMatchSuggestion.pending.find(params[:id])
    suggestion.reject!
    AuditLog.record!("entity_match.reject", auditable: suggestion.party)
    redirect_to entity_match_suggestions_path, notice: "Suggestion dismissed."
  end
end
