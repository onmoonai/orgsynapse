class PartiesController < ApplicationController
  before_action :require_tenant!

  def index
    @parties = Party.active.order(:name)
    @parties = @parties.where("normalized_name LIKE ?", "%#{EntityResolution::Matcher.normalize(params[:q])}%") if params[:q].present?
  end

  def show
    @party = Party.active.find(params[:id])
    @events = @party.incoming_events.order(occurred_on: :desc).first(25)
    @roles = @party.party_roles.pluck(:role)
    @deals = @party.deals.order(created_at: :desc)
  end
end
