class Item < ApplicationRecord
  STATUSES = %w[available claim_pending collected expired].freeze
  CATEGORIES = [ "Bags & wallets", "Books & stationery", "Clothing", "Electronics",
                "Keys", "Cards", "Sports equipment", "Other" ].freeze

  belongs_to :facility
  has_one :zone, through: :facility
  has_many :claims, dependent: :restrict_with_error
  has_many :pending_claims, -> { where(status: "pending") }, class_name: "Claim"

  before_validation :assign_reference_code, :set_default_dates

  validates :reference_code, :title, :category, :found_at, :expires_at, presence: true
  validates :title, length: { maximum: 120 }
  validates :reference_code, uniqueness: true
  validates :status, inclusion: { in: STATUSES }
  validate :expiry_after_found_at
  validate :found_at_cannot_be_in_future

  scope :available_now, -> { where(status: "available").where("expires_at > ?", Time.current) }
  scope :open_for_claims, lambda {
    where(status: %w[available claim_pending])
      .where("expires_at > ?", Time.current)
      .where(<<~SQL)
        NOT EXISTS (
          SELECT 1 FROM claims
          WHERE claims.item_id = items.id
            AND claims.status IN ('approved', 'collected')
        )
      SQL
  }

  scope :matching, lambda { |query|
    term = "%#{sanitize_sql_like(query.to_s.strip)}%"
    next all if term == "%%"

    joins(:facility, facility: :zone).where(
      "items.title LIKE :term OR items.category LIKE :term OR " \
      "facilities.name LIKE :term OR zones.name LIKE :term",
      term:
    )
  }

  def claimable?(at: Time.current)
    %w[available claim_pending].include?(status) &&
      expires_at.present? && expires_at > at &&
      claims.where(status: %w[approved collected]).none?
  end

  def editable?
    !collected? && !expired? && claims.where(status: %w[approved collected]).none?
  end

  STATUSES.each do |status_name|
    define_method("#{status_name}?") { status == status_name }
  end

  def display_status
    return status if collected? || expired?
    return "approved" if claims.approved.exists?
    return "claim_pending" if claims.pending.exists? || claim_pending?

    "available"
  end

  def mark_expired!(at: Time.current)
    update!(status: "expired") if status == "available" && expires_at <= at
  end

  def self.expire_due!(at: Time.current)
    where(status: "available").where("expires_at <= ?", at).update_all(
      status: "expired", updated_at: at
    )
  end

  private

  def assign_reference_code
    return if reference_code.present?

    self.reference_code = loop do
      candidate = format("LF-%06d", SecureRandom.random_number(1_000_000))
      break candidate unless self.class.exists?(reference_code: candidate)
    end
  end

  def set_default_dates
    self.found_at ||= Time.current
    self.expires_at ||= found_at + 60.days if found_at.present?
  end

  def expiry_after_found_at
    return if found_at.blank? || expires_at.blank?

    errors.add(:expires_at, "must be after the found date") unless expires_at > found_at
  end

  def found_at_cannot_be_in_future
    errors.add(:found_at, "cannot be in the future") if found_at.present? && found_at > Time.current
  end
end
