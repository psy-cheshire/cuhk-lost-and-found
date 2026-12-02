class ClaimSubmission
  class Error < StandardError; end

  def initialize(item:, user:, attributes:)
    @item = item
    @user = user
    @attributes = attributes
  end

  def call
    raise Error, "Only student and staff claimants can submit claims." unless user.regular_user?

    error_message = nil
    item.with_lock do
      item.reload
      item.mark_expired! if item.status == "available" && item.expires_at <= Time.current
      existing_claim = item.claims.find_by(user_id: user.id)
      if existing_claim&.approved?
        error_message = "This item has already been collected."
      elsif existing_claim&.pending?
        error_message = "You already submitted a claim for this item."
      elsif !item.claimable?
        error_message = "This item is no longer available for claims."
      elsif existing_claim&.rejected?
        existing_claim.update!(
          @attributes.merge(
            status: "pending", reviewer: nil, reviewed_at: nil, collected_at: nil
          )
        )
        item.update!(status: "claim_pending") if item.available?
        return existing_claim
      else
        claim = item.claims.create!(@attributes.merge(user: user))
        item.update!(status: "claim_pending") if item.available?
        return claim
      end
    end
    raise Error, error_message
  rescue ActiveRecord::RecordInvalid => e
    raise Error, e.record.errors.full_messages.to_sentence
  end

  private

  attr_reader :item, :user, :attributes
end
