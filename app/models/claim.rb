class Claim < ApplicationRecord
  STATUSES = %w[pending approved collected rejected].freeze

  belongs_to :item
  belongs_to :user
  belongs_to :reviewer, class_name: "User", optional: true,
             foreign_key: :reviewer_id, inverse_of: :reviewed_claims

  validates :contact_information, presence: true, length: { maximum: 500 }
  validates :ownership_evidence, length: { maximum: 2_000 }
  validates :status, inclusion: { in: STATUSES }
  validates :user_id, uniqueness: { scope: :item_id, message: "already submitted a claim for this item" }
  validate :status_details_are_consistent

  scope :pending, -> { where(status: "pending") }
  scope :approved, -> { where(status: "approved") }
  scope :collected, -> { where(status: "collected") }
  scope :rejected, -> { where(status: "rejected") }

  STATUSES.each do |status_name|
    define_method("#{status_name}?") { status == status_name }
  end

  private

  def status_details_are_consistent
    if status == "pending" && reviewed_at.present?
      errors.add(:reviewed_at, "cannot be set while the claim is pending")
    end

    return unless %w[approved collected rejected].include?(status)

    errors.add(:reviewer, "is required for a reviewed claim") if reviewer.blank?
    errors.add(:reviewed_at, "is required for a reviewed claim") if reviewed_at.blank?
    errors.add(:collected_at, "is required for a collected claim") if collected? && collected_at.blank?
    errors.add(:collected_at, "cannot be set before collection") if %w[approved rejected].include?(status) && collected_at.present?
  end
end
