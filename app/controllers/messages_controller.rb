class MessagesController < ApplicationController
  before_action :require_tenant!

  def create
    conversation = Conversation.find(params[:conversation_id])
    message = conversation.messages.create!(role: "user", content: params[:message][:content])

    GenerateAnswerJob.perform_later(message)
    redirect_to conversation_path(conversation)
  end
end
