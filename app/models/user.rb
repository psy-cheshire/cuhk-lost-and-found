class User < ApplicationRecord
  ROLES = %w[user staff].freeze
  CUHK_EMAIL = /\A[\w.+-]+@(?:[a-z0-9-]+\.)*cuhk\.edu\.hk\z/i
  STUDENT_EMAIL = /\A[\w.+-]+@student\.cuhk\.edu\.hk\z/i
  STAFF_EMAIL = /\A[\w.+-]+@staff\.cuhk\.edu\.hk\z/i

  belongs_to :facility, optional: true
  has_many :claims, dependent: :restrict_with_error
  has_many :reviewed_claims, class_name: "Claim", foreign_key: :reviewer_id,
           inverse_of: :reviewer, dependent: :nullify

  has_secure_password
  normalizes :email, with: ->(email) { email.to_s.strip.downcase }
  normalizes :name, with: ->(name) { name.to_s.strip }

  validates :name, presence: true, length: { maximum: 80 }
  validates :email, presence: true, uniqueness: { case_sensitive: false },
            format: { with: CUHK_EMAIL, message: "must be a valid CUHK email address" }
  validates :role, inclusion: { in: ROLES }
  validates :password, length: { minimum: 8 }, allow_nil: true
  validate :staff_must_have_facility
  validate :regular_user_must_not_have_facility
  validate :email_matches_role_domain

  scope :staff, -> { where(role: "staff") }

  def staff?
    role == "staff"
  end

  def regular_user?
    role == "user"
  end

  private

  def staff_must_have_facility
    errors.add(:facility, "is required for facility staff") if staff? && facility.blank?
  end

  def regular_user_must_not_have_facility
    errors.add(:facility, "is only available to staff accounts") if regular_user? && facility.present?
  end

  def email_matches_role_domain
    return if email.blank?
    return if staff? && email.match?(STAFF_EMAIL)
    return if regular_user? && email.match?(STUDENT_EMAIL)

    expected = staff? ? "@staff.cuhk.edu.hk" : "@student.cuhk.edu.hk"
    errors.add(:email, "must use #{expected} for this account type")
  end
end
