class User < ApplicationRecord
  has_secure_password

  belongs_to :tenant, optional: true

  ROLES = %w[owner admin member].freeze

  validates :email, presence: true, uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, inclusion: { in: ROLES }
  validates :display_name, presence: true

  before_validation { self.email = email.to_s.downcase.strip }
  before_validation { self.display_name = email.split("@").first if display_name.blank? }

  def owner_or_admin? = role.in?(%w[owner admin])
  def to_s = display_name.presence || email
end
