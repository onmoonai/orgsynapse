class ConversationsController < ApplicationController
  before_action :require_tenant!

  def index
    @conversations = Conversation.order(updated_at: :desc)
    @conversation = Conversation.new
  end

  def create
    @conversation = Conversation.create!(user: current_user, title: params[:conversation][:title].presence)
    redirect_to conversation_path(@conversation)
  end

  def show
    @conversation = Conversation.find(params[:id])
    @message = Message.new
  end
end
