class ConnectorsController < ApplicationController
  before_action :require_tenant!

  def index
    @connectors = Connector.order(:kind)
  end

  def new
    @connector = Connector.new
  end

  def create
    kind = params[:connector][:kind]
    unless Connector::KINDS.key?(kind)
      return redirect_to new_connector_path, alert: "Unknown connector type."
    end

    @connector = Connector.create!(kind:, name: params[:connector][:name])
    redirect_to connector_path(@connector), notice: "#{@connector.name} connected."
  end

  def show
    @connector = Connector.find(params[:id])
  end

  def sync
    connector = Connector.find(params[:id])
    SyncConnectorJob.perform_later(connector)
    redirect_to connector_path(connector), notice: "Sync queued — results in a moment."
  end

  # CSV bank feeds: attach an uploaded export to the connector.
  def upload
    connector = Connector.find(params[:id])
    file = params[:file]
    if connector.kind != "csv_bank" || file.blank?
      return redirect_to connector_path(connector), alert: "This connector does not accept file uploads."
    end

    csv = file.read
    unless csv.valid_encoding? && csv.lines.first.to_s.include?(",")
      return redirect_to connector_path(connector), alert: "That does not look like a valid CSV."
    end

    connector.credentials = connector.credentials.merge("pending_csv" => csv)
    connector.save!
    SyncConnectorJob.perform_later(connector)
    redirect_to connector_path(connector), notice: "Bank feed uploaded and sync queued."
  end
end
