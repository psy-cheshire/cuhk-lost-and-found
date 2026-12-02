class ClaimRejection
  class Error < StandardError; end

  def initialize(claim:, reviewer:)
    @claim = claim
    @reviewer = reviewer
  end

  def call
    raise Error, "Only facility staff may reject claims." unless reviewer.staff?

    claim.item.with_lock do
      claim.reload
      authorize_reviewer!
      raise Error, "This claim has already been reviewed." unless claim.pending?

      reviewed_at = Time.current
      claim.update!(status: "rejected", reviewer: reviewer, reviewed_at: reviewed_at)
      item = claim.item
      item.update!(status: "available") if item.claim_pending? && item.claims.pending.none?
      claim
    end
  end

  private

  attr_reader :claim, :reviewer

  def authorize_reviewer!
    return if claim.item.facility_id == reviewer.facility_id

    raise Error, "You cannot review claims for another facility."
  end
end
