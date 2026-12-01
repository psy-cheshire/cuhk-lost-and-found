class ClaimApproval
  class Error < StandardError; end

  def initialize(claim:, reviewer:)
    @claim = claim
    @reviewer = reviewer
  end

  def call
    raise Error, "Only facility staff may approve claims." unless reviewer.staff?

    claim.item.with_lock do
      claim.reload
      authorize_reviewer!
      raise Error, "This claim has already been reviewed." unless claim.status == "pending"
      raise Error, "The item is not awaiting a collection decision." unless claim.item.status == "claim_pending"

      reviewed_at = Time.current
      claim.update!(
        status: "approved", reviewer: reviewer, reviewed_at: reviewed_at,
        collected_at: reviewed_at
      )
      claim.item.claims.pending.where.not(id: claim.id).update_all(
        status: "rejected", reviewer_id: reviewer.id,
        reviewed_at: reviewed_at, updated_at: reviewed_at
      )
      claim.item.update!(status: "collected", collected_at: reviewed_at)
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
