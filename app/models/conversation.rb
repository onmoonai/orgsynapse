class Conversation < ApplicationRecord
  include TenantScoped

  belongs_to :user, optional: true
  has_many :messages, dependent: :destroy

  after_create_commit -> { broadcast_prepend_to [ :tenant, Current.tenant_id, :conversations ], target: "conversation_list" }
  after_update_commit -> { broadcast_replace_to self }

  def to_s = title.presence || "New conversation"
end
