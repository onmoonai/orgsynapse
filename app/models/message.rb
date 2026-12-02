class Message < ApplicationRecord
  belongs_to :conversation
  validates :role, inclusion: { in: %w[user assistant] }
  validates :content, presence: true

  broadcasts_to ->(message) { [ :conversation, message.conversation_id ] }, inserts_by: :append, target: "messages"

  def user? = role == "user"
  def citations_list = citations.is_a?(Array) ? citations : []
end
