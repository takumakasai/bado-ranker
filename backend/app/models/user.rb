class User < ApplicationRecord
  has_secure_password

  has_one :player, dependent: :destroy

  enum role: { player: 0, admin: 1 }

  validates :email, presence: true, uniqueness: { case_sensitive: false },
                     format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, allow_nil: true

  before_validation { self.email = email.to_s.downcase.strip }
end
